# Every item | 0.6.0

Summary of `docs/qa/ITEM_FUNCTIONAL_AUDIT.csv`, which `tests/audit_report.gd` writes from the last run of all suites. One line per id is in `docs/qa/FULL_ITEM_FUNCTIONAL_AUDIT.md`.

**768 of 768 ids pass every test that applies to them.** That is a statement about tests. In the survival play fewer were used, see below.

Boards and chips a player draws are not counted: they are made of these ids and exist only in their world. The practice board, which every world has, is tested in `tests/test_era4_together.gd` and not counted either.

| Era | Ids | Passed |
|---|---|---|
| I | 108 | 108 |
| 1.5 | 92 | 92 |
| II | 208 | 208 |
| III | 168 | 168 |
| IV | 192 | 192 |

| Test | Passed | Does not apply |
|---|---|---|
| Can be got | 768 | 0 |
| Recipe | 759 | 9, found in nature |
| Placed | 336 | 432 |
| Clicked | 348 | 420 |
| Works | 768 | 0 |
| Works with others | 768 | 0 |
| Saved and loaded | 768 | 0 |
| Regression | 768 | 0 |

Recipes: 1013 of 1013 passed (`docs/qa/RECIPE_VALIDATION_REPORT.md`).

Before this last run 24 ids of Era IV had no proof that they work together with others: six sensors, four instruments, thirteen components and the largest breadboard. `tests/test_era4_together.gd` was written for them: each sensor at a machine that is switched on, with the controller that reads it, each component in a circuit that needs it. All passed; none of them needed a change to the game.

## Era IV in the survival play

A script built it with materials it had gathered itself. No person has. It did not use everything:

| Kind | Used in the play | Only in tests |
|---|---|---|
| Machines and devices, 38 | 29 | 9 |
| Materials, goods, tools, components, chips and breadboards, 154 | 120 | 34 |

"Used" means that the counters of the last world show it as made, placed, cast or at work.

**Only in tests, can be placed:** industrial controller, motor drive, and the sensors for light, speed, position, proximity, current, voltage and flow. In the play the pump was run by a level sensor and a motor controller.

**Only in tests, others:**

- Tools: desoldering pump, logic probe, frequency counter, logic analyzer, component tester. Laboratory breadboard, ferrite core.
- Components: variable resistor, photoresistor, photodiode, signal inductor, power inductor, board transformer, Zener diode, PNP transistor, N-channel and P-channel MOSFET, power MOSFET, pulse button, signal relay, two-figure display, character display, four-way driver, motor bridge.
- Chips: inverter, NAND, NOR, XNOR, selector, latch, D flip-flop, JK flip-flop, clock distributor, digital-to-analog converter.

"Only in tests" means that the piece was given to a test, connected, run, saved and loaded there. It says nothing about how it feels to earn and use it in a world.

## How to read the evidence column

The table keeps the first six proofs of an id, and the survival play is added last. An id with many tests can therefore have been used in the play without the table saying so. The figures above come from the counters of the last world itself.
