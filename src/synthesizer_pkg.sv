`ifndef SYNTHESIZER_PKG_SV
`define SYNTHESIZER_PKG_SV

package synthesizer_pkg;

  // needs real type for frequency because the division will be done in real, and the result will be rounded to the nearest integer
  // freq_hz must be an integer number of Hz
`define CALCULATE_PHASE_INCREMENT(freq_hz) \
    32'(((64'(freq_hz) << 32) + 64'd24000) / 64'd48000)


// freq_x256 is frequency in Hz multiplied by 256 (8 fractional bits)
`define CALCULATE_PHASE_INCREMENT_Q8(freq_x256) \
    32'(((64'(freq_x256) << 24) + 64'd24000) / 64'd48000)


endpackage

`endif
