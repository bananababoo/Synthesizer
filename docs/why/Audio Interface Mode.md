The main difference between the audio interface modes is the timeing offset.

Notice how depending on the interface mode, the first bit is in a different place:

Left Justified, The first bit is alligned with DACLRC
![alt text](../Audio%20Codec%20Clock%20Diagram.png)

I2S:
 The first bit is 1 clock cycle after DACLRC. This is a problem because we would need to keep track of more state
![alt text](I2S%20Audio%20Interface%20Mode.png)

Right Justified
This one is only used in like old japanese audio codecs, cause its was easier in the 70s to just have fixed width shift registers, and keep pushing in data untill you got a "stop" clock signal.

![alt text](Right%20Justified%20Audio%20Interface%20Mode.png)

DSP Mode B*

This one is nice because when coding it, not only do we not need to keep track of the state of the initial bit, we can send both streams of bits, ad don't need to worry about the falling edge, just rising. Simpler logic means less can go wrong.

*Mode A is the same, except for a 1 bit offset after the LRC, equivilent to starting on the negedge.

** LRC refers to DACLRCK
![alt text](DSP%20Mode%20B%20Audio%20Interface%20Mode.png)

