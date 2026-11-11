The FPGA talks to the same Audio Chip in 2 ways: I2C and I2S. I2C basically sets up the music player while the I2S feeds it the music.

I2C (Configuring the CODEC):
The WM8731 (Audio CODEC) contains registers (small storage locations holding settings). The FPGA writes values to those registers.
The settings include: DAC for playback, 16-bit samples, I2S audio format, and settings for the 48 kHz with the 12.288 MHz clock
I2C uses two wires: I2C_SCLK (clock that times configuration transfers) and I2C_SDAT (Data carrying the register settings)
You usually just configure the I2C at startup and only touch it again when settings need to be changed (not every waveform needs to be sent through I2C) [How?, which bits specifically corrospond to the things we need to change?]

Sending the waveform samples:
Once the CODEC is configured, it needs a continuous stream of amplitude numbers (for the square wave, it would alternate between +- some value). The tone generator would produce those numbers while the transmitter converts each number into a sequence of bits and sends it to the CODEC.
The output interface uses AUD_DACDAT (carries the sample bits), AUD_BCLK (times individual bits), and AUD_DACLRCK (identifies left and right channel timings [a complete left-right frame contains one sample for the left channel and one for the right]) and at 48 kHz, we send 48,000 frames per second.

How a 16-bit number gets sent:
Inside the FGPA, a sample could exist as "logic signed [15:0] sample;" which holds all 16 bits together. The transmitter sends them one at a time starting from the most significant bit using the BCLK. The first sample bit begins one bit-clock period after the left/right signal changes.
The number of BCLK cycles per frame depends on the chosen channel-slot arangement (aka, 16-bit samples don't automatically establish what BCLK frequency we would be using). The first bit's timing depends on the audio interface mode.

There are 4 audio interface modes:
- Left Justified
- Right Justified
- I2S
- DSP Mode (A/B)

I think we should use DSP Mode A

![alt text](why/DSP%20Mode%20A%20Audio%20Interface%20Mode.png)

Where the 12.288 MHz clock fits:
The clock for the 12.288 MHz is MCLK, connected through AUD_XCK. It is seperate from both I2C configuration clock and the I2S bit clock.

If we operate in CODEC Master Mode (CODEC itself generates and outputs the serial audio interface clocks):
--> FPGA supplies MCLK (Master Clock) to the CODEC
--> CODEC supplies BCLK (Bit Clock) and DACLRC (Digital to Aanalog Converter Left Right Clock) to the FPGA
--> FPGA sends sample bits on DACDAT following those clocks

The datasheet says "In Master mode, DACLRC and ADCLRC will be output with a 50:50 mark-space ratio with BCLK
output at 64 x base frequency (i.e. 48 kHz)" The LRC part of this sentance I think is wrong in the case of DSP, as their chart shows a LRC signal only pulsing once every 64 x base frequency. We will assume that it properly pulses the correct LRC singal.

DACLRC and ADCLRC must always change on the falling edge of BCLK,

What this means:
I2C configuration controller: intializes the CODEC registers
Tone Generator: Calculate the next amplitude sample
I2S transmitter: Send that sample with the correct channel and bit timing