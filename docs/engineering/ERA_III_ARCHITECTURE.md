# Era III in the code (v0.5.0)

Era III is data in the registries plus one circuit solver in the core. There is no second registry and no electrical simulation in GDScript: the script side writes the state of each part into a table, the core solves it, the script reads the answer.

| Part | File | Job |
|---|---|---|
| Circuit law | `core/src/circuit.c` | volts and amperes of any network, direct or alternating ([ELECTRICAL_CORE](ELECTRICAL_CORE.md)) |
| Motors, generators | `core/src/emachine.c` | rating plate to branch and torque line ([ELECTROMECHANICAL_COUPLING](ELECTROMECHANICAL_COUPLING.md)) |
| Trains | `core/src/train.c` | force, speed and brake heat of a train |
| Bridge | `native/src/mechanical_bridge.cpp` | `plant_step` 4 (circuit), 5 (machines), and trains |
| Who is wired to whom | `scripts/build/circuit_net.gd` | posts, cables, boards, islands, which current is on it |
| Ten steps a second | `scripts/build/circuits.gd` | state in, answer out, heat, contacts, books |
| What is felt | `scripts/build/sensors.gd` | level, pressure, heat, speed, piece |
| Texts | `scripts/build/circuit_text.gd` | first line of a panel, readings, advice |
| Goals | `scripts/core/circuit_goals.gd` | goals that count volts, watts and hertz |
| Machines, stages | `scripts/core/era_three.gd` | merged into `BuildingDB` and `Quests` |
| Items, recipes, components | `scripts/core/era_three_items.gd`, `era_three_recipes.gd`, `era_three_parts.gd` | merged into `ItemDB`, `RecipeDB` |
| Hands | `scripts/interaction/circuit_use.gd` | cables, posts, switches, repair, motor kits |
| Boards | `scripts/ui/board_view.gd` | workstation and control cabinet |
| Railway | `scripts/build/rails.gd`, `trains.gd`, `train_io.gd`, `train_views.gd`, `scripts/interaction/rail_use.gd` | track, cars, saving, pictures, driving |

The pilot current of 0.3.6 and 0.4.0 (48 V) runs on the same solver now. Its own solver is gone. Machines and cables of older saves keep working: a cable without post names joins the first pair at both ends.

**Saves** are format 6. New: posts of a cable end, boards, switch states, winding heat, battery charge, trains. Older files are converted when opened and the original is kept beside them.

**Limits of the core:** 12 288 posts, 16 384 branches, 512 transformer windings.
