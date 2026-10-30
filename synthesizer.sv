module synthesizer (
  input logic CLOCK_50, // 50 MHz Clock Input
  input logic AUD_BCLK,  // Bit Clock Output
  input logic AUD_DACLRCK, // DAC Left Right Clock

  output logic AUD_XCK, // Audio Codec External Chip Clock Input
  output logic AUD_DACDAT,	

  input logic [3:0] KEY,
  output logic [1:0] KEY_OUT_TEST
);

always_ff @(posedge CLOCK_50) begin
  casez (KEY)
    4'b1110: KEY_OUT_TEST = 2'b01; // Key 0 pressed
    4'b1101: KEY_OUT_TEST = 2'b10; // Key 1 pressed
    4'b1011: KEY_OUT_TEST = 2'b11; // Key 2 pressed
    4'b0111: KEY_OUT_TEST = 2'b00; // Key 3 pressed
    default: KEY_OUT_TEST = 2'b00; // No key pressed
  endcase
end

endmodule