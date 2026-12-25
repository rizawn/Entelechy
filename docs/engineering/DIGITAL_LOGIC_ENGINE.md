# Digital logic

`core/src/digital.c` knows four values: low, high, unknown and open (nobody drives the line). Two outputs that drive against each other give unknown and are counted as a conflict.

- Gates: BUF, NOT, AND, OR, NAND, NOR, XOR, XNOR, three-state, selector, set-reset latch, latch, D, JK and T flip-flop, constant 1 and 0.
- A gate answers after its delay, at least one nanosecond. No loop can run without time passing.
- The events of one call are bounded. A ring that swings for ever ends with a report, not with a frozen game.
- 8192 lines, 8192 gates, 32 768 pins, eight inputs for each gate.

## A chip is its gates

A packaged circuit is a text such as `S0=XOR(x0,CI)` in `chips.gd`. That text makes the running chip, the truth table in the handbook and the drawing of the inside. No chip has a rule of its own: a counter counts because its flip-flops do. `test_era4_logic.gd` compares each chip with arithmetic written a second time by other means, over all inputs where that is possible.

## On a board

- A chip reads real volts at its pins, as a share of its own supply. Below 3 V it does nothing, above 18 V it burns.
- An input below 30 % of the supply is low, above 70 % high, between them it is neither; a Schmitt input changes at two thirds and one third.
- An output drives through a resistance from the supply of the chip, so it sags when it is loaded and heats up when it is held against its will.
- A loose input is neither high nor low, and the bench says so.
- A chip takes current at rest and at every change. Large ones are hungry.

## A chip of one's own

A breadboard of logic chips, fed from + and -, becomes a chip with the button "Make a chip of it": the signal screws in use become its pins, up to 18, and up to 64 gates go inside. What nobody can reach from an output is left out. A packaging press makes it from mounted logic dies. Analog parts cannot go into a chip.
