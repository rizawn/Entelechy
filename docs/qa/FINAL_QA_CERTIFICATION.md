# Final certification of the tests | 0.4.0

By script, on one PC. This is a record of what was run, not a promise that nothing is wrong.

| | |
|---|---|
| Registered items / tested | 205 / 205 |
| Registered blocks (construction parts) / tested | 70 / 70 |
| Registered tools / tested | 48 / 48. Twelve that gather or dig were tried on right and wrong targets, the other 36 are in the item audit |
| Registered machines and network parts / tested | 133 / 133 |
| Registered recipes / run or cast | 506 / 506, `RECIPE_VALIDATION_REPORT.md` |
| Test cases in `run_tests.gd` | 259 |
| Passed / failed / blocked | 259 / 0 / 0 |
| Checks of the scene scripts | 790: 570 + 76 + 41 + 59 + 44, none failed |
| Coverage of ids | 408 of 408, 100 %. This counts ids with a test, not every state an id can be in |
| Pass rate | 100 % of what was run |
| Survival scenario | 42 of 50 steps, 2 in part, 1 in a test world only, 5 not done (railway) |
| Defects found / repaired / open | 15 / 14 / 1 (D-010, accepted) |
| Water, boilers and steam | pass, `WATER_SYSTEM_AUDIT.md`, `STEAM_SYSTEM_AUDIT.md` |
| Factories | pass, one hour in one go, `LOGISTICS_SYSTEM_AUDIT.md` |
| Saving | pass, `SAVE_LOAD_STRESS_REPORT.md` |
| Performance | `docs/reports/V040_PERFORMANCE_REPORT.md` |
| Evidence of play | pictures in `docs/releases/v0.4.0/`, `docs/reports/V040_SURVIVAL_ACCEPTANCE.md` |
| Exported exe | `builds/windows/v0.4.0/Entelechy.exe`. Loads the played world, saves, closes, loads again: equal. Driven by key presses |
| Classification | **ERA II — RELEASE CANDIDATE** |

Not RELEASE VERIFIED, because mandatory steps of the scenario were not carried out.
