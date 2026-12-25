# Troubleshooting circuits and controls

**Status: available**, from stage 37.

**At the desk**

| Says | Means |
|---|---|
| ? at an output | neither under 3.3 V nor over 6.7 V: two outputs work against each other, or an input hangs open |
| z | nothing drives it |
| "breaks a rule" | click the line: it shows the part |
| "It cannot be closed" | a test fails, or there is none |
| A test fails only on the copper | a track is missing or joins too much; look at Rules |

**In the works**

| It does nothing | Look at |
|---|---|
| Housing dark | 12 to 60 V at L and N? Is the knife switch closed? |
| An input reads nothing | is the minus of the device joined to the minus of the housing? |
| Contact closes, machine stands | the line has to go through K1 and K1'; is the breaker on? |
| "ENABLE is low" at an interface | it is automatic and nobody releases it: press the key, or set it to "By hand" |
| Counter counts too much | its CLOCK gets more than one edge: lead it through an input conditioner, [BP-016](../blueprints/core/bp-016-input-conditioner.md) |
| Pump goes on and off | both limits too close together |
| It forgot | latches, registers and counters forget without current. That is so |

**A part burnt.** The device page of the housing offers "New parts for the burnt ones" and takes them out of your bag. First find out why: a coil without a diode, a transistor without a resistor, a lamp straight on 10 V.

**Look inside a running board:** `E` at the housing shows the voltage at every screw.
