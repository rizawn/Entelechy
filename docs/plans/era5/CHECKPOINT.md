# Stopped by the Founder, 2026-12-25 12:08

Tests on this PC are stopped; the Founder wants them on the main PC and gives the next task personally. Do not start suites or the survival play here unasked.

- 0.6.0: test_era4_together.gd (8 of 8) is new in both trees. The full run with it (tests/20261225-120446) was stopped after 22 suites, all passed. The audit script no longer counts designs and the practice board, and counts breadboards to Era IV; its tables are NOT regenerated yet. The scratch script that writes V060_FULL_ITEM_AUDIT.md needs 768 of 768.
- 0.7.0: the survival play was stopped in phase 1 at 11110 s of machine time, 15 checks passed, none failed. It has to begin again with phase 1.
- Report: docs/LAPORAN_2026-12-25.md in the main tree.

---

# Where to go on, 2026-12-25 12:00

This block is newer than the text below it.

**0.6.0, main tree, branch dev/v0.6.0-electronics, nothing committed since dccabfe.** Measured and filled in: performance (ten minutes, solver), tank model repaired (D-035), pictures taken again, visual_check 771 of 771. Left, in this order:
1. Read the last run of all suites, `C:/IzoLabs/EntelechyCache/tests/20261225-114532`. Fill SUITES, TESTS, EXE, EXE_ROW, EXE_RESULT, AUDIT_PLAYED in the V060 reports.
2. `audit_report.gd` with that folder and `qa/era4b/final_world_060.json`; write V060_FULL_ITEM_AUDIT.md.
3. Commit, export to builds/windows/v0.6.0, `exe_check.ps1`, V060_RELEASE_MANIFEST.md, last commit.

**0.7.0, this worktree, detached at f7c6f80, nothing committed.** New today: test_era5_book.gd (all thirty blueprints made, housed, saved: 6 of 6), test_era5_rules.gd (6 of 6), blueprint_audit.gd (compiles, not run yet), ten V070 reports, ERA_V_BALANCING.md. Repaired: a design file with a module missing took another design of the same number (sheet_designs.gd `take`); goes into the ledger as D-036 after the merge. Not run since these changes: all suites of this tree, `sheet_test.gd -- all`.
The real survival play runs on a copy, `staging/full5`, logs in `qa/era5/p1.txt` to `p9.txt`.
Left: materials, gameplay, survival, save, performance, item, test and release reports; full suites; export; exe test.

**0.7.5:** not begun. Its backlog is V075_BLUEPRINT_EXPANSION_BACKLOG.md.

---

# Era V (v0.7.0) plan and checkpoint

The full request is in `DIRECTIVE.md` (300 sections, received 2026-12-25). **No code of Era V exists, and none may be written yet.** Section 004 asks for a verified 0.6.0 first, and 0.6.0 has not been begun: it waits for 0.5.0.

| | |
|---|---|
| Order | 0.5.0 released, then Era IV (`docs/plans/era4`), then Era V |
| Branch | `dev/v0.7.0-materials-circuits`, not made. It is cut from the verified 0.6.0 |
| Parent commit | open |
| Stage | before stage 0 |
| Blueprints | 0 of 30 |
| Last verified build and tests | `docs/migration/MIGRATION_CHECKPOINT.md` |

## What it means for Era IV

Era V builds on parts that Era IV has to make. These choices should be made once, in Era IV, so that nothing has to be written twice.

| Era V asks for | So in Era IV |
|---|---|
| One representation of a circuit for breadboard, schematic and PCB (058) | One netlist: parts with definition, parameters and named pins, nets, outside ports. The boards of 0.5.0 (`board.gd`) store posts by number and get a converter |
| Pins that survive turning and moving (059) | Pins have names, never only positions |
| Revisions and a fingerprint (056, 061) | A design is a record of its own; a physical board points to its fingerprint and does not carry a copy |
| Modules with one description and many states (216) | The solvers in C take a shared description and a separate state for each board |
| NAND out of transistors (039) | `analog.c` needs a transistor that is computed, not a switch that is looked up |
| Boards made as jobs, not as recipes (097) | PCB machines of Era IV take a design as their order from the start |
| No blueprint that is really a script (143) | Reference circuits are data in the same format as the player's |

## Next

Nothing here until 0.6.0 is verified.
