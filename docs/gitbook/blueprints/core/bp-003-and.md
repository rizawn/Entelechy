# BP-003 AND

High while all of its inputs are.

| | |
|---|---|
| Identifier | `BP-003` |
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
| Inputs (`n`) | 2 | 2 to 6 |
| Made of (`make`) | NAND chips | MOSFETs, transistors, NAND chips, chips of their own |

## Schematic

![Drawing of BP-003](img/bp-003.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A@1
in B@2
out Y@3
BP-001(make=2) A B x0
BP-002(make=2) x0 Y
```

## Dependencies

Built with: [BP-001 NAND](bp-001-nand.md), [BP-002 Inverter](bp-002-inverter.md).

## Component list

1 component, 8 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

Two to six inputs.

Measured at 10 V:

| A | B | Y |
|---|---|---|
| 0 | 0 | 0 (0.0 V) |
| 0 | 1 | 0 (0.0 V) |
| 1 | 0 | 0 (0.0 V) |
| 1 | 1 | 1 (10.0 V) |

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Truth table**, 10 V, 4 rows, passed:
  `Y = A & B`

## Making the board

Laid out by itself it takes a board of 36 by 24 steps, with 35 pieces of copper track and 0 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A to screw 1, B to screw 2; Y to screw 3 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Power there AND material there
- Pump wanted AND water there
- Belt on AND room at its end

## Used in

[BP-006 Half adder](bp-006-half-adder.md), [BP-007 Full adder](bp-007-full-adder.md), [BP-008 Comparator](bp-008-comparator.md), [BP-010 Decoder, 2 to 4](bp-010-decoder-2-to-4.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md), [BP-014 Counter](bp-014-counter.md), [BP-015 Clock divider](bp-015-clock-divider.md), [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-019 Sensor to number](bp-019-sensor-to-number.md), [BP-021 Direction control](bp-021-direction-control.md), [BP-022 Pulse width motor control](bp-022-pulse-width-motor-control.md), [BP-023 Protection monitor](bp-023-protection-monitor.md), [BP-024 Water level control](bp-024-water-level-control.md), [BP-025 Reservoir transfer](bp-025-reservoir-transfer.md), [BP-026 Boiler supervisor](bp-026-boiler-supervisor.md), [BP-027 Cooling control](bp-027-cooling-control.md), [BP-028 Jam detector](bp-028-jam-detector.md), [BP-029 Sorter control](bp-029-sorter-control.md), [BP-030 Batch control](bp-030-batch-control.md)

[All blueprints](README.md)
