# Era V (v0.7.0) checkpoint

The full request is in `DIRECTIVE.md` (300 sections), its place among the later versions in `docs/plans/genesis`.

| | |
|---|---|
| State | 2026-12-25 13:45: built, 30 of 30 blueprints. Being tested for release |
| Branch | `dev/v0.7.0-materials-circuits`, worktree `C:/IzoLabs/EntelechyCache/work/era5` |
| Parent | 0.6.0 as released, `e3fc312` on `dev/v0.6.0-electronics`, merged in `b24ad4d` |
| Survival play | phases 1 to 3 of 9 passed, 4 at work. It runs on a copy, `staging/full5`, made of `5982d12`; logs `C:/IzoLabs/EntelechyCache/qa/era5/p1.txt` to `p9.txt`. That copy has not got D-037 |
| Full run of the suites | begun 13:36 after the merge |
| Open defects | D-010, accepted |

## Left for the release

1. Read the full run; `sheet_test.gd` for all thirty blueprints; `blueprint_audit.gd` for their certificate; `audit_report.gd` for all ids.
2. Survival phases 4 to 9. Then `V070_SURVIVAL_ACCEPTANCE.md`, `V070_FACTORY_GAMEPLAY_REVIEW.md`, `V070_FULL_ITEM_AUDIT.md`.
3. Checks in a window: models, desk, first minutes, play. Pictures. Benchmarks: `V070_PERFORMANCE_REPORT.md`.
4. `V070_SAVE_MIGRATION_REPORT.md`, `V070_TEST_REPORT.md`, `V070_RELEASE_REPORT.md` with gates G0 to G12. Player's book.
5. Export to `builds/windows/v0.7.0`, `exe_check.ps1` in a world with materials and in one with electronics, manifest, last commit.

Then 0.7.5, `docs/plans/genesis/V075_PLAN.md`. Nothing of it before 0.7.0 is closed.

## Choices made in Era IV for Era V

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
