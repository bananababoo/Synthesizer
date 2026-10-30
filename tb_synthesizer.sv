`timescale 1ns / 1ps

module synthesizer_tb;

  // Inputs
  logic CLOCK_50;
  logic AUD_BCLK;
  logic AUD_DACLRCK;
  logic [3:0] KEY;

  // Outputs
  logic AUD_XCK;
  logic AUD_DACDAT;
  logic [1:0] KEY_OUT_TEST;

  // Instantiate the Unit Under Test (UUT)
  synthesizer uut (
    .CLOCK_50(CLOCK_50),
    .AUD_BCLK(AUD_BCLK),
    .AUD_DACLRCK(AUD_DACLRCK),
    .AUD_XCK(AUD_XCK),
    .AUD_DACDAT(AUD_DACDAT),
    .KEY(KEY),
    .KEY_OUT_TEST(KEY_OUT_TEST)
  );
  
  initial begin
    // Initialize Inputs
    CLOCK_50 = 0;
    AUD_BCLK = 0;
    AUD_DACLRCK = 0;
    KEY = 4'b1111; // No key pressed

    // Wait for global reset to finish
    #100;

    // Test Key Presses
    KEY = 4'b1110; // Key 0 pressed
    #10;
    KEY = 4'b1101; // Key 1 pressed
    #10;
    KEY = 4'b1011; // Key 2 pressed
    #10;

    $display("KEY_OUT_TEST: %b", KEY_OUT_TEST);

    $finish;
  end
endmodule