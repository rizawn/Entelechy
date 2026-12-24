# First regulated power supply

Out of 12 V alternating at the screws ~1 and ~2 you make 9 V that stand still.

1. Four rectifier diodes: from ~1 to a line P, from ~2 to P, from minus to ~1, from minus to ~2. K always points to P.
2. Reservoir capacitor from P to minus, + at P.
3. Voltage regulator, set to 9 V: IN at P, GND at minus, OUT at screw 1.
4. A load: 1 kilohm from screw 1 to minus.
5. Clip probe 1 to P and probe 2 to screw 1 and look at the oscilloscope. P goes up and down a little, screw 1 does not.
6. "Try it" with "Steady direct current".

Take the capacitor out and look again. This is why it is there.
