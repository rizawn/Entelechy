# BP-010 Decoder, 2 to 4

A number of two bits raises one of four outputs. While ENABLE is low all are low.

| | |
|---|---|
| Identifier | `BP-010` |
| Kind | Combinational logic |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A0 | in | 1 |
| A1 | in | 2 |
| ENABLE | in | 3 |
| Y0 | out | 4 |
| Y1 | out | 5 |
| Y2 | out | 6 |
| Y3 | out | 7 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Made of (`make`) | NAND chips | NAND chips, chips of their own, a decoder chip |

## Schematic

![Drawing of BP-010](img/bp-010.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A0@1
in A1@2
in ENABLE@3
out Y0@4
out Y1@5
out Y2@6
out Y3@7
BP-002(make=2) A0 a0
BP-002(make=2) A1 b0
BP-003(n=3,make=2) a0 b0 ENABLE Y0
BP-003(n=3,make=2) A0 b0 ENABLE Y1
BP-003(n=3,make=2) a0 A1 ENABLE Y2
BP-003(n=3,make=2) A0 A1 ENABLE Y3
```

## Dependencies

Built with: [BP-002 Inverter](bp-002-inverter.md), [BP-001 NAND](bp-001-nand.md), [BP-003 AND](bp-003-and.md).

## Component list

5 components, 25 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [NAND chip](../../items/chips/ic_nand.md) | 5 |

## How it behaves

All outputs are low when it is not enabled.

Measured at 10 V:

| A0 | A1 | ENABLE | Y0 | Y1 | Y2 | Y3 |
|---|---|---|---|---|---|---|
| 0 | 0 | 0 | 0 (0.0 V) | 0 (0.0 V) | 0 (0.0 V) | 0 (0.0 V) |
| 0 | 0 | 1 | 1 (10.0 V) | 0 (0.0 V) | 0 (0.0 V) | 0 (0.0 V) |
| 0 | 1 | 0 | 0 (0.0 V) | 0 (0.0 V) | 0 (0.0 V) | 0 (0.0 V) |
| 0 | 1 | 1 | 0 (0.0 V) | 0 (0.0 V) | 1 (10.0 V) | 0 (0.0 V) |
| 1 | 0 | 0 | 0 (0.0 V) | 0 (0.0 V) | 0 (0.0 V) | 0 (0.0 V) |
| 1 | 0 | 1 | 0 (0.0 V) | 1 (10.0 V) | 0 (0.0 V) | 0 (0.0 V) |
| 1 | 1 | 0 | 0 (0.0 V) | 0 (0.0 V) | 0 (0.0 V) | 0 (0.0 V) |
| 1 | 1 | 1 | 0 (0.0 V) | 0 (0.0 V) | 0 (0.0 V) | 1 (10.0 V) |

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every row**, 10 V, 8 rows, passed:
  `Y0 = ENABLE & (A == 0); Y1 = ENABLE & (A == 1); Y2 = ENABLE & (A == 2); Y3 = ENABLE & (A == 3)`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 199 pieces of copper track and 12 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 5 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A0 to screw 1, A1 to screw 2, ENABLE to screw 3; Y0 to screw 4, Y1 to screw 5, Y2 to screw 6, Y3 to screw 7 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Chooses one of four belts
- Addresses one of four devices

## Used in

[BP-029 Sorter control](bp-029-sorter-control.md)

[All blueprints](README.md)
