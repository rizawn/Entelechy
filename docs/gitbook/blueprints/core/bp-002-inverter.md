# BP-002 Inverter

Turns a signal round.

| | |
|---|---|
| Identifier | `BP-002` |
| Kind | Fundamental logic |
| Required research | Stage 37, Logic from one gate |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A | in | 1 |
| Y | out | 2 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Made of (`make`) | NAND chips | MOSFETs, transistors, NAND chips, chips of their own |

## Schematic

![Drawing of BP-002](img/bp-002.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A@1
out Y@2
BP-001(make=2) A A Y
```

## Dependencies

Built with: [BP-001 NAND](bp-001-nand.md).

## Component list

1 component, 7 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

None of its own.

Measured at 10 V:

| A | Y |
|---|---|
| 0 | 1 (10.0 V) |
| 1 | 0 (0.0 V) |

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Truth table**, 10 V, 2 rows, passed:
  `Y = !A`

## Making the board

Laid out by itself it takes a board of 36 by 24 steps, with 29 pieces of copper track and 0 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A to screw 1; Y to screw 2 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- TANK FULL becomes PUMP MAY RUN
- A contact that opens becomes a signal that rises

## Used in

[BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md), [BP-006 Half adder](bp-006-half-adder.md), [BP-007 Full adder](bp-007-full-adder.md), [BP-008 Comparator](bp-008-comparator.md), [BP-009 Selector, 2 to 1](bp-009-selector-2-to-1.md), [BP-010 Decoder, 2 to 4](bp-010-decoder-2-to-4.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md), [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-019 Sensor to number](bp-019-sensor-to-number.md), [BP-021 Direction control](bp-021-direction-control.md), [BP-023 Protection monitor](bp-023-protection-monitor.md), [BP-024 Water level control](bp-024-water-level-control.md), [BP-025 Reservoir transfer](bp-025-reservoir-transfer.md), [BP-026 Boiler supervisor](bp-026-boiler-supervisor.md), [BP-027 Cooling control](bp-027-cooling-control.md), [BP-028 Jam detector](bp-028-jam-detector.md), [BP-029 Sorter control](bp-029-sorter-control.md), [BP-030 Batch control](bp-030-batch-control.md)

[All blueprints](README.md)
