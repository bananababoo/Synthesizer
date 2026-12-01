Audio Generation

DDS: Direct Digital Synthesis

The first step, is given a frequency $$f$$ you need to find the phase increment. Because we are running at 48 kHz, and the phase accumulator width is 32 bits, the formula for the phase increment is $$\Delta f = \frac{f * 2^{32}}{48000}$$. This is how much along the sin wave is needed to go.

