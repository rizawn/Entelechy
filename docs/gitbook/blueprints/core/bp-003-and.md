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

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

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

[BP-006 Half adder](bp-006-half-adder.md), [BP-007 Full adder](bp-007-full-adder.md), [BP-008 Comparator](bp-008-comparator.md), [BP-010 Decoder, 2 to 4](bp-010-decoder-2-to-4.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md), [BP-014 Counter](bp-014-counter.md), [BP-015 Clock divider](bp-015-clock-divider.md), [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-019 Sensor to number](bp-019-sensor-to-number.md), [BP-021 Direction control](bp-021-direction-control.md), [BP-022 Pulse width motor control](bp-022-pulse-width-motor-control.md), [BP-023 Protection monitor](bp-023-protection-monitor.md), [BP-024 Water level control](bp-024-water-level-control.md), [BP-025 Reservoir transfer](bp-025-reservoir-transfer.md), [BP-026 Boiler supervisor](bp-026-boiler-supervisor.md), [BP-027 Cooling control](bp-027-cooling-control.md), [BP-028 Jam detector](bp-028-jam-detector.md), [BP-029 Sorter control](bp-029-sorter-control.md), [BP-030 Batch control](bp-030-batch-control.md), [BP-031 Arithmetic unit, 8 bits](bp-031-arithmetic-unit-8-bits.md), [BP-032 Subtractor](bp-032-subtractor.md), [BP-033 Priority encoder](bp-033-priority-encoder.md), [BP-035 Logic to be set](bp-035-logic-to-be-set.md), [BP-038 Memory on a bus](bp-038-memory-on-a-bus.md), [BP-040 Instruction decoder](bp-040-instruction-decoder.md), [BP-044 Three machines in a row](bp-044-three-machines-in-a-row.md), [BP-045 Timetable for a machine](bp-045-timetable-for-a-machine.md), [BP-046 Who may go first](bp-046-who-may-go-first.md), [BP-047 Interlock for three motors](bp-047-interlock-for-three-motors.md), [BP-048 Two belts at one speed](bp-048-two-belts-at-one-speed.md), [BP-051 One source, three tanks](bp-051-one-source-three-tanks.md), [BP-052 Valve control](bp-052-valve-control.md), [BP-053 Flow monitor](bp-053-flow-monitor.md), [BP-054 Cooling for three branches](bp-054-cooling-for-three-branches.md), [BP-055 Condenser control](bp-055-condenser-control.md), [BP-056 Feed water for a boiler](bp-056-feed-water-for-a-boiler.md), [BP-057 Fuel feed](bp-057-fuel-feed.md), [BP-058 Generator control](bp-058-generator-control.md), [BP-059 Battery charging](bp-059-battery-charging.md), [BP-060 Load shedding](bp-060-load-shedding.md), [BP-061 Backup supply](bp-061-backup-supply.md), [BP-062 Energy counter](bp-062-energy-counter.md), [BP-063 Store control](bp-063-store-control.md), [BP-064 Material request](bp-064-material-request.md), [BP-065 Several lines](bp-065-several-lines.md), [BP-066 Queue of orders](bp-066-queue-of-orders.md), [BP-067 Occupied track](bp-067-occupied-track.md), [BP-068 Signals of a single track](bp-068-signals-of-a-single-track.md), [BP-069 Loading a wagon](bp-069-loading-a-wagon.md), [BP-070 Monitoring hub](bp-070-monitoring-hub.md)

[All blueprints](README.md)
