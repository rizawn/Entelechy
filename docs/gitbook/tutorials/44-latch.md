# A latch

It remembers one yes or no.

1. New drawing: inputs `SET`, `RESET`, outputs `Q`, `Q_BAR`.
2. A NOT for each input. Two NANDs, each with the output of the other at its second input.
3. No table is possible, it remembers. "New steps": `RESET=1 RESET=0 Q?0 SET=1 Q?1 SET=0 Q?1 RESET=1 Q?0`
4. Run it. After `SET=0` Q is still 1: that is the memory.

**Try it by hand.** Press "Switch it off and on" while Q is 1. It has forgotten, and it may come up either way. Whoever needs it to start at a known side gives a RESET first.

**In the works:** start and stop keys. A short press on START keeps the machine running, STOP ends it. The same as [BP-011](../blueprints/core/bp-011-set-reset-latch.md).
