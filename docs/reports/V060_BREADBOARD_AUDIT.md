# Breadboard | 0.6.0

| Asked for | Test | Result |
|---|---|---|
| Inner connections: rows of five, two rails | `Bread.nets` in `test_every_example_fits_and_is_clean` | 26 circuits laid out, every one joins what its drawing joins |
| Placing | `test_every_part_is_paid_and_comes_back` | one leg a hole; a refused part costs nothing |
| Wires | the same | a wire between points that are joined already is refused, none is wasted |
| Taking off | the same | part, wire and board come back; the bag holds exactly what it held |
| Wrong holes | `test_a_file_cannot_smuggle_electronics` | parts outside of the board or in used holes are dropped when a file is read |
| A whole circuit from the library | `test_a_circuit_is_built_from_the_bag_or_not_at_all` | all or nothing |
| Measuring | `test_the_bench_feeds_only_what_it_has_instruments_for` | without a supply on the bench there is no current |
| Save and load | `test_electronics_survive_a_save` | board, parts, wires, chips' memory |
| In a housing | `test_a_breadboard_works_in_a_housing_and_reaches_its_posts` | volts and amperes at its screws are those of the board, within 0.05 V and 0.2 mA |
| Several at once | `test_era4_lab`, benchmark | 100 boards; those far away work in turns |
| Finding a fault | survival phase 2 | a diode put in the wrong way round was named by the bench, turned, and the bench found nothing more |

In a window 47 of 47 steps of `lab_check.gd` were done with the mouse and the keys: parts dragged and turned, wires pulled, values typed, instruments clicked.

**Limits:** the bench has no undo in this version. Parts have two values of heat, whole and burnt; there is no slow ageing.
