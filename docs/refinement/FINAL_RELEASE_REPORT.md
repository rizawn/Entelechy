# Final report of the refinement, 1.0.1

**Class: RELEASE CANDIDATE**

Program: `builds/windows/v1.0.1/Entelechy.exe`, commit `32a5207`, see [v1.0.1.md](../releases/v1.0.1.md). Commits after it change only tests and texts.

**Who tried what:** everything below was done by scripts or by the agent that wrote the game. No person has played 1.0.1. There was no independent review.

## Results

| What | Command | Expected | Found | Result |
|---|---|---|---|---|
| Native part | `scripts/server/build_native.ps1` | all pass | 13 of 13 | PASS |
| Game, all suites | `scripts/server/run_tests.ps1` | all pass | 581 of 581 in 82 parts, revision `32a5207` | PASS |
| Pictures of every model and screen | `visual_check.gd`, window | all pass | 895 of 895 | PASS |
| Play, founder's list, modes, laboratory, desk, templates, editors, planner | `*_check.gd`, window | all pass | 41, 59, 11, 48, 69, 40, 29, 28; none failed | PASS |
| 250 official blueprints | [BLUEPRINT_REGRESSION_REPORT.md](BLUEPRINT_REGRESSION_REPORT.md) | all pass | circuits 4514 of 4514; 445 combinations of programs and works, five faulty ones repaired | PASS |
| Templates | [PROGRAMMABLE_DEVICES.md](PROGRAMMABLE_DEVICES.md) | at least 3 for each device | 33 devices, 68 programs, 147 of 147 combinations | PASS |
| Fifteen drills, measured | [MINING_DRILLS.md](MINING_DRILLS.md) | the rate they name | see there | PASS |
| Old worlds | [SAVE_MIGRATION_REPORT.md](SAVE_MIGRATION_REPORT.md) | open, save, open again, nothing lost | 7 copies from 0.4.0 to 1.0.0 | PASS |
| Every item | [ITEM_FUNCTIONAL_AUDIT.csv](../qa/ITEM_FUNCTIONAL_AUDIT.csv) | every cell passes | 1026 items made, placed, used, saved; 980 of them also in use together with other things | PASS, integration of the rest NOT TESTED |
| Automatic metal in the steam age, from empty hands | [SURVIVAL_PLAYTEST_REPORT.md](SURVIVAL_PLAYTEST_REPORT.md) | metal without a hand | iron 4.8, copper 5.6 a minute, none through the bag | PASS |
| Whole survival way | the same | every chapter | new world: 46 of 46 chapters up to the end of Era V without a failure; older world: Era V chapters 4, 5, 6, 7, 8, 9 | PASS up to stage 49; stages 50 to 63 NOT TESTED as one chain |
| Performance | [PERFORMANCE_COMPARISON.md](PERFORMANCE_COMPARISON.md) | measured in both versions | 0 to 13 % longer frames on the laptop; more in a mining works of 1000 machines, which brings up four times as much | PASS as a measurement, no gain |

## The exported program

`scripts/server/exe_check.ps1` starts the real exe, presses real keys, saves with F5, closes the window, starts it again and compares the files.

| World | Found | Result |
|---|---|---|
| Copper and iron works of the new survival world: drill, belts, splitter, two furnaces, 207 machines | two starts, two minutes each: drill +6 runs, furnaces +12 runs each time. After loading: 207 machines, 85 parts, bag, 71 goals, 15 links, water and steam the same. No error in the log | PASS |
| A script world at the end of Era VI: 515 machines, 339 links, 4 programs, a computer, a train, a robot with a program changed by the player. Its goods were given to it, so it proves the program and not survival. For this test 60 plates more were put into the three crates of the robot | two starts, one minute each: the robot carried 15 pieces, was saved with a plate in its hand, held the same plate after the start and carried 16 more. Programs went on by 1.1 million instructions. Machines, designs, boards, screens, memory, batteries, water, steam and train as before. No error in the log | PASS |

![Copper works in the exported program](pictures/exe_copper_works.png)

## Faults found and repaired

21 faults of the game (R-01 to R-21) and the findings of the main PC are in [DEFECT_LEDGER.md](DEFECT_LEDGER.md), each with its cause and the test that watches it. The last three were found by the last rounds: a plan that did not say which circuit boards it was built without, robots that stood still for ever after a loss of current with a piece in the hand, and drills far away that slowed the game.

## Open

- A-09: some source files are longer than they should be. No effect on play.
- A-10: `LICENSE.txt` of the game exists neither in Git nor on this PC. The Founder has to supply it. Release 1.0.1 lies in the private repository without it, on the word of the Founder; needed before the repository or a build goes public. BLOCKED.
- 1000 machines that all carry much: below 30 fps on Intel Iris Xe.
- Not tried on the main PC with its RTX 5060, nor on AMD graphics.
- A world of 1.0.0 in which an axis had moved cannot be mended by the program.
- A person has to play it: whether it is fun, clear and well paced is not known.
