# Entelechy 1.0.0 Genesis: audit on the main PC

Date 2026-12-25. Review only: no game file was changed, nothing was pushed, no feature was added.

**Class: RELEASE CANDIDATE.** What is built works in the automatic tests that were run, but for the small faults in section 11, and the exe plays, saves and comes back. Not RELEASE VERIFIED: nobody has played it through, the survival play of Era V to VII is missing, and some things the directives name are not there.

Words used here: **PASS** was run in this audit and came out right. **FAIL** was run and came out wrong. **NOT TESTED** nobody ran it. **NOT IMPLEMENTED** a directive asks for it and the game does not have it. All checks are automatic: scripts, scripted clicks and pictures I looked at. **No human play of 0.6.0 to 1.0.0 is on record.** The Founder opened this build for the first time while the audit was running; that is not counted as a test.

## 1. Branch, commit, files

| Check | Result |
|---|---|
| Remote and branch | `rizawn/Entelechy`, `origin/release/v1.0.0-genesis` |
| Commit | `8307ae9ca58db25e6cbd711ee9c7b45f7d5b0520`, same as the remote: PASS |
| Large files (LFS) | 2334 of 2334 present, `fsck` clean: PASS |
| Work of the Founder | own worktree `build/v100`; the main folder was not touched |

## 2. Environment and build

| Check | Result |
|---|---|
| Godot 4.7.2 with templates, MSVC, CMake, Ninja, Python | present, nothing was installed: PASS |
| Native C17 core | 13 of 13 in Debug, 13 of 13 in Release: PASS |
| GDExtension | loads, the game says "native mechanics ready": PASS |
| First import of the assets | the editor ended with a crash once, the second run was good (A-08) |
| Exe, **built again on this PC** from the commit above | `Entelechy.exe` 299,514,296 bytes, sha256 `eeed3c7f61fff5ba9a8f5782a2d347091d84e78f3fd5a0c30304abc7c6c2f9c2`; `mechanical_bridge.dll` sha256 `7969197ca2a1273cd6c9cc3e3a96b9d1489843dcaf01783b7e5bd4c9a78be70b`. Not the bytes of the server build |
| Exe started and played | PASS: three starts to the menu and into the world, then two full runs, exit code 0, no error in the logs. It was drawn by the RTX 5060 |
| RTX 5060, Vulkan | works, but **only with a workaround** (A-01) |

## 3. Tests

| Suite | Result |
|---|---|
| All headless suites together, first time since 0.6.0 | **488 passed, 1 failed**, 509 s. The failure is an old test world (A-05) |
| Smoke run in a window | 76 of 76 |
| Founder run in a window: walking, gathering, building, map | 59 of 59 |
| Survival career of Era I, nothing given | 44 of 44 |
| Visual checks | 863 of 866 (A-02, A-05) |
| Design desk by mouse: own NOR, own tests, revision, board, devices | 68 of 69 (A-05) |
| Laboratory by mouse: breadboard, circuit board, program | 46 of 48. Both failures are the script: since 0.7.0 two buttons are called "Drawing" and it presses the wrong one (A-04, A-05). A first run beside another window gave 9 failures; the likely cause is that the windows took the focus from each other |
| Play run: save, swim, zoom, 12 km flight | 41 of 41, slowest frame of the flight 10 ms. The first try beside other windows hung and was stopped |
| Own designs written for this audit, in no book | 14 of 14 as expected |

## 4. Content by version

Registered: 998 items (420 to place), 1641 recipes, 68 places of work, 64 stages, 265 goals, 413 models, 998 icons, 61 sounds. No placeholder texts, no "TODO", no rule that asks for a blueprint by its number.

| Version | State | Missing against its directive |
|---|---|---|
| 0.4.0 Industrial | PASS | |
| 0.5.0 Electrical | PASS | |
| 0.6.0 Electronic and Digital | PASS | |
| 0.7.0 Materials, Circuit Design | PASS | |
| 0.7.5 Blueprint Expansion | PASS, BP-031 to 070 | |
| 0.8.0 Automation | PASS, BP-071 to 110 | NOT IMPLEMENTED: drawing a ladder by hand (it is written as text and shown as a live ladder), function blocks, structured text as such, teaching an arm by moving it |
| 0.8.5 Networks | PASS, BP-111 to 150 | NOT IMPLEMENTED: a SCADA screen put together with the mouse (it is written as text; alarms, trends and history work) |
| 0.9.0 Advanced Industrial | PASS, BP-151 to 210 | NOT IMPLEMENTED: a picture of the part in parametric CAD, a picture of the tool path in CNC |
| 0.9.5 Ecosystem | PASS in tests | |
| 1.0.0 Genesis | PASS, BP-211 to 250 | NOT IMPLEMENTED: Industrial Challenge, Engineering Laboratory and Sandbox as modes; there is Survival and Creative. Left out on purpose, for the Founder to decide |

Survival play of Era V to VII: **NOT TESTED**. Era V stopped at phase 1 of 9. The registries say every goal can be reached; that is not play.

## 5. Blueprints

| | Number |
|---|---|
| Expected | 250 |
| Registered | 250 (70 circuits, 180 plans) |
| Structurally valid | 250 |
| Missing, placeholders | 0, 0 |
| Ran and passed their own tests in this audit, usual settings | 250: BP-001 to 070 with 227 tests, BP-071 to 250 all 180 |
| Every value of every setting | NOT TESTED here; the server reports it for BP-001 to 210 |
| Built in a real world and run there | BP-250 only, with the parts it is made of |
| Played by a human | 0 |

The tests of the book do not show everything. Those of BP-250 never ask its robot cell or its machine hall, so I asked them: the robot cell made its boards, also after a power cut, and the machine hall put a machine together that counted its pieces: 3 of 3 PASS.

Not limited to the official designs: PASS. Own majority gate, own transistor NOR, own two-of-three PLC program, own robot program, own oil cylinder, own gears (17:43), own CNC shaft, own two-controller network and own belt machine all worked, and four wrong designs were refused for the right reason.

## 6. Function by subsystem

| Subsystem | Result | By |
|---|---|---|
| Gathering, crafting | PASS | career, founder run |
| Crank, gears, crusher | PASS | smoke, career |
| Conveyors, inserters, storage | PASS | career, suites |
| Water, pumps, pipes, tanks | PASS | own chain, section 7 |
| Boilers, engines, turbines | PASS | own chain, BP-222, campus |
| Concrete, foundations | PASS | suites, campus |
| DC and AC, motors, transformers, batteries | PASS | suites, BP-224 |
| Transistors, NAND | PASS | BP-001, own designs |
| Breadboard and circuit board by mouse | PASS | laboratory run |
| Own board: draw, test, revise, make, use | PASS | design desk run |
| Computer programs, controllers, sensors | PASS | laboratory run, suites |
| Blueprint made and used again | PASS | suites, desk run, campus |
| PLC and ladder | PASS | own programs, BP-071 to 095 |
| Robot arms | PASS | own program, BP-096 to 110 |
| Network, SCADA | PASS | own network with a cut cable, campus |
| Warehouse, AGV, rail | PASS | campus: 6 pieces stored, 4 loads carried; the train brought ore |
| Hydraulics, pneumatics | PASS | own cylinder 17 kN, stalls at 60 kN |
| CAD, CNC | PASS | own shaft, a bar too short is refused |
| Machine of one's own | PASS | own belt drive, BP-204 to 210 |

## 7. Water

Own layout, in no book: river, intake, steam pump, check valve, pipes, tank, boiler, steam engine, dynamo, lamp.

- Without a fire everything stays at zero. **PASS**
- With a fire the tank fills to 200 l, the boiler is filled again from 6 to 20 l, engine and dynamo turn at 233 rpm, the lamp takes 21.6 W. Fuel and water are both counted. **PASS**
- Engine shut: the lamp fades within about 150 s, which is the energy in the flywheel. The water goes on. **PASS**
- Saved and read in the middle: goes on as before. **PASS**
- By itself, with controllers: BP-024, BP-090, BP-236 and the 13 water tests. **PASS**

## 8. What it looks like, on the RTX 5060

Looked at: menu, new world, forest, grass, rocks, ore, water from above and below, reflections, shadows, first person with hands, building preview, 9 parts of the campus, all pages of the bag, and the screens of desk, laboratory, PLC with ladder, SCADA, operator screen, robot, crane, vehicles, freight port, CNC mill, assembly bench and plans.

No missing texture, no missing model, no broken page. Faults: A-02, A-06, A-07.

## 9. Performance

1920x1080, Vulkan, RTX 5060 Laptop, Ryzen AI 7 350, 15 GB RAM. Chrome, Discord and others were open.

| Scene | High | Laptop | Low |
|---|---|---|---|
| Grassland, first person | 133 fps, p99 8.4 ms | 364 fps | 450 fps |
| Forest, first person | 191 fps | 473 fps | 615 fps |
| River valley | 199 fps | 441 fps | 696 fps |
| Small workshop | 133 fps | 354 fps | 481 fps |
| Flight, new land all the time | 268 fps, p99 9.9 ms | 490 fps | 717 fps |
| Campus BP-250, 328 machines, at work | 125 fps, p99 13.8 ms | 203 fps, p99 10.3 ms | NOT TESTED |
| 1000 mechanical parts | 70 fps, p99 19.3 ms | NOT TESTED | NOT TESTED |
| 1000 electric machines | 65 fps, p99 29.1 ms | 53 fps, p99 49.6 ms | NOT TESTED |
| The same scenes on the AMD 860M | **18 to 31 fps** | NOT TESTED | NOT TESTED |

- From about 500 machines on the processor is the limit, not the graphics card. At 500 electric machines one frame of 202 ms was seen, a visible stutter.
- The game holds 200 to 330 MB of counted memory and 215 to 500 MB on the card; the whole card had 2.9 GB in use at most.
- Measured by `nvidia-smi` without a limit on the frames: up to 98 % load, 119 W, 77 °C. No statement about cooling follows from it: nothing was compared.
- Load of the processor in percent: NOT TESTED. Its time per frame is in the logs, 2.5 ms (grassland) to 6.7 ms (1000 machines).
- Direct3D 12: NOT TESTED, Vulkan had no fault that would call for it.

## 10. Saves

| Check | Result |
|---|---|
| Personal saves copied away before the first start | `build/save_backup_2026-12-25_v100audit`, byte for byte the same |
| Personal saves after the audit | PASS: the three files of the world are byte for byte as before. `settings.cfg` changed because the Founder played meanwhile |
| Save and load inside the engine | PASS, all 17 save tests and the career |
| Campus: played in the exe, saved, closed, started again, compared | PASS: 328 machines, 279 parts, 79 cables, water, steam, train and the 8 programs of controllers and robot are the same after the new start, and production went on. 0 of 15 checks failed |
| Old personal world (seed 931224600) in 1.0.0 | opened by the Founder, the log says "world ready". Its contents were not compared: NOT TESTED |

## 11. Faults

| No. | Severity | Fault | How to see it | Where | What to do |
|---|---|---|---|---|---|
| A-01 | P1 for this PC, not the game | The game lands on the AMD 860M. The NVIDIA driver has no Vulkan entry in the registry, so no Vulkan program finds the RTX 5060 | start the game, look at the load of the cards: the session of the Founder ran with 97 % on the 860M | Windows driver 32.0.16.1664 | install the NVIDIA driver again, "clean install". In the game: say so when a slower card was taken |
| A-02 | P3 | The shaft of the hydraulic motor and of the machine stand stands still in the picture while it turns in the simulation | `visual_check.gd`, or run BP-160 to 175 and look | `entelechy/visuals/machine_motion.gd`, table `SPIN` | two lines: `Spin_Main` for `hydraulic_motor` and `machine_stand` |
| A-03 | P3 | After any loss of current a robot arm stands with "FAULT: the current was gone" until somebody presses RESET. Meant as a guard, and the page of BP-240 says so. A newly built campus always begins like this, and the page and tests of BP-250 do not mention it. In the first campus run of ten minutes the arm made nothing | build BP-250, light the boilers afterwards, open the SCARA robot | `entelechy/scripts/robots/robot_core.gd:115`, text of BP-250 | say it in the text of BP-250, or raise no fault before the first start; ask the arm in the tests of BP-250 |
| A-04 | P3 | Two buttons called "Drawing" on the electronics workbench: one is a page, one turns the breadboard into a drawing | open the workbench in creative | `entelechy/scripts/ui/lab_view.gd`, `bench_page.gd` | another name for one of them |
| A-05 | P3 | Tests that were not brought along: the world `qa_world_070.json` lacks about 226 newer things, the desk run expects five pages instead of six, `machine_bench` is asked for a shaft it does not have | full run, `desk_check.gd`, `visual_check.gd` | `entelechy/tests/` | make the test world again, correct two expectations |
| A-06 | P3 | From far above, rivers become steps and in places a thin grey line without water | zoom out about 45 steps | the coarse land in `entelechy/scripts/world/` | draw the river as a band of its own at that distance |
| A-07 | P3 | Alarm texts are cut at 40 letters without a sign: "there is nothing for i" | operator screen of BP-244 in the campus | `entelechy/scripts/plc/plc_text.gd:349` | allow more, or refuse a longer text while it is written |
| A-08 | P3 | The first import of all assets can end with a crash of the editor | fresh clone, first import | Godot 4.7.2 | the setup script already tries again; keep it |
| A-09 | P3 | 18 source files are longer than the 500 lines of the project rule, the longest has 2020 | `wc -l` | `scripts/plans/plans_sites.gd` and others | split the books when they are next touched |
| A-10 | P3 | `LICENSE.txt` is not in the branch | look for it | root of the repository | copy it from the main folder before any release |

No P0. No P1 in the game itself. An error seen in `el_work.gd:94` came from a script of this audit that opened a machine by a way no click takes; it is not a fault of the game.

## 12. What to do next

1. Founder: repair the NVIDIA driver, then play. A new survival world, Era I to IV first.
2. Founder: decide about the three modes and about the editors that are text today (ladder, SCADA, CAD, CNC).
3. Then the small faults: A-02 (two lines), A-03, A-04, A-07, and the tests of A-05.
4. Finish the survival run of Era V to VII. It is the largest hole in the evidence.
5. Compare a copy of an old personal world before and after opening it in 1.0.0, before this is called a release.
