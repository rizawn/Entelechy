# BP-034 Comparator with sign

Compares two numbers, with a sign or without: MODE says how they are meant.

| | |
|---|---|
| Identifier | `BP-034` |
| Kind | Advanced logic |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A0 | in | 1 |
| A1 | in | 2 |
| A2 | in | 3 |
| A3 | in | 4 |
| B0 | in | 5 |
| B1 | in | 6 |
| B2 | in | 7 |
| B3 | in | 8 |
| MODE | in | 9 |
| GREATER | out | 10 |
| EQUAL | out | 11 |
| LESS | out | 12 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Bits (`n`) | 4 | 2 to 8 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A0@1
in A1@2
in A2@3
in A3@4
in B0@5
in B1@6
in B2@7
in B3@8
in MODE@9
out GREATER@10
out EQUAL@11
out LESS@12
xor A3 MODE a
xor B3 MODE b
BP-008(n=4,make=4) A0 A1 A2 a B0 B1 B2 b GREATER EQUAL LESS
```

## Dependencies

Built with: [BP-008 Comparator](bp-008-comparator.md).

## Component list

2 components, 18 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Comparator chip](../../items/chips/ic_comparator.md) | 1 |
| [XOR chip](../../items/chips/ic_xor.md) | 1 |

## How it behaves

MODE low: numbers from 0 up. MODE high: the highest bit is a minus, as in BP-031. Exactly one output is high.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Without a sign**, 10 V, 256 rows, passed:
  `with MODE=0; GREATER = A > B; EQUAL = A == B; LESS = A < B`
- **With a sign**, 10 V, 256 rows, passed:
  `with MODE=1; GREATER = A - (A >= 8) * 16 > B - (B >= 8) * 16; EQUAL = A == B; LESS = A - (A >= 8) * 16 < B - (B >= 8) * 16`
- **At the ends**, 10 V, 8 looks, passed:
  `A=8 B=7 MODE=0 GREATER?1 LESS?0 MODE=1 GREATER?0 LESS?1 A=15 B=0 LESS?1 MODE=0 GREATER?1 B=15 EQUAL?1 MODE=1 EQUAL?1`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 110 pieces of copper track and 2 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [Comparator chip](../../items/chips/ic_comparator.md), 1 [XOR chip](../../items/chips/ic_xor.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A0 to screw 1, A1 to screw 2, A2 to screw 3, A3 to screw 4, B0 to screw 5, B1 to screw 6, B2 to screw 7, B3 to screw 8, MODE to screw 9; GREATER to screw 10, EQUAL to screw 11, LESS to screw 12 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A temperature that falls below nothing
- The result of a subtraction against a limit

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
