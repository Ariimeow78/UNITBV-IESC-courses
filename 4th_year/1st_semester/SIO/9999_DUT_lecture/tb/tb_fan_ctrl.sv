// Testbench for fan_ctrl: driver (tasks), monitor, checker
module tb_fan_ctrl
  import fan_pkg::*;
;
  localparam logic [2:0] CTRL = 0, STATUS = 1, TEMP_ON = 2, TEMP_CRIT = 3,
                         PWM_MIN = 4, PWM_MAX = 5, PWM_SLOPE = 6, PWM_CURRENT = 7;
  // CTRL bits
  localparam logic [7:0] ENABLE = 8'h01, SW_BOOST = 8'h02, ALARM_CLEAR = 8'h04;

  logic       PCLK, PRESETn = 0;
  logic       PSEL = 0, PENABLE = 0, PWRITE = 0;
  logic [2:0] PADDR = 0;
  logic [7:0] PWDATA = 0, PRDATA;
  logic       PREADY, PSLVERR;
  logic [7:0] temp_i = 25, pwm_o;
  logic       boost_i = 0, alarm_o;

  int errors = 0, checks = 0;

  fan_ctrl dut (.*);

  initial begin  // 10 ns clock
    PCLK = 0;
    forever #5 PCLK = ~PCLK;
  end

  // ---------- driver ----------
  // inputs change on the falling edge, the DUT samples on the rising edge
  task automatic apb_write(input logic [2:0] addr, input logic [7:0] data, input logic exp_err = 0);
    @(negedge PCLK);  PSEL = 1; PWRITE = 1; PADDR = addr; PWDATA = data;  // SETUP
    #1 check("PSLVERR in setup", int'(PSLVERR), 0);
    @(negedge PCLK);  PENABLE = 1;                                       // ACCESS
    #1 check("PSLVERR on write", int'(PSLVERR), int'(exp_err));
    check("PREADY", int'(PREADY), 1);
    @(negedge PCLK);  PSEL = 0; PENABLE = 0; PWRITE = 0;
  endtask

  task automatic apb_read(input logic [2:0] addr, output logic [7:0] data);
    @(negedge PCLK);  PSEL = 1; PWRITE = 0; PADDR = addr;
    @(negedge PCLK);  PENABLE = 1;
    #1 data = PRDATA;
    @(negedge PCLK);  PSEL = 0; PENABLE = 0;
  endtask

  task automatic set_temp(input logic [7:0] t);
    @(negedge PCLK);  temp_i = t;
    repeat (2) @(negedge PCLK);
  endtask

  task automatic set_boost(input logic b);
    @(negedge PCLK);  boost_i = b;
    repeat (2) @(negedge PCLK);
  endtask

  // ---------- checker ----------
  task automatic check(input string name, input int got, input int expected);
    checks++;
    if (got !== expected) begin
      errors++;
      $display("FAIL %s: got %0d, expected %0d (t=%0t)", name, got, expected, $time);
    end
  endtask

  task automatic check_reg(input string name, input logic [2:0] addr, input int expected);
    logic [7:0] data;
    apb_read(addr, data);
    check(name, int'(data), expected);
  endtask

  task automatic check_out(input string name, input state_t exp_state, input int exp_pwm);
    check({name, " state"}, int'(dut.state), int'(exp_state));
    check({name, " pwm"},   int'(pwm_o),     exp_pwm);
    check({name, " alarm"}, int'(alarm_o),   int'(exp_state == OVERTEMP));
  endtask

  // reference model of the fan curve, with the reset values
  function automatic int expected_pwm(input int t);
    int p = 64 + ((t - 40) * 80) / 16;
    return (p > 255) ? 255 : p;
  endfunction

  // ---------- monitor ----------
  state_t last_state;
  initial last_state = OFF;
  always @(negedge PCLK) begin
    if (dut.state != last_state)
      $display("t=%0t  %s -> %s  temp=%0d pwm=%0d", $time, last_state.name(), dut.state.name(), temp_i, pwm_o);
    last_state <= dut.state;
  end

  // assertion: the alarm always means maximum speed
  assert property (@(posedge PCLK) alarm_o |-> pwm_o == dut.pwm_max)
    else begin errors++; $display("FAIL alarm without maximum speed"); end

  // ---------- tests ----------
  initial begin
    $dumpfile("build/fan.fst");
    $dumpvars(0, tb_fan_ctrl);

    repeat (2) @(negedge PCLK);
    PRESETn = 1;

    $display("T1: reset values");
    check_out("reset", OFF, 0);
    check_reg("CTRL",        CTRL,        0);
    check_reg("STATUS",      STATUS,      0);
    check_reg("TEMP_ON",     TEMP_ON,     40);
    check_reg("TEMP_CRIT",   TEMP_CRIT,   85);
    check_reg("PWM_MIN",     PWM_MIN,     64);
    check_reg("PWM_MAX",     PWM_MAX,     255);
    check_reg("PWM_SLOPE",   PWM_SLOPE,   80);
    check_reg("PWM_CURRENT", PWM_CURRENT, 0);

    $display("T2: disabled, warm");
    set_temp(60);
    check_out("disabled", OFF, 0);

    $display("T3: enable and fan curve");
    apb_write(CTRL, ENABLE);
    set_temp(60);
    check_out("60 degrees", RUN, 164);
    check_reg("STATUS run", STATUS, int'(RUN));
    check_reg("PWM_CURRENT run", PWM_CURRENT, 164);
    for (int t = 41; t < 85; t++) begin
      set_temp(8'(t));
      check_out("sweep", RUN, expected_pwm(t));
    end

    $display("T4: below TEMP_ON");
    set_temp(40);
    check_out("at TEMP_ON", OFF, 0);
    set_boost(1);
    check_out("boost while OFF", OFF, 0);
    set_boost(0);

    $display("T5: boost button and software boost");
    set_temp(50);
    set_boost(1);
    check_out("button boost", BOOST, 255);
    set_boost(0);
    check_out("button released", RUN, 114);
    apb_write(CTRL, ENABLE | SW_BOOST);
    set_temp(50);
    check_out("software boost", BOOST, 255);
    apb_write(CTRL, ENABLE);
    set_temp(50);
    check_out("software boost off", RUN, 114);

    $display("T6: overheating");
    set_temp(85);
    check_out("at TEMP_CRIT", OVERTEMP, 255);
    apb_write(CTRL, ENABLE | ALARM_CLEAR);
    set_temp(90);
    check_out("clear while hot", OVERTEMP, 255);
    set_temp(50);
    check_out("cooled, not cleared", OVERTEMP, 255);
    apb_write(CTRL, 0);
    set_temp(50);
    check_out("disable ignored", OVERTEMP, 255);
    apb_write(CTRL, ENABLE | ALARM_CLEAR);
    set_temp(50);
    check_out("alarm cleared", RUN, 114);
    check_reg("ALARM_CLEAR reads 0", CTRL, int'(ENABLE));

    $display("T7: overheating while disabled");
    apb_write(CTRL, 0);
    set_temp(50);
    check_out("disabled again", OFF, 0);
    set_temp(95);
    check_out("hot while disabled", OVERTEMP, 255);
    set_temp(30);
    apb_write(CTRL, ALARM_CLEAR);  // goes through RUN, then OFF
    set_temp(30);
    check_out("cleared while disabled", OFF, 0);

    $display("T8: BOOST corner cases");
    apb_write(CTRL, ENABLE | SW_BOOST);
    check_reg("CTRL reads back", CTRL, int'(8'(ENABLE | SW_BOOST)));
    apb_write(CTRL, ENABLE);
    set_temp(50);
    set_boost(1);
    @(negedge PCLK);  boost_i = 0;
    @(negedge PCLK);  check_out("release goes straight to RUN", RUN, 114);
    set_boost(1);
    apb_write(CTRL, 0);                  // disabled while the button is pressed
    set_temp(50);
    check_out("disable during boost", OFF, 0);
    apb_write(CTRL, ENABLE);
    set_temp(50);
    check_out("boost again", BOOST, 255);
    set_temp(85);
    check_out("overheat during boost", OVERTEMP, 255);
    set_boost(0);
    set_temp(30);
    apb_write(CTRL, ALARM_CLEAR);
    set_temp(30);
    check_out("back to OFF", OFF, 0);

    $display("T9: a setup phase alone writes nothing");
    @(negedge PCLK);  PSEL = 1; PWRITE = 1; PADDR = TEMP_ON; PWDATA = 8'h11;
    @(negedge PCLK);  PSEL = 0; PWRITE = 0;
    check_reg("TEMP_ON unchanged", TEMP_ON, 40);

    $display("T10: read only registers");
    apb_write(STATUS, 8'hFF, 1);
    apb_write(PWM_CURRENT, 8'hFF, 1);
    check_reg("STATUS unchanged", STATUS, 0);
    check_reg("PWM_CURRENT unchanged", PWM_CURRENT, 0);

    $display("T11: new curve, limit at PWM_MAX");
    apb_write(TEMP_ON, 30);
    apb_write(TEMP_CRIT, 200);
    apb_write(PWM_MIN, 10);
    apb_write(PWM_MAX, 200);
    apb_write(PWM_SLOPE, 255);
    apb_write(CTRL, ENABLE);
    set_temp(32);
    check_out("new curve", RUN, 41);    // 10 + (2 * 255) / 16
    set_temp(190);
    check_out("limited", RUN, 200);     // would be 2560 without the limit

    $display("T12: reset while running");
    apb_write(CTRL, ENABLE | SW_BOOST);
    @(negedge PCLK);  PRESETn = 0;
    #1 check_out("reset", OFF, 0);
    @(negedge PCLK);  PRESETn = 1;
    check_reg("PWM_MAX after reset", PWM_MAX, 255);
    check_reg("CTRL after reset", CTRL, 0);

    if (errors == 0) $display("PASS: %0d checks", checks);
    else             $display("FAIL: %0d errors out of %0d checks", errors, checks);
    if (errors != 0) $fatal(1);
    $finish;
  end

endmodule
