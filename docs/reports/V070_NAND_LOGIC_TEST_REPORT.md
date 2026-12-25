# Logic out of NAND | 0.7.0

Every line names the test that shows it. All tests are scripts; no person has played this version. The figures of the last run of all suites are in `V070_TEST_REPORT.md`.

The claim of this era is that everything digital can be made of one gate, and one gate of a few transistors. The game holds itself to it: a gate of a blueprint is a circuit that is solved, not a table that is looked up.

## The first gate, three ways

| BP-001 NAND | Parts | Tested |
|---|---|---|
| of MOSFETs | 6 | 4 rows, twice with a load on the output, twice without supply, twice with open inputs |
| of transistors | 7 | the same |
| a gate of a chip | 1 | 4 rows, the load, no supply |

Without supply no output gives a signal, whatever the inputs say. An input nobody wired counts as low because of its resistor, and the rules of the desk still call it a fault.

## Everything else out of it

| Function | Ways to make it | Rows, all of them tried |
|---|---|---|
| NOT, BP-002 | from each of the three NANDs, or its own chip | 2 |
| AND, BP-003 | the same, 2 to 6 inputs | 4 to 64 |
| OR, BP-004 | the same, 2 to 6 inputs | 4 to 64 |
| XOR, BP-005 | the same | 4 |
| Half adder, BP-006 | the same | 4 |

Two circuits that do the same are told apart by what they are made of and counted the same by what they do: a player who builds a NAND from an AND and a NOT has proved a NAND (`test_era5_sheets.gd :: test_a_proved_drawing_counts_for_what_it_does`). Two different XORs made of NANDs only, the half adder of `test_era5_rules.gd` and the one of the book, pass the same table.

## What it costs

The same half adder takes 36 parts from MOSFETs, 42 from transistors and 2 chips. That is the reason for chips, and the game shows it as a bill instead of saying it.

Not covered: speed. A gate answers within the step of the solver. How long a signal takes through ten gates is not modelled, see `V070_KNOWN_ISSUES.md`.
