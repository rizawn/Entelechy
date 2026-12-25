# NAND from four MOSFETs

You need: a design desk with current. No parts, a drawing costs nothing.

1. Blueprints, "Begin a new drawing". Name it "My nand".
2. Drawing, Components: two **P-channel MOSFETs** and two **N-channel MOSFETs**. Put the P ones at the top.
3. **Inputs and outputs:** two inputs `A` and `B`, one output `Y`.
4. Lines:

| From | To |
|---|---|
| S of both P-channel ones | plus |
| D of both P-channel ones | Y |
| D of the first N-channel one | Y |
| S of the first N-channel one | D of the second |
| S of the second | minus |
| A | G of the first P and the first N |
| B | G of the second P and the second N |

5. A **carbon resistor** of 1 megohm from A to minus and one from B to minus. An open gate would keep whatever charge it had.
6. Tests, "New table": `Y = !(A & B)`. "Run all tests": 4 rows.
7. "Close as a revision".

**Look at it work.** "Try it by hand", A and B on 1. Both N-channel ones conduct, Y goes to 0 V. Take one away and Y jumps to 10 V. At rest hardly any current flows.

![The NAND of the library](../blueprints/core/img/bp-001.png)

Compare with [BP-001](../blueprints/core/bp-001-nand.md). Its order of parts may differ, its table may not.
