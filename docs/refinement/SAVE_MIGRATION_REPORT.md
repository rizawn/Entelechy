# Saves

The format is 9. It adds what is left in each layer of an ore field, changed ground by machines, the place of an axis under a name of its own, the rules of custom and challenge worlds. Files of format 1 to 8 are converted when they are opened; before such a file is written over, the original is copied to `<name>.v<number>-original`.

Command: `tests/migration_check.gd -- <folder>`. Every file is a copy. PASS means: it opens; as many machines and pieces in the bag as the file says; saved in the new format and opened again it is the same, to the piece; the old file has not changed.

| World | Format | Machines | Building parts | Pieces in machines and stores | Result |
|---|---|---|---|---|---|
| 0.4.0, every machine of its time | 5 | 201 | 3723 | 2287 | PASS |
| 0.5.0, every machine of its time | 6 | 310 | 2573 | 3127 | PASS |
| 0.6.0, every machine of its time | 7 | 365 | 2932 | 4117 | PASS |
| 0.6.0, the laboratory | 6 | 73 | 1595 | 1168 | PASS |
| 0.7.0, survival world played by script to the end of Era IV | 7 | 369 | 190 | 9633 | PASS |
| 0.7.5, end of Era V | 8 | 491 | 203 | 10179 | PASS |
| 1.0.0, Genesis campus BP-250, written by the sources of 1.0.0 | 8 | 327 | 279 | 419 | PASS |

| Other questions | Evidence | Result |
|---|---|---|
| Damaged, cut off, foreign and hostile files | `test_save.gd`, 17 tests: refused with a reason, the backup is offered, nothing is written over | PASS |
| A save that fails leaves the old one | `test_a_failed_save_never_destroys_the_old_one` | PASS |
| An older world keeps its deposits and gets no field where it has been | `test_an_older_world_keeps_its_patches` | PASS |
| An axis or an indexing table stays where it stands (R-12) | `test_an_axis_stays_where_it_stands` | PASS |
| Every machine there is, with its content, in one world | `test_every_machine_is_placed_saved_and_taken_away_1` to `_5`, `test_every_item_is_kept_by_a_save` | PASS |

**Cannot be mended:** a world saved by 1.0.0 in which an axis or an indexing table has moved. The column it stood in was written over in the file itself. Take it up and put it down again.

1.0.0 cannot open a world that 1.0.1 has saved. It says so and leaves the file alone.

NOT TESTED: the Founder's own worlds. They are on the main PC and were not touched. Copy the folder before the first start.
