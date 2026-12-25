# Tests | 0.6.0

All automatic, on one PC: Core i7-1165G7, Iris Xe, Windows 11, Vulkan, Godot 4.7.2, 2026-12-25. Nobody has played this version by hand.

| What | Passed | Failed |
|---|---|---|
| Native programs, Debug and Release (`V060_NATIVE_TEST_REPORT.md`) | 12 of 12 each | 0 |
| `run_tests.gd`, 51 runs of suites | 393 | 0 |
| `visual_check.gd`: every model, icon, moving part | 771 | 0 |
| `smoke_run.gd`: the first minutes of survival, seven window sizes | 76 | 0 |
| `play_check.gd`: injected keys and mouse in a real window | 41 | 0 |
| `founder_check.gd` | 59 | 0 |
| `lab_check.gd`: the pages of the laboratory with real clicks | 48 | 0 |
| `era4_check.gd`, `era4_control.gd`, phases 1 to 9 in survival | every check of the last run of each phase | 0 |
| Every registered id (`docs/qa/FULL_ITEM_FUNCTIONAL_AUDIT.md`) | 768 | 0 |
| Saves: worlds with every machine of 0.4.0, 0.5.0 and 0.6.0, one played world of 0.5.0 (`V060_SAVE_MIGRATION_REPORT.md`) | 4 | 0 |
| The exported game (`V060_RELEASE_REPORT.md`, row on the exe) | 28 of 28, in two worlds | 0 |

"Last run" matters: phases of the survival play failed before they passed. What failed, and whether the game or the script was at fault, is in `V060_SURVIVAL_ACCEPTANCE.md`.

## What did not pass at first in the last round

- **Model check, 741 of 746.** It asked every machine with a motor for a shaft that turns. Packaging press, electronics assembler, component placer, board tester and wafer tester have their shaft inside and a head that goes up and down. They did move. The check now looks at such heads, 24 of them in all eras.
- **Benchmark.** It read the computer of its scene after sixty steps of the boards without the power network, when the stores had run empty, and called it off. The scene is given its current back before it is read and measured. The same kind of fault as in 0.5.0.
- **A new check, no way round the recipes makes goods,** let a recipe through that was put in to cheat, because it looked at the wrong sum. Corrected, it finds the cheat and passes without it: from what is gathered to what is made nothing comes out of nothing.

## Figures from the survival play

- Silicon furnace 6.7 kW out of a 341 V bar; the hall on 366 to 369 V at 50 Hz.
- Player's own board on 21.9 V flashes a lamp of 55 W over a relay module.
- Computer: `1+..+10=055` after 117 instructions, the same after the power was cut and came back.
- Pump by a program: starts under a third of the tank, stops at 183 litres.
- Line of resistors: 180 in 350 s without a hand on them, held by a controller when the crate is full, built a second time from a plan.
- Last world: 369 machines, all the same after saving and loading.
