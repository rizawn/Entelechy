# Sorting by kind

Blueprint: [BP-029](../blueprints/core/bp-029-sorter-control.md).

**Build:** crate, arm, two electric conveyors, **route gate**. A crate to its left and one ahead. An **item reader** against the gate.

At the reader choose coal as class 1 and gravel as class 2.

| From | To |
|---|---|
| Reader VALID, CLASS0, CLASS1 | 1, 2, 3 |
| Gate READY1, READY2 | 4, 5 |
| KEY1 | 7 (ENABLE) |
| 8, 9 | gate ROUTE0, ROUTE1 |
| 11 (BLOCKED) | LAMP1 |

**Run it.** Both kinds mixed into the first crate, KEY1. Coal goes left, gravel ahead.

**Full crate.** Its READY goes low, the piece waits in the gate, BLOCKED lights up. When there is room it goes on, and nothing gets into the wrong crate meanwhile.

**Everything else** goes the way the setting says: to 1, 2, 3 or nowhere.
