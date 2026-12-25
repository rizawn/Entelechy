# Water | 0.7.0

Every line names the test that shows it. All tests are scripts; no person has played this version. The figures of the last run of all suites are in `V070_TEST_REPORT.md`.

The water tests of all earlier versions run unchanged in this one. New is water under the hand of a board:

| Asked for | Result | Shown by |
|---|---|---|
| Electronic level sensing | the voltage at the board follows the level, at 5, 50 and 98 parts of a hundred | `test_era5_world.gd :: test_a_board_without_a_program_keeps_a_tank_full` |
| Filling a tank | on below the lower mark, off above the upper one, no chatter between them | the same |
| From one tank to another | not out of an empty one, not into a full one | `test_era5_control.gd :: test_a_board_moves_water_between_two_tanks` |
| Boiler | feed by level | `test_a_board_looks_after_a_boiler` |
| Cooling | flow by temperature | `test_a_board_cools_what_gets_warm` |
| Sensor cut off | FAULT is lit and the pump let go at any level; no broken sensor reads as an empty or a full tank | `test_era5_water.gd :: test_a_sensor_without_a_cable_is_no_reading` |
| Board without current, taken out | the contact opens, the pump runs out and stands | `test_without_current_or_board_the_pump_stands` |
| Pump without current | nothing is pumped; the board goes on asking, because it cannot know | the same |
| Closed valve, empty source, full tank, missing pipe | nothing arrives, nothing runs over, nothing is lost | `test_a_flow_that_is_stopped` |
| Saved and opened | with the board and the tank in the middle of filling | `test_era5_book.gd`, `test_save.gd` |

For the closed valve, the empty source, the full tank and the missing pipe the litres in tanks, pump and valve were added up before and after and are the same. The current of the pump is checked at the end of each of these tests: every joule made is used, stored or written down as lost (`_balanced`).
