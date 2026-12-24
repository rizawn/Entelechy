# Survival acceptance | 0.5.0

The 88 steps of the directive. Played by script, not by a person. The world is one and the same all the way, seed 42, begun empty: `career_check.gd` (Era I), `bridge_check.gd` (Era 1.5), `era2_check.gd` (Era II), `era3_check.gd` and `era3_grid.gd` (Era III, phases 1 to 9). Every piece is gathered, processed, cast and crafted by the same calls a click makes; nothing is given. The player is moved instead of walking, and machine time runs fast. Each phase is a process of its own that loads the world the one before saved.

**88 of 88 steps done.** Steps 1 to 80 were played again from an empty world on the second PC on 2026-12-25; figures below are from the first run, those of the second differ by a few per cent. Steps 81 to 88 were done with the exported game.

| Step | Result | Evidence |
|---|---|---|
| 1 to 5 Gather, primitive tools, workshop, mechanical power, metal parts | done | `career_check` 44 of 44, run again with 0.5.0 |
| 6 to 10 Water, boiler, steam, steam engine, industrial manufacturing | done | `bridge_check`, `era2_check` phases 3 to 5, played with 0.4.0 |
| 11 to 18 Limestone, cement, concrete, terrain, formwork, pour, cure, industrial foundations | done | `era2_check` phases 1, 2, 4; again in every phase of Era III: two to six cells cure in 10 to 29 s |
| 19 to 21 Iron, steel, precision parts | done | `era2_check` phases 3 and 6; every part of Era III is made of them |
| 22 to 24 Copper wire, insulation, windings | done | phase 1 |
| 25, 26 DC generator, mechanical drive | done | phase 1: the industrial steam engine at 150 rpm turns the generator on its shaft |
| 27 to 29 Circuit, lamp, volts and amperes | done | phase 1, on the board of the electrical workstation: lamp 5.3 W, voltmeter 24.7 V, ammeter 0.21 A |
| 30, 31 DC motor, a machine driven by it | done | phase 1: 126 rpm at 92 V; the generator is overloaded and says so, 2273 W asked for, 1089 W there |
| 32 to 35 Alternator parts, alternator, AC, frequency | done | phase 2: 395 V, 50.7 Hz on the frequency meter |
| 36, 37 AC motor, machine on AC | done | phase 2: 152 rpm; rolling mill, motor up to 2681 W at 45.3 Hz |
| 38 to 40 Transformer parts, transformer, transformation | done | phase 3: 400 V up to 3300 V and down again, 359 V behind the second one |
| 41 to 43 Distribution, poles, line | done | phase 3: 54 m of overhead line |
| 44 A separate facility | done | phase 3: the copper mine, three lamps of 311 to 313 W |
| 45 to 48 Electromagnet, relay, contactor, motor control | done | phase 4: contactor with overload relay and emergency stop in its coil circuit: 150 rpm, the red button stops it and lets it run again. Control cabinet with a relay and lamp on its board |
| 49 to 51 Float switch, automatic pump, automatic stop | done | phase 4: starts at 5, 16 and 14 l, stops at 55 and 53 l |
| 52 Protection | done | phase 3: a short circuit blows the fuse within 5 s. Phase 4: overload relay at 2.5 A opens after 5 s, set to 10 A and reset it holds |
| 53 to 56 Electric drill, conveyor, inserter, processing | done | phase 5: drill, belt, crate, arm, resistance furnace, arm, crate at the copper mine |
| 57 Electric Assembler V3 | done | phase 5: 60 contact sets |
| 58 A line that runs on current alone | done | phase 5: 23 refined copper out of ore the drill brought up, no hand between |
| 59 Electrical parts made by themselves | done | phase 5: arm, assembler, arm. The first crate was filled by hand |
| 60 to 63 Battery parts, cell, bank, charging | done | phase 6: rack at 1119 kJ after 720 s, up to 1526 W |
| 64, 65 Primary source off, backup | done | phase 6: the transfer switch goes over, lamp 55 W from the mains, 14 W from the rack |
| 66, 67 Source back, recharge | done | phase 6: 55 W again, 76.7 kJ taken up in 60 s |
| 68 Central power station | done | phase 7: boiler, steam turbine, turbo alternator, 305 rpm, 420 V |
| 69, 70 Substation, several facilities | done | phase 7: works, copper mine and power station on one network, 7933 W taken at once |
| 71 Hydro | done | phase 7: two river turbines, 1728 W |
| 72, 73 Electrified railway, electric locomotive | done | phase 7: 44 m of track with buffers and two platforms, traction substation, rail feeder, 600 V on the contact wire. Locomotive and wagon built, driven from the cab, coupled |
| 74, 75 Cargo, unloaded at another facility | done | phase 7: the automatic train takes 100 copper ore, 27 refined copper and 27 slag at the mine and brings them 27 to 31 m to the works, at up to 2.6 m/s with a full wagon and 8.7 kW from the network. The refined copper and slag came out of the line of phase 5; the ore came from the mine's crate and was filled up to 100 by hand |
| 76 Inspecting the network | done | phase 8: inspector at the machines and page Factory of the notebook: what holds it back, watts made and used over ten minutes |
| 77 A bottleneck found and resolved | done | phase 7: works and furnace on the engine alone 234 V, 36.1 Hz, furnace 1332 W. With the station 374 V, 49.3 Hz, furnace 3424 W |
| 78, 79 Electrical blueprint, factory expanded with it | done | phase 8: a control circuit of 4 machines with its wires and the parts on its board, drawn as a plan and built a second time out of the player's own stock. Its contactor works: 234 V on the coil |
| 80 Save | done | phase 8 |
| 81 to 83 Close the exported game, open it, load the world | done | `exe_check.ps1`: closed by its window, exit code 0, opened again, Continue |
| 84 Stored electrical energy | done | 1197.8 kJ in batteries before and after |
| 85 Water and steam | done | 763.2 l of water before and after; steam 1834.7 kJ, then 1829.2 kJ after 0.4 s of play |
| 86 Manufacturing | done | 315 machines, 186 parts, 95 cables, 3 boards, 94 goals and the bag as they were |
| 87 Railway | done | locomotive and wagon coupled, in the same place, automatic run on |
| 88 Production goes on | done | 6 runs of electric and resistance furnace in two minutes before, 6 in the two minutes after |

## What failed on the way

- **D-016:** looking at an electrical machine in the very moment it was placed raised a script error. Repaired.
- **D-018:** newer inserters had no moving parts in these runs. The game started the normal way was not affected. Repaired.
- **D-019:** a load shedder with a motor behind it switched 78 times in a few minutes. Repaired, the limits in phase 6 are the new ones.
- Phase 3 was played several times: stores full, a cable longer than it may hang, a pole in the way, a mine too far off.
- Phase 5: the script used up its only industrial assembler while building the better one, whose frames need it. The game has another way (frames at the workbench). The bank beside the lake was too low and wet for the line; stone footings carry it. The resistance furnace pulled the whole works down to 35 Hz, so the player opens the switch of the mine before going on.
- **D-020:** no train could get over a step of the ground, and an automatic one rolled past its platform behind a step downwards. Repaired: gear, weight, brake, turning back where the wire ends, and a text when a place is too steep.
- Phase 6: while the rack charged, the lamps on the same line went dim and the transfer switch stood on the battery. The charger got a switch of its own.
- Phase 7: the boiler of the power station burned empty while the player made rails at the works. The turbine stopped, the works alone could not carry the load, the contactor of the shaft motor let go. That is how the game is meant to be: two fires want feeding. The script now feeds both.

- Phase 9: the drill of the mine stands still. Its patch is used up and it says so. The furnace goes on from the crate.

All corrections besides the four defects were made to the script, not to the game.
