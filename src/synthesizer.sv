`timescale 1 ps / 1 ps
`include "synthesizer_pkg.sv"


module synthesizer (
  input logic CLOCK_50, // 50 MHz Clock Input
  input logic AUD_BCLK,  // Bit Clock Output
  input logic AUD_DACLRCK, // DAC Left Right Clock

  output logic AUD_XCK, // Audio Codec External Chip Clock Input
  output logic AUD_DACDAT,	

  output logic I2C_SCLK, // I2C Clock
  inout wire I2C_SDAT, // I2C Data

  input logic LFO_SWITCH,
  input logic [3:0] TONE_SWITCH,
  input logic [2:0] CHORD_SWITCH,
  input logic [3:0] KEY,
  output logic [1:0] KEY_OUT_TEST
);

logic nRST; 
logic pll_locked;
logic CONFIGURING_FINISHED;
logic [1:0] rst_sync;
logic signed [15:0] sample;
logic [3:0][31:0] ftw;
logic [3:0] note_en;

always_ff @(posedge CLOCK_50 or negedge pll_locked) begin
    if (!pll_locked) rst_sync <= 2'b00;
    else rst_sync <= {rst_sync[0], 1'b1}; // pll_locked is a async signal, and its better if rst is synchronized
end

assign nRST = rst_sync[1];

configure_codec configure_codec_inst(
  .nRST(nRST),
  .clk(CLOCK_50),
  .I2C_SDA(I2C_SDAT),
  .DONE(CONFIGURING_FINISHED),
  .I2C_SCL(I2C_SCLK)
);

clock clock_inst (
	.areset(1'b0),
	.inclk0(CLOCK_50),
	.c0(AUD_XCK),
	.locked(pll_locked)
);


note_input button_input (
  .clk(CLOCK_50),
  .n_rst(nRST),
  .key_n(KEY),
  .tone_sw(TONE_SWITCH),
  .chord_sw(CHORD_SWITCH),
  .ftw(ftw),
  .note_on(note_en)
);

voice_bank voice_bank (
  .xck(AUD_XCK),
  .nRST(nRST),
  .sample_clk(AUD_DACLRCK),
  .lfo_en(LFO_SWITCH),
  .note_en(note_en),
  .ftw(ftw),
  .pcm_sample(sample)
);

serializer serializer (
  .clk(AUD_XCK),
  .nRST(nRST),
  .AUD_BCLK(AUD_BCLK),
  .AUD_DACLRCK(AUD_DACLRCK),
  .sample(sample),
  .AUD_DACDAT(AUD_DACDAT)
);

typedef enum logic [1:0] {
  CONFIGURING,
  ACTIVE
} state_t;

state_t state;

always_ff @(posedge CLOCK_50) begin
  if (!nRST) begin
    state <= CONFIGURING;
  end else begin
    case (state)
      CONFIGURING: if (CONFIGURING_FINISHED) state <= ACTIVE;
      ACTIVE: state <= ACTIVE;
      default: state <= CONFIGURING;
    endcase
  end
end

always_ff @(posedge CLOCK_50) begin
  casez (KEY)
    4'b1110: KEY_OUT_TEST <= 2'b01; // Key 0 pressed
    4'b1101: KEY_OUT_TEST <= 2'b10; // Key 1 pressed
    4'b1011: KEY_OUT_TEST <= 2'b11; // Key 2 pressed
    4'b0111: KEY_OUT_TEST <= 2'b00; // Key 3 pressed
    default: KEY_OUT_TEST <= 2'b00; // No key pressed
  endcase
end

endmodule
