# Era II in the code (v0.4.0)

Era II is data in the registries of the older eras plus a few new parts of the simulation. There is no second registry and no second engineering simulation.

| Part | File | Job |
|---|---|---|
| Laws | `core/src/plant.c`, `core/src/network.c` | boiler, fire, flow, current, sources of power by torque and speed. C17 |
| Bridge | `native/src/mechanical_bridge.cpp` | calls of the core from GDScript |
| Machines, parts, stages | `scripts/core/era_two.gd` | merged into `BuildingDB` and `Quests` |
| Items, tools, patches | `scripts/core/era_two_items.gd` | merged into `ItemDB` |
| Recipes | `scripts/core/era_two_recipes.gd` | merged into `RecipeDB`; recipes of the three drills are derived there |
| Concrete | `scripts/build/concrete.gd`, `scripts/interaction/site_use.gd` | sites, their steps, saving; the clicks |
| Ground | `scripts/interaction/ground_use.gd`, `scripts/world` | heights changed per grid corner |
| Waste heat | `scripts/build/waste_heat.gd` | condenser, radiator, heat exchanger, pyrometer |

`like`: a new machine names an older one, and shares its controls, texts and rules. A newer part of the same family may be placed over the older one.

Saves are format 5. New: concrete sites, changed ground, counters of the new goals. Formats 1 to 4 are converted when they are opened; the original file is kept beside it.

## Stages and subjects
The directive names eleven branches. They became eight stages in a row, because each needs the goods of the one before: civil 14, 15; metallurgy 16; thermal and fluid 17; mechanical, electrical and instruments 18; manufacturing and automation 19; mining and logistics 20; structures 21. Transportation is deferred.
