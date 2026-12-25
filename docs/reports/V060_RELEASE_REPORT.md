# v0.6.0 The Electronic and Digital Age | release report

**ERA IV — RELEASE CANDIDATE**, 2026-12-25. Every step of the survival scenario was carried out by script, and the exported game passed. Not RELEASE VERIFIED, see the end.

Words used below: *tested* means by script. *Seen* means a picture was looked at. *Played* means used in the survival play, by script. Nothing here was played by a person.

| | | |
|---|---|---|
| 1 | Starting version | 0.5.0 (`25b887b` on `migration/windows-server`), branch `dev/v0.6.0-electronics` |
| 2 | Baseline | 0.5.0 closed on this PC: 323 tests, native 7 of 7, survival play, exported exe |
| 3 | Semiconductors (A) | Sand to crystal to wafer to die, diodes and transistors that conduct by a curve. Tested, seen, played |
| 4 | Analog electronics (B) | Native solver in time: resistors, capacitors, coils, diodes, transistors, amplifiers. 974 checks against sums done by hand, 300 random circuits. Tested, seen, played |
| 5 | Breadboard and instruments (C) | Laying out, drawing, supply, multimeter, oscilloscope, generator, counter, component tester, logic analyzer; faults in words. Tested, seen, played |
| 6 | Digital logic (D) | 33 packaged chips whose gates are worked out, memories, clocks. 708 rows of truth tables, 4033 checks. Tested, seen, played |
| 7 | Circuit boards and chips (E) | Copper by hand or by itself, rules, making by hand or by machine, chips of one's own up to 64 gates. Tested, seen, played |
| 8 | Computer (F) | E8 with 78 instructions, assembler, stepping, registers and memory to look at. 23 640 checks. Programs reach nothing of the PC. Tested, seen, played |
| 9 | Embedded control (G) | Ten sensors, three controllers, motor drive, data cable, hub, monitoring station. Tested, seen, played |
| 10 | New definitions | 192: 38 machines and devices, 78 materials, goods and tools (15 of them tools), 39 components, 33 packaged circuits, 4 breadboards |
| 11 | Ids in all | 768, all of them with a test that passed |
| 12 | Recipes in all | 1013, of them 309 for things of this era; all run or cast |
| 13 | Research | Seven stages in a row, 29 to 35 |
| 14 | Changed from earlier eras | The planner counts current, steam, coal and water. Overload is only said when it is one (D-033). No older id was changed or removed |
| 15 | Water after the electronics | No change in how water flows, all older tests pass; a pump started and stopped by a program. `V060_WATER_REGRESSION_REPORT.md` |
| 16 | Energy | Boards drink from the power network and the energy between them is booked. A board at rest pays as well (D-032) |
| 17 | Saves | Format 7. Worlds with every machine of 0.4.0 and 0.5.0 converted, originals kept. `V060_SAVE_MIGRATION_REPORT.md` |
| 18 | Tests | `run_tests.gd` 393 of 393, model check 771 of 771, smoke run 76, play check 41, founder check 59, laboratory 48, native 12 of 12 in Debug and Release. `V060_TEST_REPORT.md` |
| 19 | Survival play | 74 of 74 steps, going on from the world 0.5.0 was finished with, seed 42. `V060_SURVIVAL_ACCEPTANCE.md` |
| 20 | Exported exe | Exported again after D-037 and played in two worlds: opened, played for 90 s, saved, closed, started again, played on. 28 of 28 checks passed, no error in the log, Vulkan. The first exe failed three checks: one was D-037, two asked a world without material for production. `data/v060_exe.txt` |
| 21 | Performance | On an Intel Iris Xe, Laptop: 55 frames a second with 21 machines, 29 with 630. High is not playable there. `V060_PERFORMANCE_REPORT.md` |
| 22 | Defects | 36 found up to now, 35 closed, 1 open and accepted (D-010). In this version D-022 to D-035 and D-037; D-036 belongs to 0.7.0 |
| 23 | Player's book | Source in `docs/gitbook`, 768 pages, 15 219 links, none broken. **Not published** |
| 24 | Pictures | 12 in `docs/releases/v0.6.0`, each looked at. `V060_VISUAL_VALIDATION.md` |
| 25 | Put off | Files, colour and sound of the computer, radio, rails in a plan. `V060_KNOWN_ISSUES.md` |
| 26 | Files | `builds/windows/v0.6.0/`, `V060_RELEASE_MANIFEST.md` |

## Gates of the Genesis roadmap

The roadmap that arrived on 2026-12-25 (`docs/plans/genesis/qa/RELEASE_GATES.md`) asks for thirteen gates.

| Gate | State | Shown by |
|---|---|---|
| G0 Preservation | passed | Everything in git, no history rewritten; copy of the old saves; `docs/migration` |
| G1 Architecture | passed | `docs/engineering`, `docs/plans/era4` |
| G2 Native | passed | 12 of 12 in Debug and Release, `V060_NATIVE_TEST_REPORT.md` |
| G3 Content | passed | 768 of 768 ids, `docs/qa/ITEM_FUNCTIONAL_AUDIT.csv` |
| G4 Blueprints | does not apply | Official blueprints begin with 0.7.0. The 26 circuits of the library are tested in `test_era4_circuits` |
| G5 Nothing out of nothing | passed | Books of energy, water and goods in the suites; no way round the recipes gains anything |
| G6 Water | passed | `V060_WATER_REGRESSION_REPORT.md` |
| G7 Survival | passed, by script | `V060_SURVIVAL_ACCEPTANCE.md` |
| G8 Saves | passed | `V060_SAVE_MIGRATION_REPORT.md`; the exe closed and started again |
| G9 Performance | passed | `V060_PERFORMANCE_REPORT.md` |
| G10 Presentation | passed on one PC | Vulkan on Iris Xe; no other graphics card was tried |
| G11 Independent review | **open** | No finding of the reviewer has come in (`docs/review`). None is claimed |
| G12 Release | passed: exact exe with hashes, started clean, played, saved and opened again; book and manifest are there |

## Coverage and success are two things

| | |
|---|---|
| Definitions registered | 768 |
| Tested | 768, that is 100 % |
| Passed / failed / blocked | 768 / 0 / 0, that is 100 % of those tested |
| Used in the survival play | 149 of the 192 of Era IV, 43 only in tests. `V060_FULL_ITEM_AUDIT.md` |

A test that passes says that the thing does what the test asks. It does not say that it is fun, clear or balanced.

## Why not RELEASE VERIFIED

- No person has played it.
- The independent review has not taken place (gate 11).
- It ran on one PC only, with integrated graphics. It was never started on an NVIDIA or AMD card.
- Not every placeable piece was used in the survival play; some only in tests.
- The electronics were not compared with a professional circuit simulator.

## Next

A person plays it, and the first PC tries the exe once. Then 0.7.0, planned in `docs/plans/era5`.
