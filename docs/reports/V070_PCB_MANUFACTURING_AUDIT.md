# Making boards by the order | 0.7.0

Every line names the test that shows it. All tests are scripts; no person has played this version. The figures of the last run of all suites are in `V070_TEST_REPORT.md`.

| Asked for | Result | Shown by |
|---|---|---|
| A good design | all thirty made with exactly the parts of their bill, nothing over, nothing missing | `test_era5_book.gd` |
| A bad design | cannot be released, so there is no recipe and no order for it | `test_a_draft_may_be_wrong_a_revision_not`, `Designs.release` |
| Too little material | one part short and the machine waits; it says which | `test_era5_book.gd`, `test_era5_rules.gd :: test_an_assembler_without_current_part_or_room` |
| No current | nothing is made, nothing is used up; with current it goes on | the same |
| Missing component | the machine waits with everything else inside | the same |
| Queue | one order at work, eight waiting | `test_era5_world.gd :: test_orders_make_boards_and_give_back_what_is_over` |
| Several boards | orders of up to 200; three made and no fourth | the same |
| Calling off | what lay ready comes out again | the same, `test_era5_stress.gd :: test_orders_by_the_dozen` |
| No room for the result | it stops, uses nothing up and goes on when it is emptied | `test_an_assembler_without_current_part_or_room` |
| Save in the middle | the running order and the waiting ones are back | `test_orders_make_boards_and_give_back_what_is_over` |
| A design that is gone | makes nothing and says so; nothing in the machine is lost | `test_era5_custom.gd :: test_a_board_whose_design_is_gone` |

Twelve assemblers were given, denied and called off orders 400 times at random, with a save in between: all that went in was there afterwards, as itself or in a board.

## By hand, by six machines or by one

A board can be made by hand with an iron, by the six machines of Era IV in a row, or by the industrial electronics assembler alone. All three take the same parts. Printing, drilling, coating, placing, soldering and testing are one step in the last one: they were put together on purpose (see `docs/engineering/PCB_MANUFACTURING_SYSTEM.md`).
