# BP-007 Full adder

Adds two numbers and the carry from the place before.

| | |
|---|---|
| Identifier | `BP-007` |
| Kind | Combinational logic |
| Required research | Stage 38, Circuit design |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A | in | 1 |
| B | in | 2 |
| CARRY_IN | in | 3 |
| SUM | out | 4 |
| CARRY_OUT | out | 5 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Bits (`n`) | 1 | 1 to 8 |
| Made of (`make`) | NAND chips | NAND chips, chips of their own, adder chips |

## Schematic

![Drawing of BP-007](img/bp-007.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A@1
in B@2
in CARRY_IN@3
out SUM@4
out CARRY_OUT@5
BP-006(make=2) A B x0 g0
BP-006(make=2) x0 CARRY_IN SUM p0
BP-004(n=2,make=2) g0 p0 CARRY_OUT
```

## Dependencies

Built with: [BP-006 Half adder](bp-006-half-adder.md), [BP-005 XOR](bp-005-xor.md), [BP-001 NAND](bp-001-nand.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md).

## Component list

4 components, 21 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [NAND chip](../../items/chips/ic_nand.md) | 4 |

## How it behaves

From four bits on it has more signals than a housing has screws: use it inside a bigger board.

Measured at 10 V:

| A | B | CARRY_IN | SUM | CARRY_OUT |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 (0.0 V) | 0 (0.0 V) |
| 0 | 0 | 1 | 1 (10.0 V) | 0 (0.0 V) |
| 0 | 1 | 0 | 1 (10.0 V) | 0 (0.0 V) |
| 0 | 1 | 1 | 0 (0.0 V) | 1 (10.0 V) |
| 1 | 0 | 0 | 1 (10.0 V) | 0 (0.0 V) |
| 1 | 0 | 1 | 0 (0.0 V) | 1 (10.0 V) |
| 1 | 1 | 0 | 0 (0.0 V) | 1 (10.0 V) |
| 1 | 1 | 1 | 1 (10.0 V) | 1 (10.0 V) |

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every sum**, 10 V, 8 rows, passed:
  `A + B + CARRY_IN == SUM + CARRY_OUT * 2`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 146 pieces of copper track and 4 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 4 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A to screw 1, B to screw 2, CARRY_IN to screw 3; SUM to screw 4, CARRY_OUT to screw 5 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Sums of any width, one beside the other
- Two counters added up

## Used in

[BP-031 Arithmetic unit, 8 bits](bp-031-arithmetic-unit-8-bits.md), [BP-064 Material request](bp-064-material-request.md)

[All blueprints](README.md)
