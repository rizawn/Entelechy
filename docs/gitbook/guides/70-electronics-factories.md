# Electronics factories

**Status: available**, from stage 42.

**Boards that build boards**

1. A crate or shelf with components.
2. An arm from it into a **component feeder** that touches the industrial electronics assembler.
3. The assembler with an order in it.
4. An arm from its other end to a shelf.

Nothing has to be handed over as long as the crate is filled. In the play this chapter was tried with, 22 boards came out of such a line by order.

**Hold it with a board.** A machine interface at the assembler and a batch control stop it after so many pieces, though it has material for more: [BP-030](../blueprints/core/bp-030-batch-control.md).

**Sort.** Reader, sorter control and route gate send three kinds three ways: [BP-029](../blueprints/core/bp-029-sorter-control.md).

**Watch the belts.** A jam detector stops what comes behind when a piece lies still, and knows a full crate from a jam: [BP-028](../blueprints/core/bp-028-jam-detector.md).

**A second one of the same.** Mark a station that works and draw a plan of it. The plan remembers cables, settings and which board belongs into the housing, and puts that board in when it is in your bag.

**Plan it.** The planner of the works counts blanks, solder and components for so many boards a minute.
