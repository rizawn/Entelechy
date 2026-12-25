# Tests | 0.5.0

All automatic, on one PC (Ryzen AI 7 350, RTX 5060 Laptop, Windows 11, Godot 4.7.2). Nobody has played this version by hand.

| What | Passed | Failed |
|---|---|---|
| Native programs, Debug and Release (`V050_NATIVE_TEST_REPORT.md`) | 7 of 7 each | 0 |
| `run_tests.gd`, 31 suites (`docs/qa/REGRESSION_REPORT.md`) | 323 | 0 |
| `visual_check.gd`: every model, icon, moving part | 695 | 0 |
| `smoke_run.gd` | 76 | 0 |
| `play_check.gd`: injected keys and mouse in a real window | 41 | 0 |
| `founder_check.gd` | 59 | 0 |
| `career_check.gd`: Era I in survival | 44 | 0 |
| `era3_check.gd`, phases 1 to 9 | every check of the last run of each phase | 0 |
| Every registered id (`docs/qa/FULL_ITEM_FUNCTIONAL_AUDIT.md`) | 576 | 0 |
| Saves of eight older worlds (`V050_SAVE_MIGRATION_REPORT.md`) | 8 | 0 |

"Last run" matters: phases of the survival play failed before they passed. What failed, and whether the game or the script was at fault, is in `V050_SURVIVAL_ACCEPTANCE.md`. Six defects of the game were found and repaired in this version, D-016 to D-021. Of 21 found in all, 20 are repaired; D-010 is open.

## Figures from the runs

- Direct current: generator at 150 rpm, motor 126 rpm at 92 V. 2273 W asked for, 1089 W there, and the generator says it is overloaded.
- Alternating current: 395 V, 50.7 Hz. Rolling mill on a motor of up to 2681 W at 45.3 Hz.
- Distribution: 400 V up to 3300 V and down again, 359 V behind the second transformer, 54 m of overhead line, three lamps of 311 to 313 W at the mine.
- Control: float switch starts the pump at 5, 16 and 14 litres and stops it at 55 and 53. Overload relay set to 2.5 A opens after 5 s.
- Works on current alone: 23 refined copper out of ore the drill brought up. Assembler: 60 contact sets.
- Storage: battery rack at 1119 kJ after 720 s of charging. Lamp 55 W from the mains, 14 W from the rack.
- Railway: automatic train with 100 copper ore, 27 refined copper and 27 slag, up to 2.6 m/s, 8.7 kW from the network.
- Station and works together: 374 V and 49.3 Hz, against 234 V and 36.1 Hz on the engine alone.

## Also run on Linux

A second look on another system, without a window and without a graphics card. It does not replace the runs above.

| What | Passed | Failed |
|---|---|---|
| Native programs, GCC, Debug and Release | 7 of 7 each | 0 |
| The five unit programs again with the address and undefined behaviour checks of GCC | 5 | 0, nothing reported |
| `run_tests.gd`, 31 suites, headless | 323 | 0 |

The core compiled without a change. In the bridge one line had to be replaced in a copy: `native/src/mechanical_bridge.cpp` uses `__declspec(dllexport)`, which GCC does not know. The Linux library and its entry are not in the repository. The scripts that need a window or a graphics card, the survival play and the benchmark were not run there.

## The last run, on the second PC

Core i7-1165G7, Iris Xe, Windows 11, Vulkan, 2026-12-25. The library was compiled again there.

| What | Passed | Failed |
|---|---|---|
| Native programs, Debug and Release | 7 of 7 each | 0 |
| `run_tests.gd`, 31 suites side by side | 323 | 0 |
| `visual_check.gd` | 695 | 0 |
| `smoke_run.gd`, `play_check.gd`, `founder_check.gd` | 76, 41, 59 | 0 |
| `career_check.gd`, and loading its world again | 44 and 5 | 0 |
| `bridge_check.gd` A to H | every phase | 0 |
| `era2_check.gd` 1 to 9 | every phase; phase 1 at the second try, see T-002 in `docs/review/COORDINATION.md` | 0 |
| `era3_check.gd` 1 to 9 | 12, 7, 10, 15, 10, 11, 32, 5 and 8 | 0 |
| `exe_check.ps1` with a world of Era II | 10, two things were not in that world | 0 |
| `exe_check.ps1` with the world of Era III, phase 9 | 12 | 0 |

Benchmark of the electrical works and the ten-minute run: `V050_PERFORMANCE_REPORT.md`.

## What these tests cannot show

Whether it is fun, clear, too long or too loud. How it runs on another PC. What a player does that no script thought of. Whether the solver agrees with a professional circuit simulator.
