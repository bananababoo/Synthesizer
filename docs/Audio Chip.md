The FPGA talks to the same Audio Chip in 2 ways: I2C and I2S. I2C basically sets up the music player while the I2S feeds it the music.

I2C (Configuring the CODEC):
The WM8731 (Audio CODEC) contains registers (small storage locations holding settings). The FPGA writes values to those registers.
The settings include: DAC for playback, 16-bit samples, I2S audio format, and settings for the 48 kHz with the 12.288 MHz clock
I2C uses two wires: I2C_SCLK (clock that times configuration transfers) and I2C_SDAT (Data carrying the register settings)
You usually just configure the I2C at startup and only touch it again when settings need to be changed (not every waveform needs to be sent through I2C)

I2S (Sending the waveform samples):
Once the CODEC is configured, it needs a continuous stream of amplitude numbers (for the square wave, it would alternate between +- some value). The tone generator would produce those numbers while the I2S transmitter converts each number into a sequence of bits and sends it to the CODEC.
The output interface uses AUD_DACDAT (carries the sample bits), AUD_BCLK (times individual bits), and AUD_DACLRCK (identifies left and right channel timings [a complete left-right frame contains one sample for the left channel and one for the right]) and at 48 kHz, we send 48,000 frames per second

How a 16-bit number gets sent:
Inside the FGPA, a sample could exist as "logic signed [15:0] sample;" which holds all 16 bits together. The I2S transmitter sends them one at a time starting from the most significant bit using the BCLK. The first sample bit begins one bit-clock period after the left/right signal changes.
The number of BCLK cycles per frame depends on the chosen channel-slot arangement (aka, 16-bit samples don't automatically establish what BCLK frequency we would be using)

Where the 12.288 MHz clock fits:
The clock for the 12.288 MHz is MCLK, connected through AUD_XCK. It is seperate from both I2C configuration clock and the I2S bit clock.

If we operate in CODEC Master Mode (CODEC itself generates and outputs the serial audio interface clocks):
--> FPGA supplies MCLK to the CODEC
--> CODEC supplies BCLK and LRCK to the FPGA
--> FPGA sends sample bits on DACDAT following those clocks

What this means:
I2C configuration controller: intializes the CODEC registers
Tone Generator: Calculate the next amplitude sample
I2S transmitter: Send that sample with the correct channel and bit timing