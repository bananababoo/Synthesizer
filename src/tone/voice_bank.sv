`include "synthesizer_pkg.sv"

module voice_bank #(
    parameter int unsigned NUM_VOICES = 4 
) (
    input  logic xck,
    input  logic nRST,
    input logic sample_clk,
    input logic lfo_en,
    input logic [NUM_VOICES-1:0] note_en,
    input logic [NUM_VOICES-1:0][31:0] ftw,
    output logic signed [15:0] pcm_sample
    );
    localparam int WIDTH = $clog2(NUM_VOICES+3);
    logic [NUM_VOICES-1:0][31:0] voice_phase;
    logic [31:0] lfo_phase;
    logic signed[15:0] lfo_sample;
    logic [15:0] lfo_ratio;
    logic [13:0] rom_addr;
    logic signed[15:0] rom_data;

    sine_rom u_sine_rom (
        .addr     (rom_addr),
        .clk      (xck),
        .data_out (rom_data)
    );

    low_frequency_osc lfo (
        .lfo_sample(lfo_sample),
        .ratio(lfo_ratio)
    );
    logic [NUM_VOICES-1:0][31:0] mod_ftw;
    logic [WIDTH-1 :0] voice_idx;
    logic done;
    logic sample_clk_d;
    logic sample_clk_posedge;
    always_ff @(posedge xck or negedge nRST) begin
        if (!nRST) sample_clk_d <= 1'b0;
        else       sample_clk_d <= sample_clk;
    end
    assign sample_clk_posedge = sample_clk & !sample_clk_d;
    
    logic signed[(16+$clog2(NUM_VOICES)) - 1:0] voice_sum;

    always_ff @(posedge xck or negedge nRST) begin
        if (!nRST) pcm_sample <= 0;
        else if (sample_clk_posedge && note_en[0]) begin
            pcm_sample <= pcm_sample + 150;
        end else begin 
            pcm_sample <= pcm_sample;
        end
    end
    // always_ff @(posedge xck or negedge nRST) begin
    //     if (!nRST) begin
    //         pcm_sample <= 16'sd0;
    //         voice_idx <= '0;
    //         voice_phase <= '0;
    //         lfo_phase <= '0;
    //         voice_sum <= '0;
    //         lfo_sample <= '0;
    //         mod_ftw <= '0;
    //         rom_addr <= '0;
    //         done <= 1'b1;
    //     end else if (sample_clk_posedge) begin
    //         voice_idx <= '0;
    //         voice_sum <= '0;
    //         done <= 1'b0;
    //         for (int unsigned v = 0; v < NUM_VOICES; v++) begin
    //             mod_ftw[v] <= 32'((48'(ftw[v]) * 48'(lfo_en ? lfo_ratio : 16'h8000)) >> 15);    
    //         end
    //     end else if (!done) begin
    //         if (voice_idx == NUM_VOICES + 2) begin
    //             done <= 1'b1;
    //             lfo_sample <= rom_data;
    //             pcm_sample <= 16'(voice_sum >>> $clog2(NUM_VOICES));
    //         end else begin
    //             if (voice_idx >= 2 && voice_idx <= NUM_VOICES + 1 && note_en[voice_idx - 2]) voice_sum <= voice_sum + (16+$clog2(NUM_VOICES))'(rom_data);
    //             if (voice_idx <= NUM_VOICES - 1) begin
    //                 rom_addr <= 14'((voice_phase[voice_idx] + mod_ftw[voice_idx]) >> 18);
    //                 voice_phase[voice_idx] <= (voice_phase[voice_idx] + mod_ftw[voice_idx]);
    //             end
    //             if (voice_idx == NUM_VOICES) begin
    //                 lfo_phase <= lfo_phase + `CALCULATE_PHASE_INCREMENT(7);
    //                 rom_addr <= lfo_phase[31:18];
    //             end
    //             voice_idx <= voice_idx + 1;
    //         end
    //     end
    // end

        








endmodule