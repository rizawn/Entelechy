# BP-032 Subtractor

Takes B from A by borrowing, place by place, as on paper. No adder is in it.

| | |
|---|---|
| Identifier | `BP-032` |
| Kind | Advanced logic |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A | in | 1 |
| B | in | 2 |
| BIN | in | 3 |
| DIFF | out | 4 |
| BORROW | out | 5 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Bits (`n`) | 1 | 1 to 8 |
| Made of (`make`) | NAND chips | NAND chips, chips of their own |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A@1
in B@2
in BIN@3
out DIFF@4
out BORROW@5
BP-005(make=2) A B x0
BP-002(make=2) A a0
BP-003(n=2,make=2) a0 B g0
BP-005(make=2) x0 BIN DIFF
BP-002(make=2) x0 y0
BP-003(n=2,make=2) y0 BIN p0
BP-004(n=2,make=2) g0 p0 BORROW
```

## Dependencies

Built with: [BP-005 XOR](bp-005-xor.md), [BP-001 NAND](bp-001-nand.md), [BP-002 Inverter](bp-002-inverter.md), [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md).

## Component list

5 components, 25 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [NAND chip](../../items/chips/ic_nand.md) | 5 |

## How it behaves

BORROW is high when B was greater: then DIFF is too great by {2^n}. From four bits on it is a module.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every difference**, 10 V, 8 rows, passed:
  `A - B - BIN == DIFF - BORROW * 2`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 162 pieces of copper track and 5 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 5 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A to screw 1, B to screw 2, BIN to screw 3; DIFF to screw 4, BORROW to screw 5 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- How many pieces are still missing
- How far a tank is from full

## Used in

[BP-064 Material request](bp-064-material-request.md)

[All blueprints](README.md)
