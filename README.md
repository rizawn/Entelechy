# Entelechy | Genesis Foundation

Windows build. The Godot project is entelechy/. Evidence is in docs/reports, plans in docs/design/ERA_CONTENT_ROADMAP.md.

## Build
1. `native\build.cmd [path to the Godot 4.7.2 console exe]` compiles the core and the bridge, runs the native tests in Debug and Release and copies `mechanical_bridge.dll` to `entelechy/bin/`. It builds in `%TEMP%\entelechy-build`.
2. Before the first import create `entelechy/.godot/extension_list.cfg` containing `res://mechanical_bridge.gdextension` (ASCII).
3. From the repository root, with the Godot console:
   - `--headless --path entelechy --import`
   - `--headless --path entelechy -s res://tests/run_tests.gd`, then the same with `visual_check.gd`
   - `--headless --path entelechy --export-release "Windows Desktop" ../builds/windows/v<version>/Entelechy.exe` (create the folder first)

## 1.0.2 | 2026-12-27
Performance and stability, measured on Intel Iris Xe. See CHANGELOG.md, docs/releases/v1.0.2.md and docs/performance/FINAL_RELEASE_REPORT.md.
Measuring: `perf.gd` (real window, any size), `prof.gd` (cost of a tick, checksum of a world).

## 1.0.1 | 2026-12-26
Factory refinement: ore fields, fifteen drills, fast belts, levelling, concrete by machine, programs to begin with, new menus. See CHANGELOG.md, docs/releases/v1.0.1.md and docs/refinement/README.md, which leads to all evidence. The versions between 0.5.0 and 1.0.1 are in CHANGELOG.md.
Extra checks: `factory_check.gd -- <folder> <first> <last>` after `era2_check.gd` 7 (survival, 1 to 4), `era6_check.gd` after `era5_control.gd` (survival, 1 to 6), `starters_check.gd`, `editors_check.gd`, `planner_check.gd`, `modes_check.gd` (real window), `migration_check.gd -- <folder of saves>`, `bench.gd -- factory`.

## 0.5.0 | 2026-12-24
Era III, the Electrical Revolution. See docs/releases/v0.5.0.md, docs/gitbook, docs/engineering/ERA_III_ARCHITECTURE.md, docs/reports/V050_RELEASE_REPORT.md.
Extra checks: `era3_check.gd -- <folder> <first> <last phase>` after `era2_check.gd` (survival, real window, 1 to 9), `bench.gd -- era3`.

## 0.4.0 | 2026-12-24
Era II, the Industrial Revolution. See docs/releases/v0.4.0.md, docs/gitbook, docs/engineering/ERA_II_ARCHITECTURE.md, docs/reports/V040_RELEASE_REPORT.md, docs/qa/FINAL_QA_CERTIFICATION.md.
Extra checks: `era2_check.gd -- <folder> <first> <last phase>` after `bridge_check.gd` (survival, real window, 1 to 9), `gitbook.gd` (headless, writes the reference pages and catalogues), `audit_report.gd` (headless, writes docs/qa from the results of the test runs), `bench.gd -- era2`.

## 0.3.6 | 2026-12-23
Era 1.5 Steambridge: patches in the ground, water, fire, steam, a little current, handwork at the bench, inserters and a steam assembler, plans, upper floors for machines. See docs/releases/v0.3.6.md, docs/architecture/STEAMBRIDGE.md, docs/reports/V036_REPORT.md.
Extra check: `bridge_check.gd -- <folder> [A..H] [A..H]` after `career_check.gd` (survival, phase by phase; works headless without pictures), `bench.gd -- steam`.

## 0.3.5 | 2026-12-23
Project Renaissance: slot inventory, workbench and recipe book, 98 items, storeys with stairs and ramps, assembler, routing, diagnostics, planner, several worlds, world map. See docs/releases/v0.3.5.md, docs/design/PROJECT_RENAISSANCE.md, docs/architecture/ITEMS_AND_PRODUCTION.md.
Extra checks: `founder_check.gd -- <folder>` (real window, real clicks) and `catalog.gd` (headless, rewrites the content catalogue).

## 0.3.0 | 2026-12-23
Mechanical industry: rivers, waterwheel, transmission, sawmill, automatic transport, workshop kit, stages. See docs/releases/v0.3.0.md, docs/design/MECHANICAL_INDUSTRY.md, docs/architecture/MECHANICAL_NETWORKS.md.
Checks in a real window (do not touch the mouse meanwhile): `play_check.gd -- <folder>`, `career_check.gd -- <folder>` and again with `reload`, `bench.gd -- world` or `industry`.

## 0.2.0 | 2026-12-23
Photographic terrain, vegetation, rocks and sky, rebuilt machines, gloved first-person hands with tools, event-driven sound, graphics presets, zoom from a bolt to the horizon. See docs/releases/v0.2.0.md.
Extra check (real window, injected keys and mouse, about a minute): `--path entelechy -s res://tests/play_check.gd -- <absolute shots folder>`. Do not move the mouse while it runs.
Export with the normal APPDATA; an isolated one hides the export templates.
Assets are rebuilt with the scripts in entelechy/visuals/source. Sources and licences are in entelechy/visuals/PROVENANCE.json.


## RC1 | 2026-12-22 (historical: 0.1.0 only, keys and steps have changed)
Entelechy 0.1.0 | Genesis Foundation | Windows x64 | Internal release candidate
Extract everything together. Start Entelechy.exe with mechanical_bridge.dll beside it. Game data is embedded. One save slot. Back up existing progress before saving another world.
New Game > Survival > 4242. Click trees, rocks and ore. I opens crafting. Make one crank, two shafts, one gear pair and one crusher. B enters construction. Place 1,2,3,2,5 in adjacent cells along +X facing +X. R rotates, X removes. Leave build mode. Click crusher to feed ore. Hold left mouse on crank for about eight seconds per ore. Release and click crusher to collect.
WASD pans, Q/E rotates, wheel zooms, Tab changes view. F5 saves. Esc pauses. Return to menu and Continue. See Controls for details.
Build with MSVC x64, Kitware CMake via native/build.cmd, matching 4.7.2 templates and LFS assets. Create bin before copying. For isolated QA set APPDATA and LOCALAPPDATA to fresh test folders, repeat run_tests command with visual_check.gd, then run Godot --path entelechy --print-fps -- --smoke --shots=<absolute-folder>. Restore environment before export. Compare packaged DLL hash to Release output.
