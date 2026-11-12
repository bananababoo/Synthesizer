module phase_accumulator (
    input logic clk,
    input logic nRST,
    input logic [31:0] phase_increment, // increment value (FCW)
    output logic [13:0] phase_out
);
    logic [31:0] phase_reg;

    always_ff @(posedge clk or negedge nRST) begin
        if (!nRST) begin
            phase_reg <= 32'd0;
        end else begin
            phase_reg <= phase_reg + phase_increment;
        end
    end

    assign phase_out = phase_reg[31:18]; // Take the upper 14 bits for the phase output
endmodule
