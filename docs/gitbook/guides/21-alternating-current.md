# Alternating current engineering

**Status: available**, from stage 23.

An alternator turns its current round many times a second. That number is the **frequency** in hertz. The alternators here have so many poles that their rated speed makes 50 Hz:

| Alternator | Volts | Watts | 50 Hz at |
|---|---|---|---|
| Single-phase | 230 on two wires | 1500 | 150 rpm |
| Three-phase | 400 between any two of three wires | 5000 | 150 rpm |
| Turbo | 400 on three wires | 12 000 | 300 rpm |

The frequency follows the shaft: half the speed is 25 Hz, and motors on the line turn half as fast. A governor on the engine keeps it steady.

**Volts shown are RMS.** That is the steady voltage that would heat a lamp just as much. The peaks are 1.41 times higher.

**Power factor.** A motor needs current to magnetise itself. That current flows back and forth and does no work, but it still warms the cable. The power factor is the share that works. An idle induction motor stands near 0.02 to 0.1; under load it came to 0.77 in our tests. A capacitor bank beside the motor supplies the magnetising current, so the line does not carry it.

**Two alternators on one line** have to be in step. The second joins only while its frequency is within 2.2 Hz of the first. Otherwise it says why it stays out. On one shaft they are always in step, and they share the load: two equal ones gave 780 W each.

**Three phases.** Lamps and small motors go between two of the three wires, big motors on all three. With one wire missing a three-phase motor says PHASE MISSING and does not start. Spread lamps over the three pairs.
