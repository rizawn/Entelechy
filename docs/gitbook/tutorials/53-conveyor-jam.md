# Finding a jam on a belt

Blueprint: [BP-028](../blueprints/core/bp-028-jam-detector.md).

**Build:** crate, electric arm, four electric conveyors, crate. An **item reader** against the third belt. A **machine interface** against the first.

| From | To |
|---|---|
| Reader VALID | 1 (ITEM_PRESENT) |
| Reader MOVE | 2 (ITEM_MOVE) |
| KEY1 | 3 (CONVEYOR_ENABLE) |
| Reader SPACE | 4 (DESTINATION_READY) |
| 5 (JAM_WARNING) | LAMP1 |
| 6 (UPSTREAM_STOP) | STOP of the interface |
| 7 (READY) | ENABLE of the interface |

+ and - of the housing go to reader, interface and panel.

**Run it**

1. KEY1. Pieces run from crate to crate.
2. Make a jam: a second interface at the third belt, set to "Off" while a piece lies on it. After 5 seconds the lamp lights up and the first belt stands.
3. Set it back to "By hand". The piece moves, the lamp goes out, the line goes on by itself.
4. Let the last crate get full. That is **not** a jam: SPACE is low, nothing is reported, the belt behind is only held.
