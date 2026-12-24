# QA continuation checkpoint | 0.5.0 closed | 2026-12-25

- **State:** 0.5.0 tested, exported and closed as a release candidate. Not tagged, not pushed, not published.
- **Branch:** `migration/windows-server`. The next version is made on `dev/v0.6.0-electronics`.
- **Last results:** `docs/reports/V050_TEST_REPORT.md`, `docs/qa/FINAL_QA_CERTIFICATION.md`.
- **Open by decision:** D-010; dams and pumped storage; steam locomotives and passenger cars; no human play yet.
- **Never tried:** Vulkan on an NVIDIA card, AMD graphics, a person, 49 of the 95 placeable pieces of Era III in the survival world.
- **Test again:** see `docs/reports/V050_CONTINUATION_CHECKPOINT.md`. One suite alone: `scripts/server/run_tests.ps1 -Suite test_rail.gd`.
- **If something of 0.5.0 is changed:** run its suite, then all of them, then `era3_check` from the phase it belongs to, then `exe_check.ps1`.
