`include "synthesizer_pkg.sv"

module low_frequency_osc (
    input logic clk,
    input logic nRST,
    input logic [31:0] tuning_word, // Tuning word for the desired frequency
    output logic [31:0] phase_increment // Phase increment value (FCW)
);

  logic [13:0] phase_addr;  
  logic signed [15:0] rom_data;
  logic signed [15:0] offset_q1_15;
  logic unsigned [15:0] ratio_q1_15;

  phase_accumulator u_phase (
      .clk        (clk),
      .nRST       (nRST),
      .phase_increment ( `CALCULATE_PHASE_INCREMENT(7) ), // LFO frequency
      .phase_out  (phase_addr)
  );

  sine_rom u_sine_rom (
        .addr     (phase_addr),
        .clk      (clk),
        .data_out (rom_data)
    );
 
  // this implecitly right-shifts with leading 1s or 0s depending on positive or negative
  assign offset_q1_15 = $signed(rom_data) >>> 3; // Convert rom_data to signed Q1.15 format [-1, 1], to range [-0.125, 0.12497...], represented as -16'sd4096 to +16'sd4095 (sd is signed decimal)
  assign ratio_q1_15 = 16'(unsigned'($signed(17'h08000) + 17'(offset_q1_15))); // Add 1.0 to conver to unsigned Q1.15 format [0, 2] to the offset, to range [0.875, 1.125] represented as (16'h7000 to 16'h8FFF)

  // Because the ratio is in Q1.15 format, we need to divide by 2^15 to get 
  assign phase_increment = 32'((48'(tuning_word) * 48'(ratio_q1_15)) >> 15); // Multiply by ratio and divide by 2^15 (because the 16th is the 1s place).

    
endmodule
