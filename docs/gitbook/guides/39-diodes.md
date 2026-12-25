# Diodes

Current goes from A to K and not back. The stripe on the housing is K.

| Kind | For |
|---|---|
| Signal diode | small currents, logic, 0.2 A |
| Rectifier diode | alternating into direct current, 1.5 A |
| Power diode | supplies, across the coils of motors and relays, 12 A |
| Zener diode | opens backwards at 3.3 to 12 V and holds them |
| Light-emitting diode | light, at 10 to 20 milliamperes |
| Photodiode | backwards it lets as much through as light falls on it |

**A diode keeps volts for itself**: about 0.65 V, a light-emitting diode about 2 V. Above that its current rises steeply. So a lamp needs a resistor: (9 V - 2 V) / 470 ohm = 15 milliamperes. Without it the diode is dead in a moment.

**Across a coil** put a diode the wrong way round: K to plus. When the coil is switched off, its current goes on through the diode instead of through your transistor.
