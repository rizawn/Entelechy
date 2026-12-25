# BP-005 XOR

High while its inputs differ. Four NAND do it.

| | |
|---|---|
| Identifier | `BP-005` |
| Kind | Fundamental logic |
| Required research | Stage 37, Logic from one gate |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A | in | 1 |
| B | in | 2 |
| Y | out | 3 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Made of (`make`) | NAND chips | MOSFETs, transistors, NAND chips, chips of their own |

## Schematic

![Drawing of BP-005](img/bp-005.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A@1
in B@2
out Y@3
BP-001(make=2) A B m
BP-001(make=2) A m p
BP-001(make=2) B m q
BP-001(make=2) p q Y
```

## Dependencies

Built with: [BP-001 NAND](bp-001-nand.md).

## Component list

1 component, 8 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

Two inputs.

Measured at 10 V:

| A | B | Y |
|---|---|---|
| 0 | 0 | 0 (0.0 V) |
| 0 | 1 | 1 (10.0 V) |
| 1 | 0 | 1 (10.0 V) |
| 1 | 1 | 0 (0.0 V) |

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Truth table**, 10 V, 4 rows, passed:
  `Y = A ^ B`

## Making the board

Laid out by itself it takes a board of 36 by 24 steps, with 40 pieces of copper track and 1 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A to screw 1, B to screw 2; Y to screw 3 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- The sum of two bits
- Tells when a machine does not do what it is asked to

## Used in

[BP-006 Half adder](bp-006-half-adder.md), [BP-007 Full adder](bp-007-full-adder.md), [BP-008 Comparator](bp-008-comparator.md), [BP-014 Counter](bp-014-counter.md), [BP-015 Clock divider](bp-015-clock-divider.md), [BP-032 Subtractor](bp-032-subtractor.md), [BP-046 Who may go first](bp-046-who-may-go-first.md), [BP-051 One source, three tanks](bp-051-one-source-three-tanks.md), [BP-060 Load shedding](bp-060-load-shedding.md), [BP-062 Energy counter](bp-062-energy-counter.md), [BP-064 Material request](bp-064-material-request.md), [BP-065 Several lines](bp-065-several-lines.md)

[All blueprints](README.md)
