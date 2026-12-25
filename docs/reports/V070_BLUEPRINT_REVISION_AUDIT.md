# Revisions | 0.7.0

Every line names the test that shows it. All tests are scripts; no person has played this version. The figures of the last run of all suites are in `V070_TEST_REPORT.md`.

The question: a board is made of revision A, the drawing goes on to B, a board is made of B. Do both do what they were made for?

| Step | Result | Shown by |
|---|---|---|
| Revision 1 of a door lock, both keys at once; a board of it | made | `test_era5_custom.gd :: test_old_boards_do_not_change_with_their_drawing` |
| The drawing changed to one key and not both; revision 2, a board of it | made, another item with another name | the same |
| Both in one control rack on the same two keys | each lamp follows its own revision, for all rows | the same |
| The drawing changed again and left as a draft, the world saved and opened | both still work, each names its revision | the same |
| A module inside gets a new revision | what it is in does not change until the player takes it over | `test_modules_in_revisions`, `test_era5_rules.gd :: test_a_module_changed_for_its_newer_revision` |
| Taken over | a revision of its own, a new bill; the board drawn before keeps its parts | the same |
| A hundred revisions, boards of some | the list is kept short; what a board, a drawing or a copy still uses is never thrown away, numbers are never given twice | `test_era5_stress.gd :: test_a_hundred_revisions` |
| A design in use is to be deleted | refused | `test_modules_in_revisions` |

What makes a revision is the circuit: moving and turning parts, or another name, makes none. Another resistor does (`test_the_mark_knows_circuits_not_looks`).

An installed board is never changed by the desk. Who wants the new one in a machine makes it, takes the old one out and puts the new one in. The old one gives its parts back at the electronics workbench.
