# v0.4.0 Industrial Revolution | release report

**Classification: ERA II — RELEASE CANDIDATE.** Everything in the version passes its tests, the survival way through all eight stages has been played by script, and the exported exe loads and continues that world. It is not RELEASE VERIFIED: steps 37 to 41 of the acceptance scenario (railway) were not carried out, two steps only in part, and no person has played it.

Words used below: *tested* means by script. *Seen* means a picture was looked at. Nothing here was played by a person.

| | | |
|---|---|---|
| 1 | Starting version | 0.3.6.1 (`b2a5481`), branch `dev/v0.4.0-industrial`, local only |
| 2 | Baseline | All suites of 0.3.6.1 passed before the work began; the exes of 0.1.0 to 0.3.6.1 still match their checksums, 9 of 9 files each |
| 3 | Features | Below, 11 to 21 |
| 4 | New definitions | 208: 62 machines and network parts, 40 construction parts, 106 materials, parts and tools |
| 5 | Changed older definitions | 1: the port adapter got a use. The old definitions of all other 199 ids of 0.3.6.1 and its 218 recipes are the same, compared by script. Three older models were baked again |
| 6 | Machines in all | 133 |
| 7 | Construction parts in all | 70 |
| 8 | New tools | 23: shovels, hoes, pickaxe, axe, and the hand tools of concrete, steel and wiring work |
| 9 | Recipes | 506: 313 by hand or at a bench, 138 in machines, 39 of drills, 16 cast on the spot |
| 10 | Research | Eight stages in a row, 21 with the older eras. The directive proposed eleven branches side by side |
| 11 | Civil engineering | Hoe, shovel, level, fill. Concrete sites with formwork, rebar, pouring by hand, belt or arm, curing by volume, stripping. Four load classes. Tested, seen, played |
| 12 | Heat | Industrial boiler, mains, accumulator, condenser, radiator, heat exchanger, insulation of lines, thermometer, valves. Tested, seen. Boiler, main, accumulator, condenser and tank were played, the rest was not |
| 13 | Power | Industrial engine 2400 W, turbine 4500 W, dynamo 2400 W, motors, reinforced cable, panel, breaker. Tested, seen. Engine, dynamo, motor, cable and panel were played; turbine, breaker and gearboxes were not |
| 14 | Metal | Washer, coke, blast furnace, steel furnace, foundry, rolling mill, bronze. Tested, seen, played |
| 15 | Manufacturing | Lathe, mill, drill press, press, saw, winding and fastener machines, industrial assembler. Tested, played |
| 16 | Mining | Steam drill, industrial drill, quarry machine, forecast how long a patch lasts. Tested; steam drill and quarry machine were played, the industrial drill was not |
| 17 | Logistics | Belts twice as fast, arm for three pieces, steel crate, silo. Tested, played except the silo |
| 18 | Fluids | Industrial tank, pump, drain, meters, adapters. Tested; in play the boilers were filled by bucket |
| 19 | Infrastructure | Steel halls, sheet and glass, roads that make you faster. Tested, seen, hall played |
| 20 | Railway | **Not done.** `docs/engineering/RAILWAY_SYSTEM.md`. The directive for 0.5.0 asks for it before electric trains |
| 21 | Instruments | Pressure gauge, thermometer, tachometer, water meter, panel, views of one kind of line, works and factory pages. No steam flow meter, float valve or separate ammeter |
| 22 | GitBook | Source in `docs/gitbook`, pages made from the registries, links checked. **Not published** |
| 23 | Performance | As 0.3.6 for shaft works, about 9 % slower for 500 and more steam machines. 1000 industrial machines: 47 frames a second on High, 56 on Laptop. `V040_PERFORMANCE_REPORT.md` |
| 24 | Tests | `V040_TEST_REPORT.md`, `V040_SURVIVAL_ACCEPTANCE.md` |
| 25 | Saves | Seven worlds of 0.1.0 to 0.3.6 converted, originals kept. `V040_SAVE_MIGRATION_REPORT.md` |
| 26 | Classification | RELEASE CANDIDATE |
| 27, 28 | Limits, put off | `V040_KNOWN_ISSUES.md` |
| 29 | Files | `builds/windows/v0.4.0/`, `V040_RELEASE_MANIFEST.md` |
| 30 | Next | A person plays it for two hours. Then 0.5.0, the electrical revolution, which has been begun on a branch of its own |

Documents named by the directive that do not exist in this project: ITEM_REGISTRY, RECIPE_SYSTEM, INVENTORY_TRANSACTIONS, LOGISTICS, MACHINE_BUFFERS, INDUSTRIAL_PRODUCTION, TECHNOLOGY_PROGRESSION. Their subjects are in `docs/architecture/ITEMS_AND_PRODUCTION.md` and the code. They were not read, because there is nothing to read.
