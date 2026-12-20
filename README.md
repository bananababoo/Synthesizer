# FPGA Audio Synthesizer

A four-voice digital synthesizer written in SystemVerilog for the Altera DE2-115
(Cyclone IV E), using direct digital synthesis and the on-board WM8731 audio codec.
Built for Purdue SoCET (Fall 2026) by Alex, Hari, Oliver and Yogith.

## Features
- Four push buttons play four notes, alone or together
- Key switches (A, G, F, E, D) and chord switches
- 7 Hz vibrato (LFO)

## Building
1. Open `synthesizer.qpf` in Quartus Prime Standard 23.1.
2. Regenerate the PLL (not included for licensing reasons): ALTPLL named `clock`,
   `inclk0` = 50 MHz, `c0` = 12.288 MHz, with `areset` and `locked` ports.
   Save it in `ip/clock/` and add the `.qip` to the project.
3. Make sure `src/tone/sine_lut_16bit.hex` is in the project directory.
4. Compile and program the board over USB-Blaster (SW19 set to RUN).
5. Connect a powered speaker to the green LINE OUT jack.

## Layout
`src/` design sources · `tb/` testbenches · `docs/` design notes
