`include "synthesizer_pkg.sv"

module voice_bank_single (
    input  logic clk,
    input  logic nRST,
    input  logic sample_en,
    input  logic pitch_osc_en,
    input  logic [31:0] phase_inc,

    output logic signed [15:0] pcm_sample
);

    logic [13:0] phase_addr;
    logic start_sample;
    logic [31:0] phase_inc_osc;
    logic [31:0] phase_inc_out;
    logic [13:0] rom_addr;
    logic signed [15:0] rom_data;

    assign start_sample = nRST && sample_en;

    low_frequency_osc pitch_osc (
        .clk(clk),
        .nRST(nRST),
        .tuning_word(phase_inc), // 440 Hz
        .phase_increment(phase_inc_osc)
    );

    assign phase_inc_out = pitch_osc_en ? phase_inc_osc : phase_inc;
    
    phase_accumulator u_phase (
        .clk        (clk),
        .nRST       (nRST),
        .phase_increment  (phase_inc_out),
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
            pcm_sample   <= 16'sd0;
        end else begin
            pcm_sample   <= rom_data;
        end
    end


endmodule
