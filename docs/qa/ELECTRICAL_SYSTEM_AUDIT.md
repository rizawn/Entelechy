# Current

Since 0.5.0 everything with a wire runs on one solver in the native core. The suites are `test_era3_dc`, `_ac`, `_control`, `_use`, `_works` and the native program `test_circuit` (512 699 checks).

| Question | Evidence | Result |
|---|---|---|
| Ohm, series, parallel, open circuit, short circuit | `test_ohm_series_and_parallel_on_a_board`, `test_an_open_circuit_carries_nothing_and_a_short_opens_the_fuse` | PASS |
| Watts in equal watts out, in every one of these tests | the balance check at the end of each | PASS |
| Too much load lowers the voltage, it never makes current | survival play phase 1: 2273 W asked for, 1089 W there, 92 V | PASS |
| No machine feeds itself, over any chain of motor and generator | `test_no_machine_feeds_itself`, `test_a_motor_cannot_feed_its_own_dynamo` | PASS |
| Direct and alternating current do not mix, nor different voltages | `test_currents_do_not_mix` | PASS |
| A second alternator joins only in step | `test_a_second_alternator_joins_only_in_step` | PASS |
| One phase missing stops a three-phase motor | `test_three_phases_drive_and_one_missing_stops_it` | PASS |
| Fuse, breaker, overload relay open, stay open while the fault is there, are set again | `test_breaker_opens_and_stays_open_while_the_fault_is_there`, `test_overload_relay_and_emergency_stop_open_a_contactor`, played in phases 3 and 4 | PASS |
| Batteries give back less than they took | `test_batteries_store_and_give_back_less_than_they_took` | PASS |
| Long line at 3300 V | 0.07 W lost where 400 V loses 2.69 W | PASS |
| Older 48 V works, poles, lamps, cables of an old save | `test_era2_power`, `test_steam`, eight older saves | PASS |
| A machine looked at in the moment it is placed | D-016 | PASS after repair |

What the model leaves out: `docs/reports/V050_KNOWN_ISSUES.md`.
