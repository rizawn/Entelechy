# Entelechy | Genesis Foundation

Windows development build in progress. Existing Godot root is entelechy/. Run tests\validation\native\build.cmd from the repository on this machine for the isolated MSVC probe. Check GODOT and tool paths in the script on other machines. See docs/ROADMAP.md for acceptance and docs/reports for evidence.

## Candidate build
Run native\build.cmd with Godot console path. Copy build/native/godot/Release/bin/mechanical_bridge.dll to entelechy/bin/. Before first import create entelechy/.godot/extension_list.cfg containing res://mechanical_bridge.gdextension (ASCII). Create builds/windows/v0.2.0 then run the Godot 4.7.2 console from repository root with each argument set:
- --headless --path entelechy --import
- --headless --path entelechy -s res://tests/run_tests.gd
- --headless --path entelechy --export-release "Windows Desktop" ../builds/windows/v0.2.0/Entelechy.exe

Keep the DLL beside the EXE. WASD pan, Q/E rotate, Tab inspect, I craft, 1 2 3 2 5 place aligned crank, shafts, gearbox and crusher. Feed crusher, hold F on crank for eight seconds per ore, collect at crusher. F5 saves.


## 0.2.0 | 2026-12-23
Photographic terrain, vegetation, rocks and sky, rebuilt machines, gloved first-person hands with tools, event-driven sound, graphics presets, zoom from a bolt to the horizon. See docs/releases/v0.2.0.md.
Extra check (real window, injected keys and mouse, about a minute): `--path entelechy -s res://tests/play_check.gd -- <absolute shots folder>`. Do not move the mouse while it runs.
Export with the normal APPDATA; an isolated one hides the export templates.
Assets are rebuilt with the scripts in entelechy/visuals/source. Sources and licences are in entelechy/visuals/PROVENANCE.json.


## RC1 | 2026-12-22 (supersedes earlier status)
Entelechy 0.1.0 | Genesis Foundation | Windows x64 | Internal release candidate
Extract everything together. Start Entelechy.exe with mechanical_bridge.dll beside it. Game data is embedded. One save slot. Back up existing progress before saving another world.
New Game > Survival > 4242. Click trees, rocks and ore. I opens crafting. Make one crank, two shafts, one gear pair and one crusher. B enters construction. Place 1,2,3,2,5 in adjacent cells along +X facing +X. R rotates, X removes. Leave build mode. Click crusher to feed ore. Hold left mouse on crank for about eight seconds per ore. Release and click crusher to collect.
WASD pans, Q/E rotates, wheel zooms, Tab changes view. F5 saves. Esc pauses. Return to menu and Continue. See Controls for details.
Build with MSVC x64, Kitware CMake via native/build.cmd, matching 4.7.2 templates and LFS assets. Create bin before copying. For isolated QA set APPDATA and LOCALAPPDATA to fresh test folders, repeat run_tests command with visual_check.gd, then run Godot --path entelechy --print-fps -- --smoke --shots=<absolute-folder>. Restore environment before export. Compare packaged DLL hash to Release output.
