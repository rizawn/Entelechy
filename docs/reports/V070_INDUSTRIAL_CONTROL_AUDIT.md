# Boards at the machines | 0.7.0

Every line names the test that shows it. All tests are scripts; no person has played this version. The figures of the last run of all suites are in `V070_TEST_REPORT.md`.

A lamp that goes on proves nothing. In each line below a machine of the world did something else because a board told it to.

| Blueprint | What had to happen in the world | Test |
|---|---|---|
| BP-020 Relay driver | a relay contact of the housing closes | `test_era5_custom.gd :: test_modules_of_ones_own_on_one_board` |
| BP-021 Direction control | a motor turns forward, stops, waits, turns back; never both at once | `test_era5_control.gd :: test_a_board_turns_a_motor_both_ways` |
| BP-022 Pulse width motor control | the speed of a motor drive follows the level of a tank | `test_a_level_sets_the_speed_of_a_motor` |
| BP-023 Protection monitor | a machine that draws too much is stopped and stays so until RESET | `test_a_board_stops_a_machine_that_draws_too_much` |
| BP-024 Water level control | a pump fills between two marks, stops on STOP, on a broken sensor, on lost current | `test_era5_water.gd`, `test_era5_world.gd` |
| BP-025 Reservoir transfer | water moves over, not out of an empty tank nor into a full one | `test_a_board_moves_water_between_two_tanks` |
| BP-026 Boiler supervisor | a pump feeds it to its mark, an arm brings coal while pressure is low; too hot, there is no more coal until a hand switches ENABLE off and on | `test_a_board_looks_after_a_boiler` |
| BP-027 Cooling control | pump and fan run while a crystal grower is hot, the fan rests first; without coolant the pump stands and a lamp is lit | `test_a_board_cools_what_gets_warm` |
| BP-028 Jam detector | a jam is found, the belt held, a lamp lit, RESET frees it | `test_a_board_finds_a_jam` |
| BP-029 Sorter control | three kinds of goods go three ways | `test_a_board_sorts_by_kind` |
| BP-030 Batch control | an assembler makes its number and is then held with material beside it | `test_a_board_ends_a_batch` |

## The devices

| Device | Does | Test |
|---|---|---|
| Machine interface | holds a machine, lets it go, tells RUN, FAULT, INPUT, SPACE, DONE; its key can go round the board by hand | `test_an_interface_holds_and_frees_a_machine` |
| Item reader, route gate | read a piece, hold it, send it on | `test_a_reader_and_a_gate_sort_pieces` |
| Control rack | four boards on shared lines | `test_boards_in_a_rack_share_their_lines` |
| Operator panel, signal tower, terminal, bus cable | keys, lamps, horn, lines brought together | in all of the above |

An interface can hold a machine and nothing more: it sets one mark that the machine asks for before it works. It gives no current, no water, no material and no room, so ENABLE high starts nothing that could not run without a board.

## Not modelled

A relay driver switches at once. Contacts do not weld and coils do not kick back into the power network. The delay from one housing to the next is one or two steps of a tenth of a second.
