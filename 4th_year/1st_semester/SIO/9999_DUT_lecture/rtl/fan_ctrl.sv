// Top level: only connects the three modules
module fan_ctrl
  import fan_pkg::*;
(
  // APB interface
  input  logic       PCLK,
  input  logic       PRESETn,
  input  logic       PSEL,
  input  logic       PENABLE,
  input  logic       PWRITE,
  input  logic [2:0] PADDR,
  input  logic [7:0] PWDATA,
  output logic [7:0] PRDATA,
  output logic       PREADY,
  output logic       PSLVERR,

  // sensor and button interface
  input  logic [7:0] temp_i,
  input  logic       boost_i,

  // output interface
  output logic [7:0] pwm_o,
  output logic       alarm_o
);

  state_t     state;
  logic       enable, sw_boost, alarm_clear, boost;
  logic [7:0] temp_on, temp_crit, pwm_min, pwm_max, pwm_slope;

  assign boost   = enable && (boost_i || sw_boost);
  assign alarm_o = (state == OVERTEMP);

  fan_regs u_regs (
    .PCLK, .PRESETn, .PSEL, .PENABLE, .PWRITE, .PADDR, .PWDATA,
    .PRDATA, .PREADY, .PSLVERR,
    .state, .pwm(pwm_o),
    .enable, .sw_boost, .alarm_clear,
    .temp_on, .temp_crit, .pwm_min, .pwm_max, .pwm_slope
  );

  fan_fsm u_fsm (
    .clk(PCLK), .rst_n(PRESETn), .temp(temp_i),
    .temp_on, .temp_crit, .enable, .boost, .alarm_clear,
    .state
  );

  fan_speed_calc u_speed (
    .state, .temp(temp_i), .temp_on, .pwm_min, .pwm_max, .pwm_slope,
    .pwm(pwm_o)
  );

endmodule
