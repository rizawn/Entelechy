# Era 1.5 in the code (v0.3.6)

## Who does what
| Part | File | Job |
|---|---|---|
| Laws | `core/src/plant.c`, `core/src/network.c` | flow between two vessels, boiler, fire, current of an island; shaft lines with several sources. C17, tested in `tests/unit/test_plant.c` |
| Bridge | `native/src/mechanical_bridge.cpp` | `plant_step(kind, a, b)`, `source_curve(kind, input)` |
| Water, steam, fire | `scripts/build/plant_sim.gd` | which vessels touch, asks the core for every step, keeps the ledger |
| Current | `scripts/build/pilot_current.gd` | islands of cable, one source each |
| Arms | `scripts/build/arms.gd` | steam inserters |
| Connections | `scripts/build/ports.gd` | the one list of ports; the lips, the inspector and the tests read it |
| Where things may stand | `scripts/build/placement.gd`, `build_parts.gd` | cells, storeys, footprints |
| Workbench | `scripts/core/bench.gd`, `scripts/ui/bench_view.gd` | sheet, strips, effort; the close-up |
| Plans | `scripts/core/blueprints.gd`, `scripts/interaction/plan_use.gd` | capture, turn, try, pay, build; `user://blueprints.json` is read as data and checked |
| Patches | `scripts/world/deposits.gd` | an overlay on the terrain recipe, ids from 1000 |
| Clicks | `scripts/interaction/plant_use.gd` | what a click means, and the sentence that says so |

GDScript never works out a flow, a pressure or a power itself. It collects the inputs, calls the core and books the result.

## Upper storeys
A machine cell is one `Vector2i`. The storey is in its y: `cell.y + storey * 2^24`. `BuildingDB.storey_of`, `ground` and `on_storey` convert. Machines in worlds of older versions are on storey 0 and keep their cells.

## Books that must close
`session.ledger`: fuel, lost, steam_used, steam_lost, fire_work, shaft_from_steam, shaft_to_dynamo, current_made, drawn_water, spilled. `test_steam.gd` checks that fuel in equals what is stored, used and lost.

## Numbers
| What | Value |
|---|---|
| Hand | 40 N·m at a standstill, 75 rpm without load, about 78 W at best |
| Boiler | 20 l, 2400 W of steam from 3200 W of fire |
| Steam crank | 200 W at best, a fifth of its steam |
| Steam engine | 480 W at best |
| Dynamo, converter | 48 V, at most 320 W, three quarters of the shaft's work |
| Fuse | opens above 7 A |
| Fuel | coal 900 kJ, charcoal 360 kJ, wood 200 kJ, branch 40 kJ |

These are numbers of a game, not of a real boiler. They are no guide for building one.

## Saves
Format 4. New fields of a machine: water, steam, heat, fuel, firebox, tray, fit, links, phase, cycle, held, drop, reach, filter, gears, job, sheet, scrap, vein. All are checked in `GameSession` when a file is read. Older files are converted, the original is kept beside them.
