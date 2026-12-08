`timescale 1ns/1ps
`include "synthesizer_pkg.sv"

// Testbench for the low frequency oscillator (LFO) module.
// Dosn't work cause we restructured stuff to use the voice_bank module instead of the lfo module directly.

module tb_lfo;

  logic clk;
  logic nRST;
  logic [31:0] tuning_word;
  logic [31:0] phase_increment;

  low_frequency_osc dut (
    .clk(clk),
    .nRST(nRST),
    .tuning_word(tuning_word), // 440 Hz
    .phase_increment(phase_increment)
  );

  always #40.69 clk = ~clk; // 12.288 Mhz clock, period = 81.4 ns, frequency = 12.288 MHz

  initial begin

    clk = 0;
    nRST = 0;
    @(posedge clk);
    @(posedge clk);
    #1 nRST = 1;

    tuning_word = `CALCULATE_PHASE_INCREMENT(400);
    #50000;
    $stop;
  end

endmodule
