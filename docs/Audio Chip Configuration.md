The following shows where different settings are on the board. (Page 36 of the docs)

![alt text](image.png)

Everything is MSB first, this means bit 9, bit 8, bit 7... bit 2, bit 1, bit 0

Reset Register: 
Registers to enable: 
0001111: Reset (Reset the state of it)
- 000000000

0000110: Power Down Control (un power down the stuff we will use
- bit 3 DACPD = 0
- bit 6 OUTPD  = 0
- bit 7 POWEROFF = 0,
- 000000111

0000100: Analog Audio Path Control (enable the DAC)
- bit 4: DACSEL = 1
- bit 3: BYPASS = 0 (don't let line in noise get through
- 000010010

0000101: Digital Audio Path Control
- Bit 3 DACMU = 0
- 000000000

0000111: Digital Audio Interface Format
- bit 1:0 FORMAT[1:0] = 11: DSP Mode 
- bit 3:2 IWL[1:0 (Input Word length) = 00: 16 bit audio
- bit 4: 1 = DSP Mode A
- bit 6 MS (Master Slave) = 1: Enable Master Mode
- 001010011

0001001: Active Control
- Bit 0: ACTIVE = 1
- 000000001

![alt text](Audio%20Chip%20Register%20Map.png)

