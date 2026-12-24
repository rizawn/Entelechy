# QA continuation checkpoint | 0.5.0 | 2026-12-24

- **State:** code of 0.5.0 finished, all automatic tests passed on Windows. Not exported, not tagged, not published. Not RELEASE VERIFIED.
- **Branch:** `dev/v0.5.0-electrical`. The reports, the corrected book and this page were written on `claude/ecstatic-galileo-f0ug7c`, which starts from its commit `90236b8`. No game code was changed there.
- **Last results, Windows:** 323 of 323 in `run_tests.gd` (31 suites), 915 of 915 scene checks (visual 695, smoke 76, play 41, founder 59, career 44), 576 of 576 ids, native 7 of 7 in Debug and Release, 8 older saves, Era III play phases 1 to 9.
- **Last results, Linux without a window:** native 7 of 7 in Debug and Release, address and undefined behaviour checks clean, 323 of 323 in `run_tests.gd`. This does not replace Windows.
- **Open for the release, in this order, on the Windows PC:**
  1. Benchmark of the electrical works and the ten-minute run with the engines in steam. The result replaces the marker `ERA3_BENCH` in `docs/reports/V050_PERFORMANCE_REPORT.md`. Measure the played world on High again.
  2. All tests once more.
  3. Export, then steps 81 to 88 of the survival acceptance with the exe. Replace the markers `REST` and `SUM` in `docs/reports/V050_SURVIVAL_ACCEPTANCE.md`.
  4. `V050_RELEASE_REPORT.md`, `V050_RELEASE_MANIFEST.md`, `V050_CONTINUATION_CHECKPOINT.md`, and `docs/qa/FINAL_QA_CERTIFICATION.md`, which still speaks of 0.4.0.
- **Open by decision:** D-010; dams and pumped storage; steam locomotives and passenger cars; no human play yet.
- **Test again:** `godot --headless --path entelechy -s res://tests/run_tests.gd`, one suite with `-- --filter=test_rail.gd` (the bare file name: with `res://` in the filter the run hangs); scene scripts `visual_check`, `smoke_run`, `founder_check`, `play_check`, `career_check`; then `era3_check <folder> <first phase> <last phase>`. Reports: `audit_report.gd`, `gitbook.gd`, `catalog.gd`.
- **Not in git:** `build/` (logs, saves of every phase), `builds/`.
- **Never tried:** another PC with a window, integrated graphics, a person, 49 of the 95 placeable pieces of Era III in the survival world (list in `docs/reports/V050_FULL_ITEM_AUDIT.md`).
- **If something is changed:** run its suite, then all of them, then `era3_check` from the phase it belongs to.
