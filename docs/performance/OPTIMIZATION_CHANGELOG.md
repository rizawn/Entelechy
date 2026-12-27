# What was changed

One change at a time, each measured against 1.0.1 by turns. Numbers P-xx are those of [BOTTLENECK_LEDGER.md](BOTTLENECK_LEDGER.md).

| Files | Change | Ledger |
|---|---|---|
| `world/world_sky.gd` | Soft shadow edges and blended steps from shadow quality High on; glow follows its setting | P-01, P-03 |
| `visuals/shaders/water*.gd*` | One body, two shaders: with and without the finished picture | P-02 |
| `world/chunk.gd`, `world_view.gd` | Ranges of the tree shapes follow the detail setting | P-04 |
| `core/settings.gd` | New setting `glow`; frame limits 30, 45, 60, 75, 90, 120, 144, 165, none; coarser model steps on Performance and Laptop; a setting that an old file does not know takes the value of its preset; first start fits the graphics unit | P-03, P-04, P-13 |
| `build/processing.gd`, `mech_sim.gd`, `sim_bridge.gd` | Fewer look-ups for each machine and tick | P-05 |
| `build/machine_views.gd` | Empty belts are passed over; machines beyond 50 m turn in every fourth frame | P-07 |
| `build/plant_views.gd` | By distance and direction of view, the slow part by quarters | P-07 |
| `interaction/interaction.gd` | The machine under the crosshair is described ten times a second | P-06 |
| `build/rails.gd`, `trains.gd` | Heights under the track are remembered | P-08 |
| `core/quests.gd` | The stage is remembered until a goal is added | P-09 |
| `ui/icons.gd`, `app/main.gd` | Pictures are fetched ahead by the engine's loader | P-10 |
| `ui/world_map.gd` | Deposits on a thread; the world rests behind the map | P-11 |
| `ui/factory_tab.gd` | The list of machines stays, its words change | P-12 |
| `ui/settings_menu.gd`, `ui/hud_text.gd` | Row for glow, names Performance and Balanced, F3 with real figures | |

Not changed: recipes, items, power, water, rates, blueprints, programs, the save format, the native library.
