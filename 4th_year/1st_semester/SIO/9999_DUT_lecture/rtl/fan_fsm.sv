// State machine of the fan
module fan_fsm
  import fan_pkg::*;
(
  input  logic       clk,
  input  logic       rst_n,
  input  logic [7:0] temp,
  input  logic [7:0] temp_on,
  input  logic [7:0] temp_crit,
  input  logic       enable,
  input  logic       boost,
  input  logic       alarm_clear,
  output state_t     state
);

  state_t next_state;

  // state register (flip-flops)
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) state <= OFF;
    else        state <= next_state;
  end

  // next state (combinational)
  always_comb begin
    next_state = state;  // default: stay, this also avoids latches

    case (state)
      OFF: begin
        if (enable && temp > temp_on) next_state = RUN;
      end
      RUN: begin
        if (!enable || temp <= temp_on) next_state = OFF;
        else if (boost)                 next_state = BOOST;
      end
      BOOST: begin
        if (!boost) next_state = RUN;
      end
      OVERTEMP: begin
        if (alarm_clear) next_state = RUN;
      end
      default: next_state = OFF;
    endcase

    // safety: overheating wins over everything, even when disabled
    if (temp >= temp_crit) next_state = OVERTEMP;
  end

endmodule
