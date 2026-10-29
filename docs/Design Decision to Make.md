### How many bits of audio? 16, 20, 24, 32?

16 bits should be enough. 16 bits allows for 65,536 possible amplitude levels. With 16 bits, each individual change in amplitude is roughly a 0.0015% change of the full amplitude range (1/65,536).

With an initial square wave, we would only need 2 heights (+- the same value) so 16 works fine. If we were to implement sin waves or triangle waves, 16 should be plenty for adjusting the volume or gradual fading.

We could do 24 bits for even finer steps but I doubt our project would need the extra precision. And besides, our CODEC supports 16 bits as its smallest so it would be a reasonable starting point which could get changed later on.\

### Master Mode or Slave Mode?
- Slave mode (meaning the codec is the slave) because we have the clock onboard already

### Which Audio Interface Mode do we use?  Right justified, Left justified, I2S, DSP mode?

DSP Mode B is the best choice because we don't need to keep track of the state for waiting the 1 bit, and we only use the rising edge of LRC.  If we want stereo and or panning, DSP mode B will be simpler code wise, because we consider the left and right to be one contigous stream of bits (even if the internal representation is 2 seperate channels), and can put it into a single register to shift out.  Left justified can also this stereo, and will potentially easier to debug on a logic analyzer, because the channels are seperated. However, because DSP Mode B is overall simpler to code, meaning there is less room for error, we will use it.

For more info on the available audio interfaces see [here](why/Audio%20Interface%20Mode.md).