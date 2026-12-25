# v0.3.5 Project Renaissance | report and continuation

**Classification: RELEASE CANDIDATE.** The mandatory list of the directive (section 84) is built and passes automated checks. It is not called VERIFIED because no person has played it or listened to it, and it ran on one PC only.

## Baseline
v0.3.0 as released (`db6dcda`), audit fixes in `ac86771`. Work is on `dev/v0.3.5-renaissance`, local only. `builds/windows/v0.1.0`, `v0.2.0` and `v0.3.0` still match their SHA256SUMS.

## Tests
| What | Result |
|---|---|
| Native Debug and Release (ctest) | 4 of 4 programs in each configuration |
| `run_tests.gd`, 12 suites | 138 of 138 |
| `visual_check.gd` | 236 of 236 |
| `smoke_run.gd`, project and exported build that also holds the tests | 76 of 76 each |
| `play_check.gd` (injected keys and mouse, real window) | 37 of 37 |
| `founder_check.gd` (menu to upper floor, inventory and grid by real clicks, map, worlds, empty hands) | 55 of 55, three runs in a row |
| `career_check.gd` (survival from nothing to the wall factory, all seven stages) | 44 of 44 |
| same, `reload` in a new process | 5 of 5, state identical |
| Real saves of 0.1.0 (two), 0.2.0, 0.3.0 (career with ten hotbar slots, running factory) and a copy of the Founder's own world | load, every item counted equal, machines and parts all there, run, save, reload |
| Release exe in a neutral folder with fresh user data | starts, native core found, no errors, exit 0; no developer path or tool name in the file |

The career check moves the player instead of walking and runs machine time faster than real time (4,119 s). The founder check sets the view direction by script; clicks and keys are real events. Loading and saving were exercised in the exported build that holds the tests, not in the release exe itself, which has the same game files.

**Found and fixed by these checks.** Dropping a whole pile raised a script error after the move and did not mark the world as changed. Checks that failed for reasons of their own: the founder check failed several times while the window was losing focus to other use of the PC and once more because it aimed at the top of a footing on a slope. The script now presses keys again, ignores the real mouse and aims at the ground.

## The automated chain (section 76)
Logs, crate, hopper, river-driven sawmill (timber, bark), sorter, chutes, assembler (with pegs from a second crate), walls in a crate, six of them built into a house. In the career check: 22 walls and 49 bark kept apart, 2.0 of 2.6 possible runs a minute. Power cut on purpose: "NO POWER: no source reaches this machine"; mended: runs on. It works while the player is 2.5 km away and goes on after loading.

## Bottlenecks measured (section 77, `test_factory.gd`)
One hand crank, sawmill and assembler, crate to crate.
| Step | Measured | What the Factory page says |
|---|---|---|
| Runs | 9.0 timber, 3.0 walls a minute at 36.4 rpm | nothing holds it back |
| No logs | stops, every log accounted for | assembler waits for timber; it comes from the sawmill: needs 1 wood |
| Store full | stops | its output is full |
| Shaft removed | 0 rpm | has material but no speed |
| Second assembler | still 3.0 walls, 19.5 rpm | (the arm is the limit; the inspector shows the source) |
| Gear pair at the crank | 4.0 walls at 22.7 rpm | |

## Performance
Ryzen AI 7 350, RTX 5060 Laptop, 1920x1080, High, VSync off, seed 42, `bench.gd`. Milliseconds: mean / p95 / p99.
| Scene | v0.3.0 | v0.3.5 |
|---|---|---|
| Grassland, first person | 5.80 / 6.03 / 6.28 | 5.92 / 6.18 / 7.47 |
| Forest | 4.01 / 4.17 / 4.39 | 4.01 / 4.22 / 4.46 |
| River valley | 3.73 / 3.92 / 4.17 | 3.72 / 3.94 / 4.09 |
| Small workshop | 6.22 / 6.63 / 6.75 | 6.25 / 6.79 / 7.06 |
| Machine, first person | 6.73 / 7.07 / 7.22 | 6.73 / 7.10 / 7.25 |
| 10 km up | 4.78 / 5.28 / 6.29 | 4.78 / 5.37 / 6.08 |

| Machine components in view | v0.3.0 mean | 0.3.5 before the work | 0.3.5 mean / p95 / p99 |
|---|---|---|---|
| 100 | 6.19 | 6.17 | 6.06 / 6.70 / 8.53 |
| 500 | 12.92 | 12.74 | 8.00 / 9.51 / 11.44 |
| 1000 | 31.36 | 36.08 | 13.81 / 16.68 / 20.38 |

At 1000: 72 FPS (an earlier run the same day gave 12.72 ms, 79 FPS), slowest frame 123 ms, CPU 6.4 ms, GPU 7.1 ms, draws 7262 to 2431, video memory 1162 to 711 MB. What it was: every bolt and lamp was its own draw, and models were animated several times per drawn frame. What limits it now: CPU and GPU are nearly level; the simulation tick is 3.7 ms, of which the native core takes 0.02 ms.
A first run of the world scenes right after a native build showed spikes up to 429 ms in the forest; the repeat did not. The table is the repeat.

## Content status
| Class | What |
|---|---|
| VERIFIED PLAYABLE | the seven stages, the hand line, the copper line, the river factory, routing with a sorter, inventory, grid, book, bench, stairs to an upper floor, map, worlds |
| IMPLEMENTED, checked by unit tests and pictures only | rock drill, splitter, merger, corner conveyor, grindstone recipes, large crate, bin, stone and slope pieces, doors, gates, windows, planner |
| PARTIAL | first-person precision far from the start; map detail at coarse zoom |
| PLANNED | blueprints, research bench, optional challenges, manufacturing quality, inclined conveyors, gable walls, Eras II to VII |

## For the Founder: listen and play
Headphones, Settings > Audio at default.
1. Chop, quarry, mine: does each stroke fit the hand?
2. Steps on grass, earth, stone and on a plank floor or stair.
3. Crank, gears, saw, crusher, belt: does the pitch follow the speed, does it stop when the line stops?
4. Stand by the river, then walk away: does water fade naturally?
5. Machine, effects and interface volumes: does each move only its own sounds? Is the click pleasant after a hundred times?
6. Play a new survival world for 30 minutes without help. Write down where you stop or read twice.

## Continuation
Stage: J, release built. Next action: the Founder plays and listens. After that, decide on blueprints for 0.3.6 or the Era II directive.
Rebuild: README, section Build. Evidence folders: `build/v035/` (ignored by git). Not pushed, not published.
Could be removed on request: `tests/validation/` and `orchestration_test/` in the repository root (from before 0.1.0, not used by the game), `kenney_impact-sounds.zip` (the Founder's file, not used).
