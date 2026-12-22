# v0.3.0 Mechanical Industry | report and continuation

## Baseline
v0.2.0 as released: commit `a82361e` on main, tag `v0.2.0-baseline`. Its unit tests (109), visual checks (146), smoke (75) and play check (29) passed. `builds/windows/v0.1.0` and `v0.2.0` still match their SHA256SUMS. Work is on branch `dev/v0.3.0`. Nothing was pushed.

## Tests
| What | Result |
|---|---|
| Native Debug and Release (ctest: mechanics 5237 checks, network 127 checks, bridge probe) | 4 of 4 programs in each configuration |
| `tests/run_tests.gd` | every suite 0 failed |
| `tests/visual_check.gd` | 185 of 185 |
| `tests/smoke_run.gd`, project and exported build with tests | 76 of 76 each |
| `tests/play_check.gd` (injected keys and mouse, real window) | 36 of 36 |
| `tests/career_check.gd` (survival from nothing to the automatic line, all six stages) | 36 of 36 |
| same, `reload` in a new process | 5 of 5 |
| Real saves of 0.1.0 (recipe 1) and 0.2.0 (recipe 2) | load, machines and terrain intact |
| Recipe 1 and 2 heights against the 0.2.0 generator | 24,000 points, 0 differences |

The career check gathers, crafts and processes everything it uses. It moves the player instead of walking and runs machine time faster than real time (2,023 s of machine time). It runs from the project, not from the release exe.

The final career run first failed `crate.filled_*`. The hopper behind the crate had already taken one of the 40 pieces when the test counted (39 in the crate, 1 in the hopper, nothing lost). The test now counts right after the player's action. Game code was not changed, so the exported build is the tested one.

## Acceptance scenario (directive section 46)
By scripts, not by a person. P = play_check, C = career_check, R = career_check reload, S = smoke_run, V = pictures looked at.
| Steps | Result | Evidence |
|---|---|---|
| 1 to 4 launch, menu, new world, terrain | PASS | P start, S, V |
| 5 to 7 explore, first person, hands | PASS | P move, explore, camera; V |
| 8 to 10 wood, stone, ore | PASS | P gather, C stage 1 |
| 11 basic tools | NOT APPLICABLE | The player always has axe, pickaxe and hammer; tools are not crafted |
| 12 to 15 materials, foundation, parts, storage | PASS | C workshop.built, crate.filled |
| 16 to 23 crank, shaft, gears, crusher, real output | PASS | P build, crank, crusher; C stage 2 and 3 |
| 24 to 26 RPM, torque, power | PASS | C inspector.rpm_torque_power |
| 27 to 30 water, wheel, transmission, sustained power | PASS | C river.site_found, wheel |
| 31 to 33 gearbox and ratio | PASS | C gearbox |
| 34 to 39 clutch, flywheel, brake | PASS | C clutch, flywheel, brake |
| 40 to 47 loads, sawmill, storage, hopper, transport, automatic production | PASS | C wheel.drives_two, auto |
| 48 to 52 telemetry, overload, diagnosis, recovery | PASS | C overload, wheel.recovers |
| 53 to 55 leave, unload, return | PASS | C far |
| 56 to 60 save, close, relaunch, load, compare | PASS | C save.written, R |
| 61 to 64 extreme zoom, vegetation, Home, first person | PASS | P zoom; V |
| 65 stability | PASS | no errors in any run; no run longer than a few minutes, no long soak |

Order and machine time differ from a normal game: the parts were run in separate worlds and sessions.

## Performance
Ryzen AI 7 350, RTX 5060 Laptop, 1920x1080, High, VSync off, 300 frames each (`tests/bench.gd`). ms: mean / p95 / p99.
| Scene | v0.2.0 | v0.3.0 |
|---|---|---|
| Grassland, first person | 5.83 / 6.02 / 6.25 | 5.80 / 6.03 / 6.28 |
| Forest | 4.00 / 4.15 / 4.30 | 4.01 / 4.17 / 4.39 |
| River valley (same place, no river in 0.2.0) | 5.13 / 5.36 / 5.54 | 3.73 / 3.92 / 4.17 |
| Small workshop | 6.16 / 6.51 / 6.79 | 6.22 / 6.63 / 6.75 |
| 500 m up | 5.03 / 5.27 / 5.54 | 4.79 / 5.07 / 5.22 |
| 3 km up | 5.13 / 5.85 / 6.55 | 4.72 / 5.21 / 5.75 |
| 10 km up | 4.85 / 5.40 / 5.74 | 4.78 / 5.28 / 6.29 |

Small workshop on the other presets: Low 1.66, Medium 2.88, Ultra 12.36 ms.

| Components, all in view | Networks | Frame mean / p99 ms | Native step ms | Rebuild ms |
|---|---|---|---|---|
| 10 (A) | 1 | 5.94 / 7.17 | 0.002 | 0.4 |
| 20 (B) | 2 | 5.92 / 6.74 | 0.002 | 0.5 |
| 100 (C) | 10 | 6.19 / 8.21 | 0.003 | 2 |
| 500 (D) | 50 | 12.92 / 19.43 | 0.010 | 10 |
| 1000 (D) | 100 | 31.36 / 45.94 | 0.028 | 23 |

The bottleneck above 500 machines is GDScript and draw calls (7,262), not the core. Applied after measuring: machines beyond 160 m are not animated, lamps change only when their state does, machine sound no longer samples the terrain. Before that 1000 components took 58.7 ms. Scenario B and C lines are synthetic and have no conveyors.

## Pictures
`docs/releases/v0.3.0`, all from the running game. The forest edge: `forest_edge_before_after.jpg` (same camera, 500 m) and `altitudes.jpg` (100 m, 500 m, 1, 3, 10 km and closest zoom). Trees now shrink away at individual distances and the ground takes over their colour.

## Found by playing, fixed
- Inspector and goals could read a removed or just placed machine for one frame.
- The gearbox told the player to open "a clutch"; behind the gearbox that never helps, because the wheel keeps turning.
- The 100 W goal was out of reach of the crusher and sawmill it is meant for (89 W); it is 80 W now.
- Rivers looked like parallel lines and like sand roads from the air.
- Inspector and inventory overlapped at 1280x720 with UI scale 1.5.

## Continuation
- Stage: v0.3.0 exported and verified by automation. Classification: MECHANICAL INDUSTRY VERIFIED (automated evidence), awaiting the Founder's playtest.
- State: branch `dev/v0.3.0`, see its last commit. Changed files: `git diff --stat v0.2.0-baseline`.
- Blockers: none. Outstanding: a human playtest, listening to the new sounds, a second PC.
- Next action: Founder plays `builds/windows/v0.3.0/Entelechy.exe`. Do not start v0.4.0 (directives 04 to 06) before the Founder authorizes it.
