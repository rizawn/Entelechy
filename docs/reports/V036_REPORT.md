# v0.3.6 Steambridge | report and continuation

**Classification: RELEASE CANDIDATE.** Every system of the directive is in the game and the scripted checks pass. It is not called VERIFIED: no person has played or heard it, and it ran on one PC only.

## Baseline
v0.3.5 as released (`f570c17`). Work is on `dev/v0.3.6-steambridge`, local only, not pushed. `builds/windows/v0.1.0`, `v0.2.0`, `v0.3.0` and `v0.3.5` still match their SHA256SUMS (9 of 9 each).
PC: Ryzen AI 7 350, RTX 5060 Laptop, Windows 11, Godot 4.7.2.

## Tests
| What | Result |
|---|---|
| Native Debug and Release (ctest) | 5 of 5 programs in each |
| `run_tests.gd`, 16 suites | 175 of 175 |
| `visual_check.gd` | 365 of 365 |
| `smoke_run.gd` | 76 of 76 |
| `play_check.gd` (injected keys and mouse, real window; swimming and diving with keys) | 41 of 41 |
| `founder_check.gd` | 59 of 59 |
| `career_check.gd` (Era I in survival), then `reload` in a new process | 44 of 44, 5 of 5 |
| `bridge_check.gd` A to G (Era 1.5 in survival, from the career world) | 48 of 48, in one run |
| same, H: a new process, 133 machines compared one by one | 6 of 6 |
| Copies of real saves: 0.1.0 (two), 0.2.0, 0.3.0, 0.3.5, the Founder's world | every item equal, machines and parts all there, run, save, reload, originals kept |
| Release exe, empty profile | starts, native core found, no errors; loads the played world with Enter, saves with F5, closes, loads again |

Scripted, not human. The playthrough moves the player instead of walking and runs machine time faster than real time. It crafts by the same calls a click makes, no item is given. The release exe refuses outside scripts, so it was driven with key presses only; the whole playthrough ran in the project, not in the exe.

**Found and fixed by these checks.** Belts that end against a pipe or funnel were never filled, although an arm could take from them. A closed world stayed in memory. Belts worked out the ground height in every frame. Coal was hardly visible on the map.

## Power, measured
| Hand crank with | Direct: rpm, W, ore a minute | Behind a 2:1 gear pair |
|---|---|---|
| 1 crusher | 51.7, 67, 12 | 62.3, 44, 7 |
| 2 crushers | 29.1, 75, 14 | 50.4, 69, 12 |
| 3 crushers | 6.4, 24, 3 | 38.5, 79, 12 |

There is no fixed limit on machines, only torque. In the played factory 1, 2 and 3 machines gave 58, 45 and 40 rpm.
Steam crank: 200 W at best from 1000 W of steam; 61 rpm and 194 W with two machines and belts. Steam engine: 480 W at best.
Dynamo or converter: at most 320 W. Four motors and a lamp in the played factory: 216 W given, 209 W used, all four machines running. Five motors and six lamps on the test stand: 412 W wanted, 320 W given, voltage falls to 42 V. Six braked motors open the fuse; it is set again after two motors are taken off.
Books of the playthrough close; the test stand checks them to 50 J.

## Performance
1920x1080, High, VSync off, `bench.gd`. Milliseconds: mean / p95 / p99.
| Machines in view | v0.3.5 mechanical | v0.3.6 mechanical | v0.3.6 steam works |
|---|---|---|---|
| 100 | 6.06 / 6.70 / 8.53 | 6.43 / 7.19 / 7.69 | 6.33 / 7.33 / 7.95 |
| 500 | 8.00 / 9.51 / 11.44 | 8.21 / 9.49 / 12.17 | 7.89 / 9.92 / 12.54 |
| 1000 | 13.81 / 16.68 / 20.38 | 13.91 / 15.63 / 18.31 | 17.07 / 21.00 / 28.00 |

1000 steam machines: 59 fps, slowest frame 110 ms, simulation tick 2.0 ms. Low preset: 2.37, 5.61 and 13.77 ms.
Five minutes with 1000 steam machines (720p, another process running): 18.0 ms at the start, 16.2 ms at the end; memory 309 MB, video memory 645 MB, nodes and objects did not change.
Frame limits measured: 30, 45, 60, 90, 120 exact; menu and pause 60.
The first load after installing took 21 s on an empty profile, the second 2 s. No temperatures were measured. Integrated and AMD graphics: not tested.

## Acceptance
All by script on the PC above. P = `bridge_check.gd` phase, S = `test_steam.gd`, L = `test_limits.gd`, N = native tests.
| ID | Status | Evidence |
|---|---|---|
| A01, A02 | PASS | branch, `PROVENANCE.json` (no new third-party assets), checksums above |
| A03, A04, A05 | PASS | tables above; A05 by `founder_check`, `play_check`, `test_flow` |
| B01, B02 | PASS | N, S crank, L reduction; table above |
| B03, B04 | PASS | `test_sim`, N `test_sources_add`, `test_sources_conserve`, loops refused |
| B05, B06 | PASS | P D (old machines run, throttle stops them), S dynamo |
| C01, C02 | PASS | S drill, `test_view` old terrain, old saves |
| C03 | PASS | P C, L tap: full cup, felled tree |
| C04 | PASS | `test_view` trunk, `test_build` stairs, `play_check` |
| C05 | PASS | `play_check` with keys, `test_view` saved while swimming. The river itself was not swum by script, a lake was |
| C06, C07, C08 | PASS | P C and D, S siphon and pump, N siphon, level, pump |
| C09 | PASS | S wrong ports |
| D01 to D04 | PASS | `test_bench`, P C (strip, rod, wire, sheet, cable by hand), pictures |
| D05 | PASS, simpler than asked | steam crank and dynamo are made from real parts in the grid; only the transmission has open sockets |
| D06, D07 | PASS | `test_items` (everything from the wild), P: a phase is recorded once and kept after loading |
| E01, E02 | PASS | P B and D, S kiln |
| E03 | PASS | L boiler reasons, closed valve; P D low water |
| E04, E05 | PASS | S shared steam, N; crank and piston follow the shaft (`visual_check`, pictures) |
| E06 | PASS | P H: loaded hot, runs on |
| F01, F02 | PASS | P C to E |
| F03 | PASS | four machines at once, 209 W in total. They draw less than 60 W each because their work needs less |
| F04, F05 | PASS | P E overload and reset, S cap, L fuse |
| F06 | PASS | S motor and its own dynamo run down; P H cables |
| G01, G03 | PASS | `test_view` lip; belt surface 0.36 of a cell |
| G02 | PASS | S for seven machines, drill apart; steam assembler P F |
| G04 | PASS | `test_factory` |
| G05, G06 | PASS | S and L arm |
| G07 | PASS | P F, S line, L output full |
| G08 | PASS | S upgrade |
| G09 | PASS | P F (600 m away and back), `test_streaming`, `test_flow` pause |
| H01, H02, H03 | PASS | P G, S incline, `test_plans` |
| H04 | PASS | `test_build`, picture of the gable house |
| H05 | PASS | hands measured at 0, 20, 100 and 900 km |
| H06 | PASS | pictures before and after; banks are still slightly toothed |
| I01 | PASS | pictures at 720p, 1080p, 1440p, 4K |
| I02 | Events PASS, sound NOT TESTED by ear | `play_check`, `test_view` |
| I03, I04 | PASS | above; the soak was five minutes |
| I05 | PASS with a limit | exe starts, loads, saves, loads; the full survival run was in the project |
| I06 | PASS | release folder, this file. Human approval: open |

## Content status
200 items: 99 materials, parts and tools, 71 machines, 30 construction pieces. 218 recipes, 172 by hand or bench, 46 in machines (v0.3.5: 98 and 109). Generated list: `docs/design/MECHANICAL_CONTENT_CATALOG.md`.
Models: Forma sources in `entelechy/visuals/source`, 107 baked models. Sounds: synthesised.
Not in the game: anything of Era II beyond the small forms above, sharing plans online, gamepad, other languages.

## For the Founder: play and listen
New survival world, about two hours. Write down where you stop or read twice.
1. Load the crank until it nearly stops, then put a gear pair behind it. Is the reason clear?
2. Bench (E): cut a sheet, roll a rod, draw wire. Is turning the crank pleasant or a chore?
3. Fill a bucket, swim, dive. Does the muffled sound fit?
4. Boiler to steam crank: is it clear what is missing at each moment?
5. Is the bag of 36 places too small in Era 1.5?
6. Lamp, motors, too many motors, fuse.
7. Two belts, two arms, steam assembler, cable in a crate.
8. Draw a plan, turn it, build it.

## Continuation
Stage: release built. Next action: the Founder plays and listens. Then decide between a 0.3.7 of comfort (bench takes from crates, bigger bag) and the Era II directive. Era II has not been started.
Rebuild: README, section Build. Evidence folders: `build/v035/`, `build/v036/` (ignored by git). Not pushed, not published.
