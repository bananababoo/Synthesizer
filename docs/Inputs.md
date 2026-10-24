## Inputs
We will use Push Buttons for our inputs.

![Push Buttons](Push%20Buttons.png)

These pins are assigned via Quartus [See How](Q

Using [Just Intonation](https://en.wikipedia.org/wiki/Just_intonation) Tuning, each button will play a correctly tuned note.

We will for now start with our lowest note being the note A, which is 440 Hz

The buttons will make a major 7th chord, because it is a nice chord. 
This chord is created using the rations 8:10:12:15
Meaning if our base frequency $$f=440 \text{ Hz}$$:
- The second note will be the $$f*\frac{10}{8}=550\text{ Hz}$$
- The third note will be $$f*\frac{12}{8}=660\text{ Hz}$$
- The forth note will be $$f*\frac{15}{8}=825\text{ Hz}$$

## Implementable Versions
- V1: The first button when pushed, plays 440 hz

- V2: All 4 buttons uniquely play a note, if multiple buttons are pressed, it chooses the lower frequency

- V3: Allow multiple notes to be played at once.  
This means our accumulator would need to be $$24+log_{2}(\text{\# of concurrently played notes})$$ bits long, in our case 26. This is because when you play multiple notes, you add their amplitudes for any sample. Because the frequencies can combine, we need to store the maximum total, being $$\text{(\# of concurrently played notes)}*2^{24}$$. We can then process this combonation of notes through any type of filters we want, and then scale it down at the end, by bit shifting twice to divide it back into the range the [DAC will accept](System%20Overview.md)* `>> 2`.

*See Audio Codec Chip Component