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
