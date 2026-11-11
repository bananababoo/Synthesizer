`timescale 1ns / 1ps

module tb_synthesizer;

  // Inputs
  logic tb_clk;
  logic AUD_BCLK;
  logic AUD_DACLRCK;
  logic [3:0] KEY;

  // Outputs
  logic AUD_XCK;
  logic AUD_DACDAT;
  logic [1:0] KEY_OUT_TEST;

  // Instantiate the Unit Under Test (UUT)
  synthesizer uut (
    .CLOCK_50(tb_clk),
    .AUD_BCLK(AUD_BCLK),
    .AUD_DACLRCK(AUD_DACLRCK),
    .AUD_XCK(AUD_XCK),
    .AUD_DACDAT(AUD_DACDAT),
    .KEY(KEY),
    .KEY_OUT_TEST(KEY_OUT_TEST)
  );

  always begin
    #10 tb_clk = ~tb_clk;
  end
  
  initial begin
    // Initialize Inputs
    tb_clk = 0;
    AUD_BCLK = 0;
    AUD_DACLRCK = 0;
    KEY = 4'b1111; // No key pressed

    // Wait for global reset to finish
    #100;

    // Test Key Presses
    KEY = 4'b1110; // Key 0 pressed
    #15;
    KEY = 4'b1101; // Key 1 pressed
    #23;
    KEY = 4'b1011; // Key 2 pressed
    #46;

    $display("KEY_OUT_TEST: %b", KEY_OUT_TEST);

    $stop;
  end
endmodule
