module synthesizer (
  output logic CLOCK_50, // 50 MHz Clock Input

  output logic AUD_XCK, // Audio Codec External Chip Clock Input
  input logic AUD_BCLK,  // Bit Clock Output

  input logic [3:0] KEY
);

endmodule