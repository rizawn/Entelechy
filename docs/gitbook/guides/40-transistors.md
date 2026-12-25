# Transistors

A transistor is a valve for current.

| Kind | Opens with | Needs |
|---|---|---|
| NPN | 0.7 V at B against E | a current into B: a two-hundredth of what flows from C to E, a power transistor a fiftieth |
| PNP | B 0.7 V below E | a current out of B |
| N-channel MOSFET | 1.8 V or more at G against S | volts only |
| P-channel MOSFET | G 1.8 V or more below S | volts only |

**As a switch**, give it plenty: a base resistor that lets through a twentieth of the load. Fully open it keeps about 0.1 V and stays cool. Half open it carries volts and amperes at once and gets hot.

**As an amplifier**, hold it half open with a divider at the base and a resistor at the emitter. The gain is collector resistor over emitter resistor.

**MOSFET** gates take no current at rest. One N- and one P-channel make a NOT that takes nothing while it does not change. A gate that hangs loose is neither open nor shut.
