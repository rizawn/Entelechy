# Logistics

| Question | Evidence | Result |
|---|---|---|
| Belt docks to every machine and lets go, 4 directions | 33 kinds, `test_belts_dock_and_let_go_at_every_machine` | PASS |
| Every corner | `test_belts_carry_around_every_corner` | PASS |
| Conveyor against industrial conveyor, 40 s | 59 and 171 pieces | PASS |
| Arms: right place, wait for need, save with a piece in the hand | 12 saves, 6 of them with a piece in the arm | PASS |
| Bulk inserter moves three and keeps them | `test_bulk_inserter_moves_three_and_keeps_them` | PASS |
| Silo one kind, crates by size | `test_silo_holds_one_item`, `test_every_store_holds_what_it_says` | PASS |
| Pieces counted after each of 2800 random steps | none lost, none made | PASS |
| Concentrate to steel with arms alone, fires included | 24 of 24 ingots in 15 minutes, `test_metal_line_works_by_itself` (D-013) | PASS |
| Railway | not in this version | DEFERRED |
