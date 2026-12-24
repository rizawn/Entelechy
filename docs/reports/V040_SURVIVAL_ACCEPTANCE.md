# Survival acceptance | 0.4.0

The 50 steps of the directive, one line each. Played by script, not by a person. The world is one and the same all the way: `career_check.gd` (Era I, from an empty survival world), `bridge_check.gd` (Era 1.5), `era2_check.gd` phases 1 to 9 (Era II). Every piece is gathered, processed, cast and crafted by the same calls a click makes; nothing is given. The player is moved instead of walking, and machine time runs faster than real time.

**42 done in the played world, 2 done in part, 1 done in a test world only, 5 not done.**

| Step | Result | Evidence |
|---|---|---|
| 1 to 4 Resources, workshop, mechanical power, first parts | done | `career_check` 44 of 44 |
| 5, 6 Limestone, sand, gravel | done | phase 1 |
| 7 Cement | done | phase 1, stage 14 |
| 8 Shovel and hoe | done | phase 1, wooden and iron |
| 9 Prepare a site | done | phase 1: levelled, 0.00 m uneven after |
| 10 Planks | done | `career_check`, sawmill |
| 11 to 15 Formwork, mixing, pouring, curing, stripping | done | phase 2: 4 cells in 15 s, 8 panels back |
| 16 A permanent workshop | done | phases 2 to 6 on cast foundations; the hall is phase 8 |
| 17 Iron and coal | done | phases 1, 3 |
| 18 to 20 Refined iron, coke, steel | done | phase 3, stage 16 |
| 21 Industrial components | done | phases 3 to 5 |
| 22 Industrial boiler | done | phase 4: accumulator 322 kJ |
| 23 Water intake | **in part** | The played boilers were filled by bucket. Intake, pump and pipe to a mill: `test_audit_water`, test world |
| 24 Steam distribution | done | phase 4: main, branch, accumulator |
| 25 Industrial engine | done | phase 5, stage 18 |
| 26 Transmission | done | phase 5 |
| 27 Precision components | done | phase 6, stage 19 |
| 28 Mining drill | done | phase 7: steam drill 60 ore, quarry machine running |
| 29, 30 Belts from the mine, automatic ore processing | done | phase 7: quarry, belt, crusher, crate, 368 pieces carried on by the arm |
| 31 Automatic metal | **test world only** | `test_metal_line_works_by_itself`: 24 steel, 20 slag. In the played world steel was carried by hand |
| 32 Industrial assembler | done | phase 6: 20 runs |
| 33 Industrial inserter | done | phase 7, arm for three pieces |
| 34 Components made automatically | **in part** | phase 6: the assembler makes them, material was laid in by hand |
| 35, 36 Reinforced foundation, a larger works | done | phase 8: 12 cells, hall of steel and glass |
| 37 to 41 Railway, locomotive, wagon, transport, unloading | **not done** | Put off, see `RAILWAY_SYSTEM.md` |
| 42 Power and production figures | done | phase 8, picture `8_statistics` |
| 43, 44 Plan of a hall, built again from it | done | phase 8: 35 pieces, 3 machines and 32 parts more |
| 45, 46 Save, exit | done | F5 in the exported exe, window closed, process ended |
| 47, 48 Start the exported exe, load | done | `builds/windows/v0.4.0/Entelechy.exe`, own empty profile, driven with key presses only; started twice, second time from its own save. Picture `exe_second_start` |
| 49 Everything as it was | done | phase 9, a new process: 189 machines and 149 parts equal. In the exe: 189 machines, 149 parts and the bag equal before, after the first and after the second start |
| 50 Work goes on | done | phase 9: three more steel ingots. In the exe: the world of phase 8 has cold boilers and nothing to work on, so nothing new was made there. The world of phase 7, drill boiler still hot, was loaded in the exe: the steam drill brought up four more ore in a minute |

## What the play did not touch

Built or used in the played world: 37 of the 62 new machines and 6 of the 40 new construction parts. The other machines were tried only in test worlds: large concrete mixer, block machine, industrial drill, isolation, check and drain valve, heat exchanger, thermometer, industrial pump, steam pump, water meter, turbine, steel gears, gearbox, pulley, clutch, torque limiter, flywheel, tachometer, utility pole, junction box, disconnect switch, circuit breaker, industrial corner, silo. Of the parts, the play used the foundations and the pieces of the steel hall.

## What failed on the way

- Phase 5 showed a working condenser as "WRONG PORT": defect D-012, repaired and tested afterwards.
- Phase 8 failed the first time. The script ran out of concentrate and roof parts, because it asked for more than it had made. The script was corrected, not the game, and the phase was played again from the save of phase 7.
- Step 31 had no test at first. Writing one found defect D-013 (a blast furnace could not be fed without hands).
- Phases were played one after another in several processes, each from the save of the one before.
