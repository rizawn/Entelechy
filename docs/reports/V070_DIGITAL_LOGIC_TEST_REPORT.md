# Digital circuits | 0.7.0

Every line names the test that shows it. All tests are scripts; no person has played this version. The figures of the last run of all suites are in `V070_TEST_REPORT.md`.

## Tables

| Blueprint | Tried | Rows |
|---|---|---|
| BP-007 Adder, 1 to 8 bits | every sum up to 4 bits as far as 256 rows, a fixed choice of 256 above that | 8 to 256 |
| BP-008 Comparator, 1 to 8 bits | every pair up to 4 bits, a fixed choice above | 4 to 256 |
| BP-009 Selector, 1 to 8 channels | the same | 8 to 256 |
| BP-010 Decoder, 2 to 4 | every row, with and without ENABLE | 8 |

`tests/sheet_test.gd -- all` goes through every blueprint with every value of every setting. The raw lines are in `data/v070_blueprints.txt`.

## What remembers

| Asked for | Shown by |
|---|---|
| Latches | BP-011: set, reset, hold, both at once in either of its two ways; `test_era4_circuits.gd :: test_what_remembers` |
| Flip-flops | BP-012: takes the input at the edge and at no other time |
| Registers | BP-013, 1 to 8 bits: takes over, holds, clears |
| Counters | BP-014, 1 to 8 bits: counts, stops, clears, goes round; a counter in a control in `test_era5_custom.gd :: test_modules_of_ones_own_on_one_board` |
| Clock dividers | BP-015: 2, 4, 8 and so on to 256 |
| Reset | in the tests of each, and a reset at switching on in BP-030 |
| Loss of power | `test_era5_stress.gd :: test_the_light_goes_out_forty_times`; each memory of gates forgets, as it has to, and starts from rest |
| State in a save | `test_era5_book.gd` for each of the thirty; `test_era4_circuits.gd` for running circuits |
| Invalid inputs | set and reset together, a voltage between low and high, an open input: rules of the desk and the tests of BP-011 to BP-015 |

A clock is an edge, so a contact that chatters would count twice. BP-016 makes one edge of it; its test feeds it such a contact. The keys of the operator panel do not chatter.

## One found and mended

A latch that was switched on with both inputs low swung for ever and held up the game. Since D-028 it comes to rest on one side. The test for it is in 0.6.0 and in this version.
