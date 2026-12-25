# From a drawing to copper | 0.7.0

Every line names the test that shows it. All tests are scripts; no person has played this version. The figures of the last run of all suites are in `V070_TEST_REPORT.md`.

| Asked for | Result | Shown by |
|---|---|---|
| Conversion of a drawing | modules opened, gates shared out to chips, one line for each net | `test_era5_book.gd`, all thirty |
| Placing and turning | a part turned by half a turn makes its copper wrong; laid again it is right | `test_era5_rules.gd :: test_parts_turned_and_copper_on_two_sides` |
| Footprints | two parts on one place, over the edge, not on the board | the same, `test_era4_logic.gd :: test_boards_of_ones_own` |
| Routing | by itself for all thirty; mends a track that was taken out | `test_era5_book.gd`, `test_boards_of_ones_own` |
| Crossing tracks | a fault on the same side, none on the other side | `test_parts_turned_and_copper_on_two_sides` |
| A line not joined | named | the same |
| A wrong connection | named: which two lines copper joins that the circuit keeps apart | `test_boards_of_ones_own` |
| Copper on two sides | boards with two layers; the place where a track changes sides joins both | `test_parts_turned_and_copper_on_two_sides` |
| Size | seven sizes, five materials with a limit each; other sizes are refused | the same, `Pcb.check` |
| Same circuit | the nets of the copper are compared with the nets of the drawing | `test_era5_book.gd`, `SheetDesigns.compare_board` |
| Tests on the copper | every test of the drawing again, now with the nodes of the copper | the same |

The last two do not trust the list of nets a board carries. They follow the copper from pad to pad and solve the circuit that comes out. `test_era5_sheets.gd :: test_a_board_keeps_its_revision` moves one end of a line to another pad and is told so.

## Limits

Tracks run in straight steps of a grid. All have one width, so what a track can carry is not asked. Two layers are the most. Heat is reckoned for each part from its own power and the kind of board, not from its neighbours.
