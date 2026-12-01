package synthesizer_pkg;

  function automatic integer calculate_phase_increment(input real frequency);
      real scaled; // So the math works out correctly with floating point
      begin
          scaled = (frequency * (2.0 ** 32)) / 48000.0; // 48 kHz sample rate
          calculate_phase_increment = integer '(scaled + 0.5); // round to nearest integer
      end
  endfunction

endpackage
