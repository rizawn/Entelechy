# Paths relative to tests/validation. Axiom reran native/build.cmd with 3/3 CTest passes per configuration (Debug and Release). logic/test_logic.c covers 26 cases without assert. Bridge wraps logic.h with C linkage. Forge reports 14 checks, total_true=14. gcc -std=c17 -Wall -Wextra -Werror logic/logic.c logic/demo.c produced seven gates and 26 rows.

Godot --headless --path assets/godot_asset_test -s res://tests/asset_check.gd passed 32/32 on rerun. Six meshes, four materials, 0.40 x 0.33 x 0.30 m, pivot, motion and collision verified. Atlas reports headless 5/5 and windowed Forward+ D3D12, Space and falling body confirmed in godot/probe_result.txt.

## Integrated candidate
Godot 4.7.2 --headless --path entelechy -s res://tests/run_tests.gd passed 78/78 in 4252 ms (build/final.log). Survival flow uses native DLL with two shafts, one gear pair, three ore over 1440 ticks and real partial state after reload. Unit tests still use mocks. Fixed prefix sampling to include gearbox output shaft.
Windowed -- --smoke produced ten captures (build/shots) and build/frames.log with 220 chunks built, 192 evicted, 28 retained. Native output -30 rpm, 6 Nm, 18.85 W. Windows EXE --quit-after 240 --verbose exited 0, Forward+ D3D12, working set 239177728 bytes at one menu sample. See build/windows.log. No full manual pass yet.

## Final internal acceptance | 2026-12-22
Atlas QA-W exercised the exported executable using Windows input and isolated data. New Survival seed 4242, gathering, crafting, construction, processing, first person, F5 and Continue worked. Atlas reports repeat processing after reload. Axiom checked the isolated application log (57 chunks, 6 buildings saved twice, resume, exit) and inventory (one crushed ore). See build/qa-win/shots/79_collected.png and 84_loaded.png.
Manual capture did not sample the moving shafts. Axiom extended the native survival flow in tests/test_flow.gd and ran the same headless command. 78/78 passed in 4470 ms. At 1/60 s crank, input shaft and sun rotated +6 degrees, ring and output shaft -3, rollers -3/+3. Output -30 rpm, 6 Nm and 6*pi W. See build/motion.log and the windowed inspector capture. Only test code changed after export.


## RC1 | 2026-12-22 (supersedes earlier status)
build/rc1 logs. Native Debug and Release CTest 3/3 each. Import, gameplay 102/102 (6858 ms), visual 100/100, native windowed smoke 75/75 and Release export exited 0. Headless runner includes isolated doubles. Smoke uses real native code and seeded inventory. Six layouts and 18 captures under shots/. No GUT or Debug export tested.

Directive 01 steps 1-5, 7-18, 21-23, 26-30 and 32 covered by Atlas Windows input and logs under qa-input (clean copy, seed 4242). Ore fed before turning. One crushed ore collected, second at 9M/72M progress saved. Continue restored the five buildings and hopper. Exit logged, interactive exit code unavailable. Steps 5-6, 19-20, 24-25 and 31 supplemented by canonical automated tests including signed pivots, release stop and native restart at -30 rpm, 6 Nm, 18.8496 W. No single human run of all 32 steps. Negative copy without DLL blocked Start twice including retry. Headless clean and missing both exited 0 so check diagnostics.
