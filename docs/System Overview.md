
## Block Diagram
To Edit, download the draw.io extension by searching "Draw.io Integration", by Henning Dieteriches in the VSCode Extension Marketplace.

[![Alt Text](block_diagram.drawio.svg)](block_diagram.drawio.svg)

## Components
### FPGA: Altera DE2-115 EP4CE115F29C7
- [Documentation](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=13&No=502&PartNo=4#contents)

![alt text](FGPA%20Layout.png)

### Audio Codec Chip:  WM8731
[Documentation](https://cdn.sparkfun.com/datasheets/Dev/Arduino/Shields/WolfsonWM8731.pdf) and on Altera Docs pg. 55
Configured by serial I2C

[How does the audio chip work?](Audio%20Chip.md)

The audio codec needs a clock, to sync with, which we input. This clock must be at 12.288 MHz. [Why?](why/Audio%20Clock%20Rate.md)
We will use 16 bits of audio. [Why?](Design%20Decision%20to%20Make.md)
We will use DSP Mode A Audio Interface Mode [Why?

Stages seem to be:
- Initilize Audio Codec w/ settings
- Tone Selection via Inputs
- Tone Production
- Send Tone to Audio Codec

- I2C settings:

Audio Codec Settings to set:


![alt text](Audio%20Codec%20Pins%20and%20Interface.png)
We only care about DAC (Digital to Analog), and not ADC (Analog to Digital)

XCK is the baseline clock rate, the 12.288 MHz. 
![Audio Coded Clock Diagram](why/DSP%20Mode%20A%20Audio%20Interface%20Mode.png)



### Clock:
To get the 12.288 MHz needed to run the , we can use a PLL to generate the frequency.
MCLK = 12.288 MHZ


![alt text](Clock%20Pins.png)

### Push Buttons
![alt text](Push%20Buttons.png)