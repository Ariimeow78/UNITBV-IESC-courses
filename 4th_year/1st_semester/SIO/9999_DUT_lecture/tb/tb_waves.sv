// Short scenarios for the waveform figures: prints the signals of every cycle
module tb_waves
  import fan_pkg::*;
;
  logic       PCLK, PRESETn = 0;
  logic       PSEL = 0, PENABLE = 0, PWRITE = 0;
  logic [2:0] PADDR = 0;
  logic [7:0] PWDATA = 0, PRDATA;
  logic       PREADY, PSLVERR;
  logic [7:0] temp_i = 60, pwm_o;
  logic       boost_i = 0, alarm_o;

  string figure = "";  // name of the figure being recorded, "" = not recording

  fan_ctrl dut (.*);

  initial begin
    PCLK = 0;
    forever #5 PCLK = ~PCLK;
  end

  // print just before the next rising edge
  always @(negedge PCLK) begin
    #4;
    if (figure != "")
      $display("WAVE %s PREADY=%0d PSEL=%0d PENABLE=%0d PWRITE=%0d PADDR=%0d PWDATA=0x%02H PRDATA=0x%02H PSLVERR=%0d temp_i=%0d boost_i=%0d alarm_clear=%0d state=%s pwm_o=%0d alarm_o=%0d",
        figure, PREADY, PSEL, PENABLE, PWRITE, PADDR, PWDATA, PRDATA, PSLVERR,
        temp_i, boost_i, dut.alarm_clear, dut.state.name(), pwm_o, alarm_o);
  end

  task automatic wait_cycles(input int n);
    repeat (n) @(negedge PCLK);
  endtask

  task automatic apb_transfer(input logic write, input logic [2:0] addr, input logic [7:0] data);
    @(negedge PCLK);  PSEL = 1; PWRITE = write; PADDR = addr; PWDATA = data;
    @(negedge PCLK);  PENABLE = 1;
    @(negedge PCLK);  PSEL = 0; PENABLE = 0; PWRITE = 0;
  endtask

  task automatic start(input string name);
    wait_cycles(2);
    figure = name;
  endtask

  task automatic stop();
    #5 figure = "";
  endtask

  initial begin
    wait_cycles(2);
    PRESETn = 1;

    start("write");
    wait_cycles(1);  apb_transfer(1, 0, 8'h01);  wait_cycles(2);
    stop();

    start("read");
    wait_cycles(1);  apb_transfer(0, 7, 8'h00);  wait_cycles(1);
    stop();

    start("error");
    wait_cycles(1);  apb_transfer(1, 1, 8'hFF);  wait_cycles(1);
    stop();

    temp_i = 50;
    start("boost");
    wait_cycles(2);  boost_i = 1;
    wait_cycles(3);  boost_i = 0;
    wait_cycles(2);
    stop();

    start("overtemp");
    wait_cycles(1);  temp_i = 85;
    wait_cycles(3);  temp_i = 50;
    wait_cycles(1);  apb_transfer(1, 0, 8'h05);  wait_cycles(2);
    stop();

    $finish;
  end
endmodule
