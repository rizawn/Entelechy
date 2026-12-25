# BP-006 Half adder

Adds two bits.

| | |
|---|---|
| Identifier | `BP-006` |
| Kind | Combinational logic |
| Required research | Stage 38, Circuit design |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A | in | 1 |
| B | in | 2 |
| SUM | out | 3 |
| CARRY | out | 4 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Made of (`make`) | NAND chips | MOSFETs, transistors, NAND chips, chips of their own |

## Schematic

![Drawing of BP-006](img/bp-006.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A@1
in B@2
out SUM@3
out CARRY@4
BP-005(make=2) A B SUM
BP-003(n=2,make=2) A B CARRY
```

## Dependencies

Built with: [BP-005 XOR](bp-005-xor.md), [BP-001 NAND](bp-001-nand.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md).

## Component list

2 components, 12 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [NAND chip](../../items/chips/ic_nand.md) | 2 |

## How it behaves

It has no input for a carry.

Measured at 10 V:

| A | B | SUM | CARRY |
|---|---|---|---|
| 0 | 0 | 0 (0.0 V) | 0 (0.0 V) |
| 0 | 1 | 1 (10.0 V) | 0 (0.0 V) |
| 1 | 0 | 1 (10.0 V) | 0 (0.0 V) |
| 1 | 1 | 0 (0.0 V) | 1 (10.0 V) |

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Truth table**, 10 V, 4 rows, passed:
  `SUM = A ^ B; CARRY = A & B`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 73 pieces of copper track and 4 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 2 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A to screw 1, B to screw 2; SUM to screw 3, CARRY to screw 4 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- The first place of every sum
- What a counter does at each of its bits

## Used in

[BP-007 Full adder](bp-007-full-adder.md), [BP-014 Counter](bp-014-counter.md), [BP-015 Clock divider](bp-015-clock-divider.md), [BP-046 Who may go first](bp-046-who-may-go-first.md), [BP-051 One source, three tanks](bp-051-one-source-three-tanks.md), [BP-060 Load shedding](bp-060-load-shedding.md), [BP-062 Energy counter](bp-062-energy-counter.md), [BP-065 Several lines](bp-065-several-lines.md)

[All blueprints](README.md)
