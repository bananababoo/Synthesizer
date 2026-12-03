`include "synthesizer_pkg.sv"

module voice_bank #(
    parameter int unsigned NUM_VOICES = 4
) (
    input  logic                        xck,
    input  logic                        nRST,
    input  logic                        sample_clk,
    input  logic                        lfo_en,
    input  logic [NUM_VOICES-1:0]       note_en,
    input  logic [NUM_VOICES-1:0][31:0] ftw,
    output logic signed [15:0]          pcm_sample
);
    localparam int SHIFT = (NUM_VOICES > 1) ? $clog2(NUM_VOICES) : 0;
    localparam int SUM_W = 16 + SHIFT;
    localparam int IDX_W = $clog2(NUM_VOICES + 3);
    localparam int V_W   = (NUM_VOICES > 1) ? $clog2(NUM_VOICES) : 1;
    localparam logic [31:0] LFO_INC = `CALCULATE_PHASE_INCREMENT(7.0);

    logic [NUM_VOICES-1:0][31:0] voice_phase;
    logic [NUM_VOICES-1:0][31:0] mod_ftw;
    logic [31:0]                 lfo_phase;
    logic signed [15:0]          lfo_sample;
    logic [15:0]                 lfo_ratio;
    logic [13:0]                 rom_addr;
    logic signed [15:0]          rom_data;

    sine_rom u_sine_rom (
        .addr     (rom_addr),
        .clk      (xck),
        .data_out (rom_data)
    );

    low_frequency_osc lfo (
        .lfo_sample (lfo_sample),
        .ratio      (lfo_ratio)
    );

    // 1. Synchronize external/CDC inputs into the xck domain
    logic sample_clk_s1, sample_clk_s2, sample_clk_s3;
    logic [NUM_VOICES-1:0] note_en_s1, note_en_s2;
    logic lfo_en_s1, lfo_en_s2;
    logic sample_clk_posedge;

    always_ff @(posedge xck or negedge nRST) begin
        if (!nRST) begin
            sample_clk_s1 <= 1'b0;
            sample_clk_s2 <= 1'b0;
            sample_clk_s3 <= 1'b0;
            note_en_s1    <= '0;
            note_en_s2    <= '0;
            lfo_en_s1     <= 1'b0;
            lfo_en_s2     <= 1'b0;
        end else begin
            sample_clk_s1 <= sample_clk;
            sample_clk_s2 <= sample_clk_s1;
            sample_clk_s3 <= sample_clk_s2;
            note_en_s1    <= note_en;
            note_en_s2    <= note_en_s1;
            lfo_en_s1     <= lfo_en;
            lfo_en_s2     <= lfo_en_s1;
        end
    end

    assign sample_clk_posedge = sample_clk_s2 & ~sample_clk_s3;

    // 2. Explicit-width wires (avoids Quartus size-cast bugs)
    logic [IDX_W-1:0]            voice_idx;
    logic [V_W-1:0]              v_idx;
    logic [15:0]                 eff_ratio;
    logic [NUM_VOICES-1:0][47:0] ftw_prod;
    logic [31:0]                 next_voice_phase;
    logic signed [SUM_W-1:0]     rom_data_ext;
    logic signed [SUM_W-1:0]     voice_sum;
    logic [1:0]                  pipe_note_en;
    logic                        done;

    assign v_idx            = voice_idx[V_W-1:0];
    assign eff_ratio        = lfo_en_s2 ? lfo_ratio : 16'h8000;
    assign next_voice_phase = voice_phase[v_idx] + mod_ftw[v_idx];

    always_comb begin
        for (int unsigned v = 0; v < NUM_VOICES; v++) begin
            ftw_prod[v] = {16'd0, ftw[v]} * {32'd0, eff_ratio};
        end
    end

    generate
        if (SHIFT == 0) begin : gen_no_ext
            assign rom_data_ext = rom_data;
        end else begin : gen_sign_ext
            assign rom_data_ext = $signed({{SHIFT{rom_data[15]}}, rom_data});
        end
    endgenerate

    // 3. TDM Pipeline & Accumulator
    always_ff @(posedge xck or negedge nRST) begin
        if (!nRST) begin
            pcm_sample   <= 16'sd0;
            voice_idx    <= '0;
            voice_phase  <= '0;
            lfo_phase    <= '0;
            voice_sum    <= '0;
            lfo_sample   <= 16'sd0;
            mod_ftw      <= '0;
            rom_addr     <= '0;
            pipe_note_en <= 2'b00;
            done         <= 1'b1;
        end else if (sample_clk_posedge) begin
            voice_idx    <= '0;
            voice_sum    <= '0;
            pipe_note_en <= 2'b00;
            done         <= 1'b0;
            for (int unsigned v = 0; v < NUM_VOICES; v++) begin
                mod_ftw[v] <= ftw_prod[v][46:15];
            end
        end else if (!done) begin
            if (voice_idx == IDX_W'(NUM_VOICES + 2)) begin
                done         <= 1'b1;
                lfo_sample   <= rom_data;
                pcm_sample   <= $signed(voice_sum[SUM_W-1 : SHIFT]);
                pipe_note_en <= 2'b00;
            end else begin
                // Accumulate sample that was requested 2 cycles ago
                if (pipe_note_en[1]) begin
                    voice_sum <= voice_sum + rom_data_ext;
                end

                // Issue voice ROM addresses (slots 0 .. NUM_VOICES-1)
                if (voice_idx < IDX_W'(NUM_VOICES)) begin
                    rom_addr           <= next_voice_phase[31:18];
                    voice_phase[v_idx] <= next_voice_phase;
                    pipe_note_en       <= {pipe_note_en[0], note_en_s2[v_idx]};
                end else begin
                    pipe_note_en       <= {pipe_note_en[0], 1'b0};
                end

                // Issue LFO ROM address in first drain slot (slot NUM_VOICES)
                if (voice_idx == IDX_W'(NUM_VOICES)) begin
                    rom_addr  <= lfo_phase[31:18];
                    lfo_phase <= lfo_phase + LFO_INC;
                end

                voice_idx <= voice_idx + 1'b1;
            end
        end
    end

endmodule
