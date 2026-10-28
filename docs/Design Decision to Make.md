How many bits of audio? 16, 20, 24, 32?

16 bits should be enough. 16 bits allows for 65,536 possible amplitude levels. With 16 bits, each individual change in amplitude is roughly a 0.0015% change of the full amplitude range (1/65,536).

With an initial square wave, we would only need 2 heights (+- the same value) so 16 works fine. If we were to implement sin waves or triangle waves, 16 should be plenty for adjusting the volume or gradual fading.

We could do 24 bits for even finer steps but I doubt our project would need the extra precision. And besides, our CODEC supports 16 bits as its smallest so it would be a reasonable starting point which could get changed later on.