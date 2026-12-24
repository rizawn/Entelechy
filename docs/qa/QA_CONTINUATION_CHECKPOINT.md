# QA continuation checkpoint | 0.4.0 | 2026-12-24

- **State:** release built, RELEASE CANDIDATE. Branch `dev/v0.4.0-industrial`, local, not pushed, not published.
- **Open by decision:** railway (goes into 0.5.0), D-010, no human play yet.
- **Next version:** `dev/v0.5.0-electrical`, worktree `build/v050`, plan in `docs/plans/era3/`.
- **Test again:** `godot --headless --path entelechy -s res://tests/run_tests.gd`; scene scripts `visual_check`, `smoke_run`, `founder_check`, `play_check`, `career_check`; then `bridge_check A..H` and `era2_check <dir> 1 9`. Reports: `audit_report.gd`, `gitbook.gd`, `catalog.gd`.
- **Not in git:** `build/` (logs, saves of every phase in `build/v035/userdata_a/.../era2_phases`), `builds/`.
- **Files of the Founder left alone:** `docs_latest.zip`, `docs/plans/steambridge/references/`.
- **Last results:** 259 of 259 in `run_tests.gd`, 790 of 790 scene checks, 408 of 408 ids, Era II play phases 1 to 9.
- **Never tried:** another PC, an integrated graphics card, a person, 25 of the 62 new machines in the survival world (list in `docs/reports/V040_SURVIVAL_ACCEPTANCE.md`).
- **If something is changed:** run its suite, then all of them, then `era2_check` from the phase it belongs to.
