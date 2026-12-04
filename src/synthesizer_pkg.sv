`ifndef SYNTHESIZER_PKG_SV
`define SYNTHESIZER_PKG_SV

package synthesizer_pkg;

  // needs real type for frequency because the division will be done in real, and the result will be rounded to the nearest integer
  // freq_hz must be an integer number of Hz
`define CALCULATE_PHASE_INCREMENT(freq_hz) \
    unsigned'(32'(((64'(freq_hz) << 32) + 64'd24000) / 64'd48000))


endpackage

`endif
