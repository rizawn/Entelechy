# Changelog of 0.7.0

The list for players is the entry of 0.7.0 in [CHANGELOG.md](../../CHANGELOG.md). Below is what a developer has to know.

## Core and bridge

- Not one line changed in `core` and `native`. The library is the one of 0.6.0.

## Game

- **One truth, the sheet.** `sheet.gd` is the drawing, `sheet_flat.gd` opens all modules and gives one list of parts. Solver, board, breadboard and bill of materials take that list (`docs/engineering/HIERARCHICAL_CIRCUIT_MODULES.md`).
- **Blueprints are data.** `blueprints_logic.gd` and `blueprints_control.gd` hold text, read by `blueprint_book.gd` and `sheet_text.gd`. Nothing in the game asks whether a circuit is an official one.
- **Tests of a circuit** (`sheet_bench.gd`) run on the solver that also runs the board in the world. The language of the tests knows inputs, waits and expectations, nothing else.
- **Designs** get the kind `sheet` with revisions (`sheet_designs.gd`). A board remembers drawing, revision and fingerprint.
- **In the world:** `el_gadgets.gd` (interface, reader, gate, panel, tower, terminal), `el_rack.gd`, `orders.gd` (assembler and feeder). A new type `GADGET` in `circuit_net.gd`.
- Content is merged like the eras before: `era_five.gd`, `era_five_items.gd`, `era_five_recipes.gd`, `era_five_goals.gd`. Stages 36 to 42.
- Screens: `desk_page`, `sheet_page` with canvas, edit and gate, `designs_page`, `logic_page`, `test_page`, `trace_canvas`, `device_page`, `order_box`.

## Saves

- Format 8. New: drawings with revisions, racks, orders, and devices that read and hold. `SaveManager` converts 1 to 7 and keeps the original.
- 0.6.0 refuses worlds of 0.7.0. No id of an older version was changed or removed.

## Tests and tools

- Nine new suites, `test_era5_*` and `test_logic_table`, and `sheet_test.gd` for the tests of the blueprints themselves.
- `blueprint_audit.gd` writes the certificate of every blueprint; `audit_report.gd` counts Era V.
- Survival play: `era5_check.gd`, `era5_control.gd`, `era5_kit.gd`.

## Repaired

D-036, see `docs/qa/DEFECT_LEDGER.md`. D-026 to D-028, D-030, D-032 and D-033 were found while this version was written and were repaired in 0.6.0 already.
