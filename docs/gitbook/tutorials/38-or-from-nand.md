# OR from NAND

1. New drawing "My or": inputs `A`, `B`, output `Y`.
2. A NOT for each input, both into a NAND.
3. Table: `Y = A | B`. Close it.

**Why it works.** NAND says 1 as soon as one input is 0. With both turned over: as soon as one of them is 1.

**In the works:** either of two alarms sounds the horn. The same as [BP-004](../blueprints/core/bp-004-or.md).
