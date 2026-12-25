# Final certification of the tests | 0.5.0

By script, on two PCs. This is a record of what was run, not a promise that nothing is wrong. The certification of 0.4.0 is in the history of this file (`57b8de8`).

| | |
|---|---|
| Registered ids / with a test that passed | 576 / 576, `docs/reports/V050_FULL_ITEM_AUDIT.md` |
| New in this version | 168, of them 85 machines |
| Registered recipes / run or cast | 696 / 696 |
| Test cases in `run_tests.gd` | 323 in 31 suites |
| Passed / failed / blocked | 323 / 0 / 0, on both PCs |
| Checks of the scene scripts | 915: 695 + 76 + 41 + 59 + 44, none failed, on both PCs |
| Coverage of ids | 100 %. This counts ids with a test, not every state an id can be in |
| Survival scenario | 88 of 88 steps, by script |
| Defects found / repaired / open | 21 / 20 / 1 (D-010, accepted) |
| Water, boilers and steam | pass, `docs/reports/V050_WATER_REGRESSION_REPORT.md` |
| Electricity | pass, `V050_DC_`, `V050_AC_`, `V050_TRANSFORMER_`, `V050_CONTROL_` and `V050_BATTERY_TEST_REPORT.md` |
| Saving | pass, `docs/reports/V050_SAVE_MIGRATION_REPORT.md` |
| Performance | `docs/reports/V050_PERFORMANCE_REPORT.md` |
| Evidence of play | pictures in `docs/releases/v0.5.0/`, `docs/reports/V050_SURVIVAL_ACCEPTANCE.md` |
| Exported exe | `builds/windows/v0.5.0/Entelechy.exe`. Loads the played world, works, saves, closes, loads again: equal. Driven by key presses |
| Classification | **ERA III — RELEASE CANDIDATE** |

Not RELEASE VERIFIED: nobody has played it, Vulkan was not tried on the RTX 5060, and dams with pumped storage, which the directive names, are not in it.
