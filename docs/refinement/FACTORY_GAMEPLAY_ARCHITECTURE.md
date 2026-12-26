# How a factory works in 1.0.1

No system was replaced. What is new hangs on what was there.

| Part | Where | What it does |
|---|---|---|
| Ore fields | `world/fields.gd` | see [MINERAL_DEPOSIT_SYSTEM.md](MINERAL_DEPOSIT_SYSTEM.md) |
| Drills | `core/drills.gd`, `machines/drill_unit.gd` | one table for all fifteen: rate, depth, load, store; recipes are put together from it |
| Belts | `core/belts.gd`, `build/logistics.gd` | six speeds, 30 to 1200 a minute; a piece is a number and a place on its belt, no body; splitters and mergers take turns |
| Laying lines | `interaction/line_use.gd` | drag a belt, shaft or pipe: bend, direction, price, what is missing |
| What a machine says | `build/mech_sim.gd`, `plant_text.gd` | PROCESSING, WAITING FOR INPUT, WAITING FOR POWER, WAITING FOR FLUID, OUTPUT BLOCKED, INSUFFICIENT TORQUE, FAULT, and the name of what stands in its way |
| Ground | `world/earthworks.gd`, `core/sitework.gd` | one survey for charges and excavators: what stands above the target, what may not be touched |
| Concrete | `build/pouring.gd`, `build/concrete.gd` | hopper, pump, boom, wagon: out of a store into formwork in one step |
| Templates | `plans/starters*.gd`, `ui/starters_page.gd` | programs to begin with, tried on the same benches as the plans of the book |
| Planner, overlays, curves | `build/factory_stats.gd`, `ui/planner_tab.gd`, `build/state_overlay.gd`, `build/ore_overlay.gd` | read what the simulation knows; they change nothing |

**The first factory, step by step.** Drill on ore, on a shaft or on steam. Belt to a furnace. The furnace burns coal and gives metal and slag; a filter arm or splitter parts them. Crate at the end. No controller, no current. One stone furnace makes about 2.4 metal a minute, a steam drill feeds eight of them: the first thing that gets too narrow is the furnace, and the drill says so ("OUTPUT BLOCKED"). A second furnace behind a splitter doubles it. This line was built and run by script in a survival world, see [SURVIVAL_PLAYTEST_REPORT.md](SURVIVAL_PLAYTEST_REPORT.md).

**Order of a step.** Sixty times a second: what every source gives and every machine asks, the shafts in the native core, then the machines. Ten times a second: water, steam, air, current, controllers and robots; belts, arms and splitters. A piece leaves one place in the same step in which it is at the next.

**What costs time.** A machine that waits is asked rarely; a robot that waits plans no way; a controller goes round ten times a second, a large program slower. See [PERFORMANCE_COMPARISON.md](PERFORMANCE_COMPARISON.md).
