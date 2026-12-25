# Where 0.6.0 stands | 2026-12-25

- **State:** release built and tested by script, ERA IV — RELEASE CANDIDATE. Branch `dev/v0.6.0-electronics`, local, not pushed, not tagged, not published.
- **Files:** `builds/windows/v0.6.0/`, not in git. Hashes in `V060_RELEASE_MANIFEST.md`.
- **Open by decision:** what is listed in `V060_KNOWN_ISSUES.md`, and D-010. Nobody has played it. Vulkan was not tried on the RTX 5060.
- **Missing from the release folder:** the project's own `LICENSE.txt`. It is on the old PC only, in `builds/windows/v0.4.0`.
- **Next version:** 0.7.0, plan in `docs/plans/era5/`.
- **Build again:** `scripts/server/build_native.ps1`, then the export preset "Windows Desktop".
- **Test again:** `scripts/server/run_tests.ps1`, then in a window, one at a time, `visual_check`, `smoke_run`, `founder_check`, `play_check`, `lab_check`; survival `era4_check <dir> 1 6` and `era4_control <dir> 7 9`; `scripts/server/exe_check.ps1 -Exe <exe> -World <era4_phases/9.json>`.
- **World of the survival play:** `C:\IzoLabs\EntelechyCache\qa\era4b\final_world_060.json`, 369 machines, 3 designs, 4 programs.
