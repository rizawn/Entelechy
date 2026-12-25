# Native tests | 0.5.0

C17 core and GDExtension, built with MSVC (CMake, Ninja), Debug and Release, run with ctest on 2026-12-24. All automatic.

| Program | What it holds | Checks | Debug | Release |
|---|---|---|---|---|
| `test_mechanics` | crusher | 5237 | pass | pass |
| `test_network` | shafts, and the new sources: motor on a line, river turbine | 160 | pass | pass |
| `test_plant` | water, steam, fire | 12 684 | pass | pass |
| `test_circuit` | circuits and electrical machines, new | 512 699 | pass | pass |
| `test_train` | trains, new | 3009 | pass | pass |
| `godot_import`, `godot_runtime` | the library loads in a clean project and answers every call | | pass | pass |

7 of 7 programs in each configuration. The library in the game (`entelechy/bin/mechanical_bridge.dll`) is byte for byte the Release library that was tested (MD5 `b6f692821d469ce668859fed635c575d`).

`test_plant` has eight checks fewer than in 0.4.0: they tested the old 48 V solver, which is gone. Its tasks are in `test_circuit`.

`test_circuit` compares hand-calculated circuits, and on random networks the sum of currents at every node and the balance of watts.

Not covered: no memory checker or sanitizer was run; no compiler but MSVC was tried; the solver was not compared with a professional circuit simulator.
