`ifndef SYNTHESIZER_PKG_SV
`define SYNTHESIZER_PKG_SV

package synthesizer_pkg;

  // needs real type for frequency because the division will be done in real, and the result will be rounded to the nearest integer
  `define CALCULATE_PHASE_INCREMENT(frequency)\
   32'(longint'((real'(frequency) * (2.0 ** 32) / 48000.0) + 0.5))

endpackage

`endif
