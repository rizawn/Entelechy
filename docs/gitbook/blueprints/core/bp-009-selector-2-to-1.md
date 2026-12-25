# BP-009 Selector, 2 to 1

Passes A on while SELECT is low and B while it is high.

| | |
|---|---|
| Identifier | `BP-009` |
| Kind | Combinational logic |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A | in | 1 |
| B | in | 2 |
| SELECT | in | 3 |
| Y | out | 4 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Channels (`n`) | 1 | 1 to 8 |
| Made of (`make`) | NAND chips | MOSFETs, transistors, NAND chips, selector chips |

## Schematic

![Drawing of BP-009](img/bp-009.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A@1
in B@2
in SELECT@3
out Y@4
BP-002(make=2) SELECT s
BP-001(make=2) A s a0
BP-001(make=2) B SELECT b0
BP-001(make=2) a0 b0 Y
```

## Dependencies

Built with: [BP-002 Inverter](bp-002-inverter.md), [BP-001 NAND](bp-001-nand.md).

## Component list

1 component, 9 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

Digital signals only. From five channels on it is a module.

Measured at 10 V:

| A | B | SELECT | Y |
|---|---|---|---|
| 0 | 0 | 0 | 0 (0.0 V) |
| 0 | 0 | 1 | 0 (0.0 V) |
| 0 | 1 | 0 | 0 (0.0 V) |
| 0 | 1 | 1 | 1 (10.0 V) |
| 1 | 0 | 0 | 1 (10.0 V) |
| 1 | 0 | 1 | 0 (0.0 V) |
| 1 | 1 | 0 | 1 (10.0 V) |
| 1 | 1 | 1 | 1 (10.0 V) |

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every row**, 10 V, 8 rows, passed:
  `Y = A * (1 - SELECT) + B * SELECT`

## Making the board

Laid out by itself it takes a board of 36 by 24 steps, with 42 pieces of copper track and 2 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A to screw 1, B to screw 2, SELECT to screw 3; Y to screw 4 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- By hand or by itself
- One display for two sensors

## Used in

[BP-013 Register](bp-013-register.md), [BP-031 Arithmetic unit, 8 bits](bp-031-arithmetic-unit-8-bits.md), [BP-060 Load shedding](bp-060-load-shedding.md), [BP-066 Queue of orders](bp-066-queue-of-orders.md), [BP-070 Monitoring hub](bp-070-monitoring-hub.md)

[All blueprints](README.md)
