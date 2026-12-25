# The circuit core

`core/include/genesis/circuit.h`, `core/src/circuit.c`. C17, no allocation, no I/O.

Every two-terminal part is one branch: a source `e` behind an impedance `r + jx`.

| Part | Branch |
|---|---|
| lamp, resistor, cable core, closed contact | `e = 0`, `x = 0` |
| open contact | both ends on one node |
| choke | `x = 2πf L` |
| capacitor | `x = -1 / (2πf C)`; for direct current 10⁸ ohm |
| generator, battery, motor | `e` not 0 |

**Method.** Nodal analysis with complex numbers; direct current is the case without imaginary parts. One node of each island is at 0 V. Sparse elimination in order of least degree. A transformer couples two islands by its ratio and has its winding impedance on the second side.

**Limits of a source.** Each source may give at most so many amperes and take in at most so many. The solver holds sources at their limit and solves again until nothing changes. If that does not come to rest it says so (`CIRC_UNSETTLED`) and the last answer is used.

**Energy.** By Tellegen's theorem the watts of all sources equal the watts of all resistances. The native tests check that on random networks.

**What it is not.** Steady state only: no switching transients, no harmonics, no saturation, no line reflection. Alternating values are RMS at one frequency for each network. It is a model for a game and has not been compared with a professional simulator.
