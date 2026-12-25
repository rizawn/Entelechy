# Where 0.5.0 stands | 2026-12-25

- **State:** release built and tested by script, ERA III — RELEASE CANDIDATE. Branch `migration/windows-server`, local, not pushed, not tagged, not published.
- **Files:** `builds/windows/v0.5.0/`, not in git. Hashes in `V050_RELEASE_MANIFEST.md`.
- **Open by decision:** dams and pumped storage, steam locomotives, passenger cars, D-010. Nobody has played it. Vulkan was not tried on the RTX 5060.
- **Missing from the release folder:** the project's own `LICENSE.txt`. It is on the old PC only, in `builds/windows/v0.4.0`. It was not written anew, because its words are the Founder's.
- **Next version:** 0.6.0, branch `dev/v0.6.0-electronics`, plan and checkpoint in `docs/plans/era4/`.
- **Build again:** `scripts/server/build_native.ps1`, then the export preset "Windows Desktop". The texts beside the exe are in `C:\IzoLabs\EntelechyCache\staging\texts` and in the release folder.
- **Test again:** `scripts/server/run_tests.ps1` (31 suites side by side), then in a window, one at a time, `visual_check`, `smoke_run`, `founder_check`, `play_check`; `career_check`, `bridge_check A..H`, `era2_check <dir> 1 9`, `era3_check <dir> 1 9`; `scripts/server/exe_check.ps1 -Exe <exe> -World <save>`.
- **Worlds of the survival play:** `C:\IzoLabs\EntelechyCache\qa\chain\Roaming\Godot\app_userdata\Entelechy`, one file for each phase. `era3_phases\9.json` has 315 machines, batteries, boards and a train.
