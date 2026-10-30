How do we test?

In the labs we use verilator.
However the labs take a bit of setup, and have their own system.

Siemans makes a tool called Questa Sim, which is similar to verilator.
There is a setup script test.sh, which will take the files found in the folder, simulate them, and open Questa Sim. This should be done on asicfab, and needs to **have thinlinc to see the gui**.

To run this script, open a terminal, cd (change directory) to the simulator git, then run `sh setup.sh` If there is a permissions error, try doing `chmod +x setup.sh` which will make it executable (+x).

It will look something like this. Use the tb_synthesizer file when running tests.

Note the `wave` tab on the bottom middle to the right, along with the tb_synthesizer code tab.

![alt text](img/Questa%20Sim.png)