## Low Osc Filter
The main idea is to take a input signal, and multiply it by a oscilator in a range. 

For this project we multiply the tuning word by up to 1 pure tuning whole step, 9/8ths. 

To do this, we need to change our osc from the range of [-2^15,2^15] to [1, 1.125]. We can't actually have decimals, so instead we use the q1_15 format. Normally, this format is used in the range [-.99999, 1.0], but we use the unsigned representation, which goes from 0 to 2. 

The image below is the signed representation, allowing from -1 to 1.

![alt text](img/generation/Q15%20(1.5)%20Format.png)

https://onlinedocs.microchip.com/oxy/GUID-70ACD6B0-A33F-4653-B192-8465EAD1FD98-en-US-11/GUID-B8396BB4-C5C6-4E10-A0DC-C32A4B031857.html / https://en.wikipedia.org/wiki/Q_(number_format) / https://www.ti.com/lit/ug/spru565b/spru565b.pdf pg 133

In music theory a whole step is 9/8ths, which is also a easy number to set as the amplitude for our LFO, because thats just bit shifting by 3. Because sin can be negative we use arithmatic bit shifting (<<<)
