# The library of drawings | 0.7.0

Every line names the test that shows it. All tests are scripts; no person has played this version. The figures of the last run of all suites are in `V070_TEST_REPORT.md`.

| Asked for | What was done | Shown by |
|---|---|---|
| Create | an empty drawing, one from a text, one from a table of the logic page | `desk_check.gd :: draw.*, logic.*` |
| Edit | parts, lines, screws, settings, undo and redo; 2000 random changes taken back to the same circuit | `desk_check.gd`, `test_era5_stress.gd :: test_two_thousand_changes_of_a_drawing` |
| Rename | a name changes no circuit and no revision | `test_era5_rules.gd :: test_a_new_name_and_a_double` |
| Duplicate | the second one is on its own | the same |
| Save a draft | a wrong drawing is kept as it is and stays a draft | `test_era5_sheets.gd :: test_a_draft_may_be_wrong_a_revision_not` |
| Verify | rules first, then every test of the player; the first row that is wrong is named | the same, `test_rules_name_what_is_wrong` |
| Create a revision | only of a drawing that passes; the same circuit twice is one revision | the same |
| Reference and nest modules | an adder of two half adders, a voter twice inside of a third drawing | `test_modules_in_revisions`, `test_era5_custom.gd` |
| Missing dependency | a file without its module is refused; a world without a design keeps the board and says so | `test_era5_rules.gd :: test_a_file_without_its_module`, `test_era5_custom.gd :: test_a_board_whose_design_is_gone` |
| Import and export | a file brings what it needs, as drafts, without any part | `test_era5_sheets.gd :: test_saves_and_files` |
| Save and load | 200 designs in one world, the most a library holds | `test_era5_stress.gd :: test_a_full_library` |

## Found by this audit

**A file with a module missing took another one.** A file that named design 1 without bringing it was accepted, and in a library with a design 1 of its own the drawing would have used that one. Now the file is refused. It was found while this table was written, by the test written for its row, and never was in a release.

## What a file can do

It is read as data: kinds, numbers and names from fixed lists, at most 2 MB, at most as many designs as the library has room for. Nothing in it is run. A program for a processor can be in it as text; it runs when the player burns it into a chip and builds the machine around it.

## Modules on the bill

A module is not a thing one can own: it is a way of drawing. Two half adders of 2 resistors each are 4 resistors on the bill, and gates of both share chips (`test_modules_in_revisions`, `test_a_module_changed_for_its_newer_revision`). A drawing that contains itself is refused, also around several corners. For the thirty blueprints the bill of the machine is compared with the parts on the board, one by one, in `test_era5_book.gd`.
