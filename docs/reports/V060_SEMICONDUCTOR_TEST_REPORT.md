# Semiconductors | 0.6.0

Model: exponential diode, bipolar transistor with fixed gain, field-effect transistor with threshold and gate charge, solved with Newton steps. Temperature of a component changes what it stands, not its curve.

| Asked for | Test | Result |
|---|---|---|
| Forward | `test_analog`: 5 V over 1 kohm and a silicon diode | 0.5741 V, as the formula gives; tolerance 0.5 mV |
| Reverse | the same turned round | below 10 nA |
| Losses | the same | above 2 mW, never lossless |
| Zener | 5.1 V behind 220 ohm, 9 to 15 V supplied | holds within 0.1 V |
| Straight across a supply | diode on 5 V | 100 to 1000 A by its own resistance, no overflow; in the game the part burns |
| Photodiode | in light, over 1 kohm | current the other way, 0.1 V |
| Transistor as a switch | 5 V, 50 ohm load | 96 mA, 0.02 to 0.25 V left over it, and none without base current |
| Transistor as an amplifier | common emitter, 100 ohm in the emitter | gain -9.3 as reckoned |
| Current gain | base through 1 Mohm | 100 |
| PNP and P-channel on the upper side | | 4.9 V and 12 V arrive |
| Field-effect transistor | 12 V, 1 A | 25 milliohm, no current into the gate; a gate that is let go keeps its charge |
| Stability | 300 random circuits of all parts | no step without an answer, currents add up at every node, no energy from nowhere |
| Ratings | `test_every_example_fits_and_is_clean`, `test_what_is_wrong_is_said` | a light-emitting diode without resistor burns out, and the bench says so |
| Wrong connections | the same | turned diode, turned capacitor, turned chip, loose input, missing supply: each has its own sentence |
| Save and load | `test_adding_a_wire_keeps_what_runs`, `test_electronics_survive_a_save` | states of chips, charge and heat come back |

**In survival play:** quartz sand washed and ground, melted (furnace up to 6669 W), a crystal pulled, 8 wafers sawn, polished, treated and cut: 8 diodes, 8 transistors and dies left over. 20 of 20 checks of phase 1.

**Safe by design:** the recipes speak of quartz, silicon, dopant and process gas canisters without real substances, amounts or temperatures one could follow.

**Limits:** no noise, no junction capacitance, no change of the curve with temperature, no breakdown of a transistor before it burns.
