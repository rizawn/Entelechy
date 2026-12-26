# The 250 official blueprints under 1.0.1

Scripted. Revision `f22c4ad` for everything, `a5c8325` for what was changed after it (BP-096, 098, 099, 100, 104, 108, 221, 236, 241, 244, 245).

| Part | What it is | How it was tried | Command | Expected | Found | Result |
|---|---|---|---|---|---|---|
| BP-001 to BP-070 | circuits | every one with every setting it offers, laid as a board of real parts, all its tests | `sheet_test.gd -- all` | all good | 4514 passed, 0 failed | PASS |
| BP-071 to BP-210 | programs for controllers, robots, axes, stores, vehicles, machine tools | on the bench of their machine, with the smallest and the largest of every setting | `plan_test.gd -- all sweep` | all good | first run: 4 of 445 combinations failed, all four in works, see below; all of them good now | PASS |
| BP-211 to BP-250 | whole works | built with real machines in a world of their own, with real fuel, water and goods, all their tests, among them loss of current and saving | `site_all.gd -- BP-...` and the sweep above | all good | first run: BP-241 failed; all 40 good now, 111 tests | PASS |

## What the run found

| Blueprint | Seen | Cause | What was done |
|---|---|---|---|
| BP-241, and by it BP-096, 098, 099, 100, 104, 108 | after a loss of current the arm stood still with a piece in its hand | a real fault of the programs since 0.8.0 | R-19 in the [ledger](DEFECT_LEDGER.md): repaired in the programs |
| BP-221 with a store of 10 or 600, BP-236 with the lower mark at 70, BP-244 with a wait of 10 s, BP-245 with a highest wish of 500 | a test failed | the test asked for a fixed time or wish that does not fit the setting; the same in 1.0.0 | the tests follow the setting, what they expect of the works is the same |

The report of 1.0.0 said that every plan holds at both ends of its settings. For these four works that was not so: their tests failed there as well.

## Drills, belts and stores of 1.0.1 in older blueprints

- The drills of 1.0.0 keep their names and their place. A works that uses one gets the new rate; none had to be changed for it.
- Belts carry what they say now. No works relied on them being slower.
- Copies that a player made of an official program stay as they are. The page of the program compares them with the book.

## Built in a survival world

Built from goods that were gathered, made and paid for, and used there:

- the boards of Era IV and V that `era4_check`, `era5_check` and `era5_control` order: drawn or copied, etched, assembled, tested and built in (see the table there)
- BP-250 as a whole was only raised in a creative world and on the bench
- the 40 works BP-211 to BP-250 were not raised from gathered goods: NOT TESTED

## A player's own designs

| | Where | Result |
|---|---|---|
| A circuit out of NAND, tested, made into a board, etched, assembled and put to work | `era4_check.gd`, `era4_control.gd` | PASS under 0.7.0; under 1.0.1 PASS |
| A robot program out of the template "Right to front", changed by the player: two to the left, one to the right | `era6_check.gd`, chapter 5; numbers of all six chapters | PASS, 72 checks, 700 hits by hand, 20221 s of machine time |
| A line of the player's own with the new drill, belts, two furnaces, sorting and crates | `factory_check.gd`, chapters 1 and 2 | PASS |
| A floor on levelled ground, poured by machine | `factory_check.gd`, chapter 3 | PASS |
