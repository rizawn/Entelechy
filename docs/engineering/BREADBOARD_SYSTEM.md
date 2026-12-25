# Breadboards

`scripts/electronics/bread.gd` holds the holes, `el_work.gd` what each move costs.

| Board | Columns | Rails |
|---|---|---|
| Small | 20 | none |
| Breadboard | 40 | two pairs |
| Large | 63 | two pairs |
| Laboratory | 110 | two pairs, cut in the middle for two supplies |

Under the plastic the five holes a to e of a column are one piece of metal, f to j another; a rail runs the whole length. The screws of the housing are holes as well: `+`, `-`, 1 to 12, and at a workbench `~1`, `~2` and `GEN`. A net is what hangs together over metal and wires (`Bread.nets`); it is worked out from the holes each time and never kept.

**Placing.** Parts with two legs reach from any hole to any other within 14 holes. Three legs stand in one row. More than three straddle the gap in the middle. A part or wire goes only where every hole is free. Up to 120 parts and 400 wires.

**Costs.** In survival every part and every wire comes out of the bag and goes back into it when it is taken off, dead ones excepted. Building a whole circuit from the library either has everything or changes nothing. `test_era4_work.gd` counts both sides after each move.

**The drawing** shows the same circuit with symbols. A wire drawn there looks for free holes on the breadboard; if there are none, it says so. Symbols can be moved freely, that changes no connection.

**What is wrong** is worked out from the wiring and from the last run (`ElFaults`): joined plus and minus, a supply at its limit, burnt and overloaded parts with the reason, a diode the wrong way round, legs that lead nowhere, chips without supply, floating inputs, two outputs against each other. At most eight at a time.

**Tasks** try a copy of the board (`ElProof`): known levels go to the signal screws, what comes out decides. Nothing looks at how the circuit is built, except where the task is about the parts themselves (a NOT "from transistors").

**While it runs** a board can be changed. What it remembers stays with the parts that were already there, so a wire more does not empty a counter.
