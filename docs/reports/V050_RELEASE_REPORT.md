# v0.5.0 Electrical Revolution | release report

**ERA III — RELEASE CANDIDATE**, 2026-12-25. Every step of the survival scenario was carried out by script, and the exported game passed. Not RELEASE VERIFIED, see the end.

Words used below: *tested* means by script. *Seen* means a picture was looked at. Nothing here was played by a person.

| | | |
|---|---|---|
| 1 | Starting version | 0.4.0 (`57b8de8`), branch `dev/v0.5.0-electrical`; closed on `migration/windows-server`, on another PC |
| 2 | Baseline | All suites of 0.4.0 passed before the work began |
| 3 | Direct current (A) | Circuit solver, workstation with a board, generator, motor. Tested, seen, played |
| 4 | Alternating current (B) | Alternators, frequency, power factor, induction motors. Tested, seen, played |
| 5 | Distribution (C) | Transformers up to 3300 V, poles, breakers, fuses. Tested, seen, played. Towers, buried cable and pole transformer only tested |
| 6 | Control (D) | Relay, contactor, overload relay, float switch, control cabinet. Tested, seen, played |
| 7 | Electrified works (E) | 17 machines with motors of their own, motor kits, resistance and melting furnace, third assembler. All tested; drill, conveyor, arm, furnace and assembler played |
| 8 | Stored energy and more power (F) | Battery rack, charger, transfer switch, load shedder, turbo alternator, river turbine. Tested, seen, played |
| 9 | Railway (G) | Track, contact wire, substation, locomotive, wagon, automatic runs. Tested, seen, played. Curves, switches and signals only tested |
| 10 | New definitions | 168, of them 85 machines. 95 can be placed, 73 are materials, parts, components, tools and cars |
| 11 | Ids in all | 576, all of them with a test that passed |
| 12 | Recipes in all | 696, all run or cast |
| 13 | Research | Seven stages in a row, 22 to 28 |
| 14 | Water after the electrical work | No change in how water flows, all older tests pass. `V050_WATER_REGRESSION_REPORT.md` |
| 15 | Energy | The book of energy closes in the hour-long factory run; watts balance at every node of random networks. `V050_NATIVE_TEST_REPORT.md` |
| 16 | Saves | Format 6. Eight worlds of 0.1.0 to 0.4.0 converted, originals kept. `V050_SAVE_MIGRATION_REPORT.md` |
| 17 | Tests | `run_tests.gd` 323 of 323 (31 suites), model check 695 of 695, smoke run 76 of 76, play check 41, founder check 59, native 7 of 7 in Debug and Release. `V050_TEST_REPORT.md` |
| 18 | Survival play | 88 of 88 steps, seed 42, from an empty world. Played again from the first stone on the second PC: Era I 44 of 44, Era I.5 phases A to H, Era II phases 1 to 9, Era III phases 1 to 9 with 110 checks, none failed. `V050_SURVIVAL_ACCEPTANCE.md` |
| 19 | Exported exe | `builds/windows/v0.5.0/Entelechy.exe`, 264,464,600 bytes. Driven by real key presses: loads the world of the survival play with 315 machines, 3 boards, batteries and a train, plays two minutes, saves, closes, opens again, equal, works on. `docs/reports/data/v050_exe.txt` |
| 20 | Performance | On the RTX 5060, High: 1000 machines at 54 to 69 frames a second. On an Intel Iris Xe, Laptop: 1000 electrical machines at 21. `V050_PERFORMANCE_REPORT.md` |
| 21 | Defects | 21 found up to now, 20 closed, 1 open and accepted (D-010). In this version D-016 to D-021 |
| 22 | Graphics | Vulkan instead of Direct3D 12 since 2026-12-25, because the Intel driver stopped with the latter (D-021). **On an NVIDIA card this version has only run with Direct3D 12** |
| 23 | Player's book | Source in `docs/gitbook`, pages made from the registries. **Not published** |
| 24 | Pictures | 19 in `docs/releases/v0.5.0`, each looked at. `V050_VISUAL_VALIDATION.md` |
| 25 | Put off | Dams, pumped storage, steam locomotives, passenger cars. `V050_KNOWN_ISSUES.md` |
| 26 | Files | `builds/windows/v0.5.0/`, `V050_RELEASE_MANIFEST.md` |

## Two PCs

The version was written and first tested on a Ryzen AI 7 350 with an RTX 5060. It was closed on a Core i7-1165G7 with Iris Xe graphics after the move of 2026-12-25: library compiled again with another version of the compiler, all suites, the whole survival play from an empty world, export and the test of the exe. The pictures and most frame rates come from the first PC.

## Why not RELEASE VERIFIED

- No person has played it.
- The change to Vulkan was not tried on the graphics card on which the game was made.
- 49 of the 95 placeable pieces were used in tests only, not in the survival play.
- Pumped storage and dams, which the directive names, are not in it.

## Next

A person plays it, and the first PC tries the exe once with Vulkan. Then 0.6.0, planned in `docs/plans/era4`.
