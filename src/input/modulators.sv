module lfo_input(
    input  logic             clk,
    input  logic             n_rst,
    input  logic [17:0]      sw, // switch pins, active-high
    output logic             lfo_en
);

  assign lfo_en = sw[0];

endmodule
