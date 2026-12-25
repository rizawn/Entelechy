# Era V (v0.7.0) checkpoint

The full request is in `DIRECTIVE.md` (300 sections), its place among the later versions in `docs/plans/genesis`.

| | |
|---|---|
| State | 2026-12-25: built, 30 of 30 blueprints. **Built, not tested for release**: the Founder asked on that day to build up to 1.0.0 first and to review and debug everything together afterwards on the main PC |
| Branch | `dev/v0.7.0-materials-circuits`, worktree `C:/IzoLabs/EntelechyCache/work/era5` |
| Parent | 0.6.0 as released, `e3fc312` on `dev/v0.6.0-electronics`, merged in `b24ad4d` |
| Checked | compiles; the thirty blueprints on the solver; suites test_era3_works, test_era5_rules, test_era4_together after the merge |
| Full run of the suites | stopped on request: 420 lines passed, 1 failed (the purpose list did not know what boards are made of; corrected, not run again) |
| Survival play | phases 1 to 3 of 9 passed on commit `5982d12`, stopped in phase 4 on request |
| Open defects | D-010, accepted |

## NOT RUN, left for the review on the main PC

1. A full run of the suites; `blueprint_audit.gd`; `audit_report.gd` for all ids.
2. Survival phases 4 to 9, checks in a window, benchmarks, moving a save from 0.6.0.
3. Export, start of the exe, manifest, reports with gates G0 to G12.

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
