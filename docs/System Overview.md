## Block Diagram
To Edit, download the draw.io extension by searching "Draw.io Integration", by Henning Dieteriches in the VSCode Extension Marketplace.

[![Alt Text](block_diagram.drawio.svg)](block_diagram.drawio.svg)

## Components
### FPGA: Altera DE2-115
- [Documentation](https://www.terasic.com.tw/cgi-bin/page/archive.pl?Language=English&CategoryNo=13&No=502&PartNo=4#contents)

![alt text](FGPA%20Layout.png)

### Audio Codec Chip:  WM8731
[Documentation](https://cdn.sparkfun.com/datasheets/Dev/Arduino/Shields/WolfsonWM8731.pdf) and on Altera Docs pg. 55
24 Bit
Configured by serial I2C
The audio codec needs a clock, to sync with, which we input. However this clock must be at 12.288 MHz. [Why?](why/Audio%20Clock%20Rate.md)
Can input 16, 20, 24, 32 bit audio

Stages seem to be:
- Initilize Audio Codec w/ settings
- Tone Selection via Inputs
- Tone Production
- Send Tone to Audio Codec

### Clock:
![alt text](Clock%20Pins.png)

### Push Buttons
![alt text](Push%20Buttons.png)