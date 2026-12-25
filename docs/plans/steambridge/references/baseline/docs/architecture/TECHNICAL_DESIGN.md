# ADR 001 | Keep entelechy/ to preserve existing project settings. Stream deterministic grid chunks and persist edits separately. Defer Terrain3D to avoid finite region constraints.

ADR 002 | C17 owns fixed-step mechanics. C++ exposes MechanicalBridge.sample(shafts:int, gears:int, load:float, driven:bool) -> PackedFloat64Array [signed rpm, torque Nm, power W]. Invalid input returns empty. Gameplay validates contiguous oriented chains and supplies counts. Native code owns ratio, resistance and direction. One gear pair halves speed and reverses direction. UI reads snapshots only.

Coding standards | Typed GDScript, explicit C ownership and C linkage, strict compiler warnings. Validate save data before applying it. Keep generated files out of source.


## RC1 | 2026-12-22 (supersedes earlier status)
Native validate_network checks ordered nodes after spatial checks. One gearbox maps to two gears. A brake counts as a shaft adding 4 Nm to the 6 Nm crusher load at output regardless of location. No inertia. 60 Hz integer progress, 72M units per ore. Idle zero rpm is skipped in gameplay. Raw API assumes Windows x64, 8-byte handles, 16-byte packed arrays, static names and no hot reload. Retain import workaround for likely Godot issue #111645. No runtime cache requirement. Oracle identified godot-cpp 10.0.1-stable API 4.7 and GUT v9.7.1 as deferred options.


## 0.2.0 | 2026-12-23
World recipes | Saves carry world_version. A save without it is recipe 1 and keeps the 0.1.0 terrain and resource ids for good; nothing upgrades it. New worlds use recipe 2 (WorldGen.VERSION): recipe 1 plus _relief() mountains, basins and lakes. After 0.2.0 ships, any change to height() or chunk_resources() needs recipe 3.
Distance | Chunks are 32 m at 1 m resolution. FarTerrain adds up to six levels of 128 m to 131 km tiles, each four times coarser. A shader mask cuts a tile where a finer one is loaded, and edge skirts end exactly on the coarser neighbour's surface, so levels meet without holes.
First person | Interaction.acted fires only for accepted actions. Viewmodel animates it and emits impact at contact; Soundscape and the world reaction listen to that. Neither changes game state.
Limits | Positions are 32-bit floats. Detail is sound near the origin and visibly coarse by 2,000 km; there is no origin shifting.
