# Water after the electronics | 0.6.0

All older water tests ran again on 2026-12-25 without a change to them. 51 of 51 runs of the suites were clean, 392 tests passed, none failed.

| Asked for | Test | Result |
|---|---|---|
| Hose, siphon, hand pump, valves | `test_audit_water`, `test_steam` | pass |
| Swimming | `test_view :: test_a_swimmer_swims_on_after_loading`, `smoke_run` in a window | pass |
| Buckets, funnels | `test_audit`, `test_steam` | pass |
| Intakes, pumps, pipes, tanks | `test_audit_water`: every port of every part in four directions | pass |
| Lake to mill without a hand | the same | pass |
| Boilers, condensers | `test_steam`, `test_era2_heat`, `test_audit_water` | pass; condensed water goes back |
| Concrete mixers | `test_era2_civil`, `test_era2_works` | pass |
| Electric pumps | `test_era3_use` | 22, 80 and 215 l in 20 s, as in 0.5.0 |
| Float switch | `test_era3_control` | tank of 200 l full after 155 s, as in 0.5.0 |
| River turbine | `test_era3_ac` | 112 rpm, at most 1105 W, as in 0.5.0 |
| Random building | `test_audit_stress`, four seeds | no litre and no piece gained or lost |

New:

| Part | Evidence |
|---|---|
| Level sensor | shows the litres the tank really holds: half full is 5 V, within 0.15 V |
| Programmed pump | starts under the lower limit, stops at the upper one, stops when the sensor breaks: `test_a_controller_keeps_a_tank_between_two_limits` |
| River to tank over a computer | `test_era4_lab`: 74 % after 150 s, 13.8 kJ used, less than the river gave |

No change was made to how water flows. Known limits stay: no friction in pipes, no water hammer, all lakes on one level.
