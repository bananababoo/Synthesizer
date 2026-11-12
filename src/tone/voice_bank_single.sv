module voice_bank_single (
    input  logic clk,
    input  logic nRST,
    input  logic sample_en,

    input  logic [31:0] phase_inc,

    output logic sample_valid,
    output logic signed [15:0] pcm_sample
);

    logic [13:0] phase_addr;
    logic start_sample;

    logic [13:0] rom_addr;
    logic signed [15:0] rom_data;

    assign start_sample = nRST && sample_en;

    phase_accumulator u_phase (
        .clk        (clk),
        .nRST       (nRST),
        .phase_increment  (start_sample ? phase_inc : 32'd0),
        .phase_out  (phase_addr)
    );

    assign rom_addr = phase_addr;

    sine_rom u_sine_rom (
        .addr     (rom_addr),
        .clk      (clk),
        .data_out (rom_data)
    );

    always_ff @(posedge clk) begin
        if (!nRST) begin
            sample_valid <= 1'b0;
            pcm_sample   <= 16'sd0;
        end else begin
            sample_valid <= start_sample;
            pcm_sample   <= rom_data;
        end
    end


endmodule
