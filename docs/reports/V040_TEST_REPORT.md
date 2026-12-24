# Tests | 0.4.0

All automatic, on one PC (Ryzen AI 7 350, RTX 5060 Laptop, Windows 11, Godot 4.7.2). Nobody has played this version by hand.

| What | Passed | Failed |
|---|---|---|
| Native programs, Debug and Release (`V040_NATIVE_TEST_REPORT.md`) | 5 of 5 each | 0 |
| `run_tests.gd`, 25 suites (`docs/qa/REGRESSION_REPORT.md`) | 259 | 0 |
| `visual_check.gd`: every model, icon, moving part | 570 | 0 |
| `smoke_run.gd` | 76 | 0 |
| `play_check.gd`: injected keys and mouse in a real window | 41 | 0 |
| `founder_check.gd` | 59 | 0 |
| `career_check.gd`: Era I in survival | 44 | 0 |
| `era2_check.gd`, phases 1 to 9 | every check of the last run of each phase | 0 |
| Every registered id (`docs/qa/FULL_ITEM_FUNCTIONAL_AUDIT.md`) | 408 | 0 |
| Saves of seven older worlds (`V040_SAVE_MIGRATION_REPORT.md`) | 7 | 0 |

## Figures from the runs

- Hand crank with one, two, three crushers: 51.7, 29.1, 6.4 rpm; 67, 75, 24 W; 12, 14, 3 ore a minute. Behind a gear pair 62.3, 50.4, 38.5 rpm. Same as 0.3.6.
- Steam engine 479 of 480 W, industrial engine 1734 W (limit 2400), turbine 3827 W (limit 4500).
- Five motors and six lamps want 412 W from a 320 W dynamo: 320 W given, 41.7 V.
- Condenser: 1.49 of 1.83 litres back. Heat exchanger: 69 kJ in two minutes.
- Metal line without hands: 24 steel ingots in 15 minutes.
- One hour of a factory with 34 machines in 32 s: 5801 pieces, the energy book closes to 0.0 J of 14 640 kJ, no object more than before.
- Random building: four seeds, 700 steps each, no piece gained or lost. Twelve saves in the middle of the work.
- Energy of the played world: 7853 kJ of shaft work from steam, 1851 kJ of current made, 1817 kJ used, 34 kJ lost in cables.

## What these tests cannot show

Whether it is fun, clear, too long or too loud. How it runs on another PC. What a player does that no script thought of.
