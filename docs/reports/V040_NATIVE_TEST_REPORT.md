# Native tests | 0.4.0

`native\build.cmd` builds the C17 core and the GDExtension with MSVC, Debug and Release, and runs ctest. Run on 2026-12-24; all automatic.

| Program | What it holds | Checks | Debug | Release |
|---|---|---|---|---|
| `test_mechanics` | crusher: progress, stall, same result every time, refused input | 5237 | pass | pass |
| `test_network` | shafts: steady state, friction, gears, reflected inertia, flywheel, shared load, clutch, brake, water wheel, sources that add, topology, momentum when nets join, refused input, long run | 146 | pass | pass |
| `test_plant` | siphon, levels and pump, shared steam, boiler, scale of big vessels, fire, current | 12 692 | pass | pass |
| `godot_import`, `godot_runtime` | the library loads in a clean Godot project and every call answers | 55 | pass | pass |

5 of 5 programs in each configuration. The library in the game (`entelechy/bin/mechanical_bridge.dll`) is byte for byte the Release library that was tested (MD5 `f3fa6b496d1537a1ca2a6ce9d8ea0d0a`).

New in 0.4.0: three sources (industrial engine, turbine, industrial motor), and a scale for boilers and fires (`test_scale`).

Not covered: a memory checker or sanitizer was not run; compilers other than MSVC were not tried.
