# Analog electronics | 0.6.0

Each case has an answer known beforehand.

| Asked for | Case | Expected | Tolerance held |
|---|---|---|---|
| Resistor | 9 V, two resistors | 6.0 V, 3 mA | 0.1 mV, 0.1 uA |
| Capacitor | 1 kohm, 100 uF | 63 % after 0.1 s, 99.3 % after 0.5 s, and back | 0.01 V |
| Inductor | 6 ohm, 0.6 H, 12 V | 1.264 A after 0.1 s, 2 A at rest | 5 mA |
| Swinging circuit | 1 H, 1 mF | through zero after a quarter, -5 V after a half | 0.03 V |
| Half-wave rectifier | 17 V peak | mean 5.09 V | 0.1 V |
| Bridge | 17 V peak | mean 9.52 V, ripple 15.6 V | 0.1 V, 0.3 V |
| Bridge with capacitor | 0.155 A, 4700 uF | ripple below I / (2 f C) | held |
| Regulator | 5 V, 7 to 20 V in, 0.5 A | 5.0 V, 2.05 W lost, sags below, 1 A at most | 0.03 V, 0.05 W |
| Operational amplifier | 1 k and 9 k | ten times | 0.01 V; not above its supply |
| Transformer | 230 to 12 V | two islands, right ratio | 0.1 V |
| Timer chip | 10 k, 47 k, 10 uF | 1.35 Hz | 25 % |
| Two inverters, R and C | 100 k, 1 uF | 7.2 Hz | 25 % |
| Two transistors that switch each other | three sets of values | 7.1 / 9.6 / 7.1 turns | 7 to 10 counted, 8 / 10 / 7 |
| Amplifier in the game | `test_analog_gain` | 4.57 times | 0.4 |
| Converter, 4 bits | thermistor at 0, 27, 60, 100 degrees | sixteenth of the supply by its resistance | exact |

- **Measuring:** the multimeter and the oscilloscope read the solved circuit at the holes where their probes stick. In the survival play the oscilloscope showed 0.40 V going in and 1.74 V coming out of the amplifier.
- **Digital to analog:** an output that pulses, a resistor and a capacitor; the controller example turns a lamp up and down that way. There is no ladder chip.
- The game compares nothing with a professional simulator; none is installed here.

**Defect found by the survival play:** the oscilloscope and the multimeter raised a script error in the moment when they had more channels than readings (D-022). Repaired, and the window check covers it.
