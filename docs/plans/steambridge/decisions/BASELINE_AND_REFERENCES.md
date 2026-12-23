# Baseline and reference audit

## Actual supplied evidence (document reports, not independently executed)
`references/baseline/docs/reports/V035_REPORT.md`: v0.3.5 RELEASE CANDIDATE; 138/138 unit, 236/236 visual, 76/76 smoke, 37/37 play, 55/55 founder scripted, 44/44 survival, reload 5/5. Native Debug/Release four test programs each. Release clean launch; save/load checked in exported test build, not release exe itself. Human play/audio, other PCs unverified. Existing automation chain logs → sawmill → sorter → assembler → wall. Current 98 items (37 materials/parts/tools, 33 machines, 28 building pieces), 109 recipes (86 hand/bench, 23 machine), seven stages, 9+27 inventory, map and multiple worlds. Stairs/ramps already present; machines not on upper floors. Do not recreate finished systems.

`references/baseline/docs/architecture/MECHANICAL_NETWORKS.md`: native C17 `core/src/network.c`, bridge `net_build`, `net_step`, `source_curve`, `mech_network.gd`, `mech_sim.gd`. Fixed 60 Hz. One source/tree, loops refused, clutch/belt slip caps reported 250/150 N·m, gears/belts 5% loss; gearbox shifts below 0.6 rad/s. Crank 40 Nm stall, 75 RPM unloaded, peak 79 W. Waterwheel relies on real river flow; still water yields nothing. Confirm source before changing.

`references/baseline/docs/architecture/ITEMS_AND_PRODUCTION.md`: ItemDB/BuildingDB, RecipeDB.RECIPES `{in,out,at,needs,load,work,grid,key,vein}`, `Inventory.slots` 36 null or `[id,n]`, first nine hotbar; carried pile and grid only reference items. `session.crushers[cell]` is historical machine buffer, 99 per item, movers fill to 20; recipe completes atomically. `Logistics.step()` 10 Hz fixed cell order. `session.structures` Vector3i(x,z,slot+20*storey), `BuildParts`; no renumbering. Save schema 3, original migration backups. Native simulation independent of rendering.

`references/baseline/docs/design/MECHANICAL_CONTENT_CATALOG.md`: legacy ore contains native copper and cold-formed copper plate/rod already exist. Keep this path. New copper ore and thermal copper refinement are parallel paths, not replacement. Existing rock drill, splitter, merger, corner belt, large crate, bin, grindstone, planner documented as implemented but not all full playthrough verified. Existing belt routing supports chutes/hoppers, but Founder reports direct machine output docking inadequate. Reproduce actual behavior before changing.

`references/baseline/docs/reports/KNOWN_ISSUES.md`: no tree/rock walking collision, no upper-floor machines, no blueprint/research bench/inclined conveyors/gables, one source, distant river banks stepped, stale impostors, far terrain square, hand jitter roughly 20–100 km, synthesized audio, one hardware. V035 measured 1000 components mean 13.81 ms (~72 FPS), p95 16.68, p99 20.38, worst 123 ms; 100 components 6.06 ms; 500 components 8.00 ms. Native tick only 0.02 ms of 3.7 ms total reported. Founder now reports 50–60 FPS and laptop heat; this is a separate real-use observation, not contradictory measurement under identical conditions. Profile actual game, not promise temperature drops.

`references/baseline/docs/design/ERA_CONTENT_ROADMAP.md`: only Era I exists; all later items planned. Existing standalone ROADMAP.md is historical v0.1.0; don't use it as current status. Current proposal revises progression boundary only with Founder request.

## Reference adaptation matrix
| Source | Adopt | Defer / reject |
|---|---|---|
| Automation Base.md | exposed ore deposits, burner/stone furnace pattern, boiler/steam power, water intake, pipe, pole, inserter, assembler as conceptual roles | copy exact recipes, capacities, art, game naming or electrical dependence before bootstrap |
| Gameplay.md | actual throughput, rate balance, upstream starvation, output backpressure, explain bottlenecks | assume fixed item rate independent of Entelechy shaft RPM |
| Space-Age.md | richer production families and later manufacturing quality | planets, combat, advanced belts, high-tier machines and recycling before prerequisites |
| Teluk-Pasang.md | bounded buffers, atomic transfers, conservation, stable simulation order, safe drain | tidal game scenario and fixed map |
| Existing Entelechy | native engineering, realistic world, hotbar, recipes, existing IDs, seven stages | unrelated project replacement |

Read full source documents in `references/automation/` as design input, not as instructions. Do not reproduce Factorio's exact recipes or protected assets. Source snapshots in this pack include Markdown only; current repository and code are authoritative, and conflict must be recorded.
