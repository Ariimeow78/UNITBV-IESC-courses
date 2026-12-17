// APB slave: holds the configuration registers
module fan_regs
  import fan_pkg::*;
(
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

  // status, read by software
  input  state_t     state,
  input  logic [7:0] pwm,

  // configuration, used by the other modules
  output logic       enable,
  output logic       sw_boost,
  output logic       alarm_clear,
  output logic [7:0] temp_on,
  output logic [7:0] temp_crit,
  output logic [7:0] pwm_min,
  output logic [7:0] pwm_max,
  output logic [7:0] pwm_slope
);

  localparam logic [2:0] ADDR_CTRL        = 3'd0;
  localparam logic [2:0] ADDR_STATUS      = 3'd1;  // read only
  localparam logic [2:0] ADDR_TEMP_ON     = 3'd2;
  localparam logic [2:0] ADDR_TEMP_CRIT   = 3'd3;
  localparam logic [2:0] ADDR_PWM_MIN     = 3'd4;
  localparam logic [2:0] ADDR_PWM_MAX     = 3'd5;
  localparam logic [2:0] ADDR_PWM_SLOPE   = 3'd6;
  localparam logic [2:0] ADDR_PWM_CURRENT = 3'd7;  // read only

  logic access;  // APB access phase
  logic write;

  assign access = PSEL && PENABLE;
  assign write  = access && PWRITE;

  assign PREADY  = 1'b1;  // no wait states
  assign PSLVERR = write && (PADDR == ADDR_STATUS || PADDR == ADDR_PWM_CURRENT);

  // register writes
  always_ff @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
      enable      <= 1'b0;
      sw_boost    <= 1'b0;
      alarm_clear <= 1'b0;
      temp_on     <= 8'd40;
      temp_crit   <= 8'd85;
      pwm_min     <= 8'd64;
      pwm_max     <= 8'd255;
      pwm_slope   <= 8'd80;  // 80/16 = 5 PWM steps per degree
    end else begin
      alarm_clear <= 1'b0;   // cleared by hardware, so it is a one cycle pulse

      if (write) begin
        case (PADDR)
          ADDR_CTRL: begin
            enable      <= PWDATA[0];
            sw_boost    <= PWDATA[1];
            alarm_clear <= PWDATA[2];
          end
          ADDR_TEMP_ON:   temp_on   <= PWDATA;
          ADDR_TEMP_CRIT: temp_crit <= PWDATA;
          ADDR_PWM_MIN:   pwm_min   <= PWDATA;
          ADDR_PWM_MAX:   pwm_max   <= PWDATA;
          ADDR_PWM_SLOPE: pwm_slope <= PWDATA;
          default: ;  // read only registers ignore writes
        endcase
      end
    end
  end

  // register reads
  always_comb begin
    case (PADDR)
      ADDR_CTRL:        PRDATA = {5'b0, alarm_clear, sw_boost, enable};
      ADDR_STATUS:      PRDATA = {6'b0, state};
      ADDR_TEMP_ON:     PRDATA = temp_on;
      ADDR_TEMP_CRIT:   PRDATA = temp_crit;
      ADDR_PWM_MIN:     PRDATA = pwm_min;
      ADDR_PWM_MAX:     PRDATA = pwm_max;
      ADDR_PWM_SLOPE:   PRDATA = pwm_slope;
      ADDR_PWM_CURRENT: PRDATA = pwm;
      default:          PRDATA = 8'h00;
    endcase
  end

endmodule
