# Era V: Advanced Materials and Circuit Design

**Status: available**, stages 36 to 44. It opens when the last stage of Era IV is done.

Era IV gave you circuits. Era V lets you design them: on a desk instead of a breadboard, tested before a single part is spent, kept as revisions, used inside each other, and made by the dozen by a machine that takes orders.

| Stage | Subject | Goals | Read |
|---|---|---|---|
| 36 Materials engineering | polymers, resins, glass cloth, foil, solder without lead, boards of five kinds | 12 pellets, 6 cloth, 12 foil, 6 solder, 4 clad boards of a new kind | [Materials](../guides/56-advanced-industrial-materials.md), [Polymers](../guides/57-polymer-engineering.md) |
| 37 Logic from one gate | the design desk, NAND and what grows out of it | a desk; prove NAND, NOT, AND, OR, XOR | [NAND](../guides/59-nand-logic-fundamentals.md), [Boolean logic](../guides/60-boolean-logic.md) |
| 38 Circuit design | drawings, tests, revisions, modules | a drawing of your own, 3 closed revisions, a module used and proved, a half adder | [Circuit design](../guides/62-circuit-design-at-the-desk.md), [Modules](../guides/63-module-design.md) |
| 39 Board engineering | boards from drawings, the assembler that takes orders | a board from a revision, an order of 5, 10 boards, one of them at work | [Board design](../guides/65-board-design.md), [Board manufacturing](../guides/66-board-manufacturing.md) |
| 40 Logic systems | what remembers and counts | comparator, latch, register, counter, clock divider, input conditioner | [Sequential logic](../guides/61-sequential-logic.md) |
| 41 Industrial control | machine interface, item reader, control rack | relay driver, a pump by a board, 4 switchings of a machine, a motor, 2 boards at once | [Interfaces](../guides/67-industrial-interfaces.md), [Control](../guides/68-industrial-control.md) |
| 42 Industrial intelligence | the route gate, boards that build boards | 20 boards by order, a batch, 30 pieces sorted, 5 boards at once | [Electronics factories](../guides/70-electronics-factories.md) |
| 43 Arithmetic and order | reckoning, waiting, taking turns | subtractor, arithmetic unit, timer, sequence, who goes first | [Sequential logic](../guides/61-sequential-logic.md) |
| 44 Works under control | a board for each part of a works | several tanks, a governed engine, an arm, load shedding, material request, monitoring hub | [Control](../guides/68-industrial-control.md) |

**The library:** [70 blueprints](../blueprints/core/README.md) come with the game. Nothing asks whether a circuit is one of them: your own drawing opens the same doors as long as it does the same.

**Not in this era:** sequence controllers, robots, warehouses that run themselves. Those come in [Era VI](7-automation-age.md).

**What the simulation leaves out:** the same as in Era IV. No temperature drift, no noise, no capacitance of junctions, and a trial runs on 10 V unless its test says otherwise.
