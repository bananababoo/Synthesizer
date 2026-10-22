Why does the audio clock need to be at 12.288 MHz?

Audio is a wave, but its really hard to do processing on a wave due to the fact that most of logic is built on on and off switches, which are very unwave like

Due to this, instead of generating a wave, we send the height of the wave alot of times per second, and then use a DAC (Digital to Analog Convertor) to interpolate through that and create the wave. 

Cool Math Fact!!! If you have x sample points, there is 1 unique solution of a combonation of waves under frequency x/2, which perfectly map to those sampled points. If you want to find that, you can take the forier transform of the sample points.

The human range of hearing is about 20kHz, however to give some room, cause its hard to filter at exactly 20kHz, the standard max audio frequency is about 24kHz. This is also nice cause it divides evenly in audio samples per frame for 30fps video, and for 25fps video which europeans for some reason thought was a good idea, but it never caught on.

To perfectly recreate the 24kHz smooth wave, due to the Nyquist-Shannon Sampling Theorem (the cool math fact mentioned earlier), we need to sample at a rate of 48kHz. 

Back in the 80s and 90s, ppl who invented audio equipment realised that they need quite a bit of cycles per audio frame to get rid of noise, and do all the fancy math that a DAC does, so they ended up saying hey everyone lets use 256 clock cycles per noise.

From that you end up needing **48kHz * 256 clock cycles per second = 12.288 MHz**, the clock cycle we need to input into the device!!

Tables below or [page 38-42](https://cdn.sparkfun.com/datasheets/Dev/Arduino/Shields/WolfsonWM8731.pdf) confirm this. We only are using the DAC, and want 48kHz, so we don't need to touch the BOSR, and SR0-3 pins

![alt text](image.png)
![alt text](Audio%20Codec%20Sampling%20Rate.png)