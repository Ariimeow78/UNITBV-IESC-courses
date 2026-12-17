// Fan speed: PWM_MIN + something extra for every degree above TEMP_ON
module fan_speed_calc
  import fan_pkg::*;
(
  input  state_t     state,
  input  logic [7:0] temp,
  input  logic [7:0] temp_on,
  input  logic [7:0] pwm_min,
  input  logic [7:0] pwm_max,
  input  logic [7:0] pwm_slope,  // PWM steps per degree, times 16
  output logic [7:0] pwm
);

  logic [7:0]  degrees;  // degrees above temp_on
  logic [15:0] curve;    // 16 bits, so the result does not overflow

  always_comb begin
    degrees = (temp > temp_on) ? temp - temp_on : 8'd0;
    curve   = 16'(pwm_min) + ((16'(degrees) * 16'(pwm_slope)) >> 4);  // >> 4 is / 16

    case (state)
      OFF:     pwm = 8'd0;
      RUN:     pwm = (curve > 16'(pwm_max)) ? pwm_max : curve[7:0];
      default: pwm = pwm_max;  // BOOST and OVERTEMP
    endcase
  end

endmodule
