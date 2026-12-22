# Mechanical networks (v0.3.0)

**Authority.** `core/src/network.c` (C17, no Godot) owns speeds, torques, stalls and slip. `native/src/mechanical_bridge.cpp` exposes `net_build`, `net_step`, `source_curve` and the crusher step. `mech_network.gd` only translates placed machines into nodes and edges; `mech_sim.gd` feeds inputs (crank held, water speed, loads) and reads results. There is no second simulation in GDScript and the test double was deleted.

**Model.** SI units, fixed step 1/60 s, semi-implicit, no allocation, no global state in the core. The full description is the header of `core/include/genesis/network.h`.
- Rigid edges (shafts, gears) make sections with one speed. Clutches and belts are friction couplings with a torque limit (250 and 150 N·m); above it they slip.
- A network is a tree with one source. A loop or a second source stops that network only and says so.
- Branches of a junction share one speed. Each takes the torque its own loads ask for.
- Gears and gearbox lose 5 % per mesh, a belt 5 %. A gearbox (1:1, 1:2, 1:3, 1:4, 2:1, 4:1) shifts only below 0.6 rad/s, so it needs a clutch between itself and the source.
- Crank: 40 N·m at standstill, 75 rpm unloaded, 79 W at best. It never brakes.
- Waterwheel: `F = 0.7 rho A v (v - w R)`, R = 1.6 m, A = 0.45 m². v is the cube-root mean of v³ at three points across the wheel. Still water gives nothing.
- Topology is rebuilt only when machines, belts or controls change. Speeds and angles are carried over. Questions asked between a change and the next tick rebuild first (`MechSim.refresh`).

**Assumptions.** Shafts are stiff and never break. Bearings have constant dry friction. The river is not slowed by the wheel. No heat, wear or bending.

**Limits.** Core 4096 nodes; game 2048 machines. Measured frame cost: see `docs/reports/V030_REPORT.md`.

**Rivers.** Terrain recipe 3 = recipe 2 plus rivers 7.5 m wide at lake level with 20 m terraces, one in every 6 km, winding by about 700 m; the start is about 150 m west of one. `WorldGen.flow()` is a closed formula (about 1.2 to 2.1 m/s) and `water.gdshader` repeats it. Recipes 1 and 2 are frozen; their worlds have no rivers, and placing a waterwheel there explains why. Any further change to `height()` or `chunk_resources()` needs recipe 4.

**Saves.** Schema 2 adds machine controls, contents, belts, spin, structures, stage goals, statistics and the hotbar. A schema 1 file is migrated on load; the untouched original is kept as `world.json.v1-original`. Writing: temp file, verify, previous save to `.bak`, rename. Every value is type- and range-checked; a bad file is refused with a reason, never executed or guessed.
