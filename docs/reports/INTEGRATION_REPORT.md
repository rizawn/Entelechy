# Integration inventory | Directive 01 | 2026-12-22
Canonical entry: entelechy/project.godot -> scenes/main.tscn. No autoload. Forward+, D3D12, Jolt at 60 Hz. Git main has zero commits, no remote and one worktree. Preserve original inputs under build/continuation/baseline. Compare isolated changes against this snapshot before merging.
| Component and owner | Classification at recovery | Dependencies and evidence | Action and acceptance |
|---|---|---|---|
| Axiom Windows builds/windows/v0.1.0 | COMPLETE AND VERIFIED for previous local prototype | EXE plus DLL, build/qa-win seed 4242 input run | Export revised code, repeat in clean directory with notices |
| Forge core/src/mechanics.c | COMPLETE AND VERIFIED for prior contract | C17, tests/unit/test_mechanics.c | Check limits and repeat Debug/Release |
| Forge native/src/mechanical_bridge.cpp | PARTIALLY IMPLEMENTED | raw Godot ABI, native/godot/scripts/probe.gd | Reproduce clean import with and without list and verify lifecycle |
| Atlas entelechy/scripts/build | INTEGRATION REQUIRED | Real sample and crusher_step in test_flow, no validate_network in gameplay | Enforce native topology, reject invalid chains, preserve output |
| Atlas scripts/core, camera, world, interaction | PARTIALLY IMPLEMENTED | test_save, test_streaming, test_flow, input QA | Restore camera, verify boundaries, corruption and no duplication |
| Prism entelechy/visuals | COMPLETE AND VERIFIED for prior model motion | visual_check and build/motion.log, native tick | Retest signed motion and capture active crusher |
| Prism scripts/ui | PARTIALLY IMPLEMENTED | World and interaction both forward messages | One toast, correct exit label, readable layouts |
| Oracle license and ABI review | IMPLEMENTED BUT UNVERIFIED for distribution | visuals/PROVENANCE.json | Check notices and upstream compatibility before packaging |
| build/atlas/game and build/prism/game | OBSOLETE as integration sources | Pre-integration snapshots | Keep untouched. Use canonical code only |
| build/native | COMPLETE AND VERIFIED for previous build | CMakeLists.txt and MSVC | Rebuild from source |
| GUT, Terrain3D, optional connectors | OPTIONAL | Custom runner 78/78 in build/motion.log | Retain working runner, check GUT availability |


## RC1 | 2026-12-22 (supersedes earlier status)
Axiom integrated 23 changed scripts after baseline comparison. Atlas gameplay and Prism UI, visuals and tests now verified in entelechy/. Forge native unchanged. Release DLL hash matches the compiled binary. No tests or substitute provider assets in export log. High risks addressed by native Start guard, network validation and output cap. Oracle reviewed provenance. Godot LICENSE and COPYRIGHT included from godotengine/godot tag 4.7.2-stable. See TEST_REPORT and README.
