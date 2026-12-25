# Embedded systems

**Status: available**, from stage 35.

A **microcontroller** is a whole E8 in one housing with pins. Three controllers have one built in:

| Controller | Sensors | Contacts | Comes with |
|---|---|---|---|
| Sensor controller | posts 1 to 4 | none | tells its readings |
| Pump controller | posts 1, 2 | K1 | keeps a tank between 25 and 90 % |
| Industrial controller | posts 1 to 4 | K1 to K4 | four limits |

**Wire one**

1. 24 V from a control transformer to L and N.
2. Sensor cable from the sensor to + , - and a signal post.
3. Lead the line of the machine through K1 and K1'.

**A sensor** gives 1 V at nothing and 9 V at the end of its scale, 0 V when it is dead or its cable cut. A program reads 26 for empty and 230 for full. Everything below 13 means: do not trust it.

**Its contact carries 10 A.** For more let it work a contactor. For a speed instead of on and off lead post 7 to S of a **motor drive**.

**Pins:** OUT 1 says which are outputs, OUT 0 sets them, IN 2 to IN 5 measure, OUT 6 gives pulses. Interrupts go to address 004.
