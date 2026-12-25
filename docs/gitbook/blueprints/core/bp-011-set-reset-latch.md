# BP-011 Set-reset latch

Remembers which of its two inputs was high last.

| | |
|---|---|
| Identifier | `BP-011` |
| Kind | Sequential logic |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| SET | in | 1 |
| RESET | in | 2 |
| Q | out | 3 |
| Q_BAR | out | 4 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Both inputs high (`wins`) | both outputs high | both outputs high, RESET wins |
| Made of (`make`) | NAND chips | MOSFETs, transistors, NAND chips |

## Schematic

![Drawing of BP-011](img/bp-011.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in SET@1
in RESET@2
out Q@3
out Q_BAR@4
BP-002(make=2) SET s
BP-002(make=2) RESET r
BP-001(make=2) s Q_BAR Q
BP-001(make=2) r Q Q_BAR
```

## Dependencies

Built with: [BP-002 Inverter](bp-002-inverter.md), [BP-001 NAND](bp-001-nand.md).

## Component list

1 component, 8 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

Inputs work while they are high. Both at once: Q and Q_BAR are both high and the one that is let go last decides; or, by its setting, RESET wins. It forgets without current and may start either way: give it a RESET first.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Sets, holds, resets**, 10 V, 10 looks, passed:
  `RESET=1 RESET=0 Q?0 Q_BAR?1 SET=1 Q?1 Q_BAR?0 SET=0 Q?1 RESET=1 Q?0 RESET=0 Q?0 Q_BAR?1 SET^3 Q?1 RESET^2 Q?0`
- **Both at once**, 10 V, 5 looks, passed:
  `SET=1 RESET=1 Q?1 Q_BAR?1 RESET=0 Q?1 Q_BAR?0 SET=0 Q?1`
- **Without current it forgets**, 10 V, 2 looks, passed:
  `SET=1 SET=0 Q?1 off=1 RESET=1 RESET=0 Q?0`

## Making the board

Laid out by itself it takes a board of 36 by 24 steps, with 35 pieces of copper track and 1 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead SET to screw 1, RESET to screw 2; Q to screw 3, Q_BAR to screw 4 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Start and stop buttons
- An alarm that stays until somebody has seen it

## Used in

[BP-012 D flip-flop](bp-012-d-flip-flop.md), [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-023 Protection monitor](bp-023-protection-monitor.md), [BP-024 Water level control](bp-024-water-level-control.md), [BP-025 Reservoir transfer](bp-025-reservoir-transfer.md), [BP-026 Boiler supervisor](bp-026-boiler-supervisor.md), [BP-027 Cooling control](bp-027-cooling-control.md), [BP-030 Batch control](bp-030-batch-control.md), [BP-043 Sequence control](bp-043-sequence-control.md), [BP-045 Timetable for a machine](bp-045-timetable-for-a-machine.md), [BP-047 Interlock for three motors](bp-047-interlock-for-three-motors.md), [BP-049 Stall detector](bp-049-stall-detector.md), [BP-050 Motor starter](bp-050-motor-starter.md), [BP-051 One source, three tanks](bp-051-one-source-three-tanks.md), [BP-052 Valve control](bp-052-valve-control.md), [BP-053 Flow monitor](bp-053-flow-monitor.md), [BP-054 Cooling for three branches](bp-054-cooling-for-three-branches.md), [BP-055 Condenser control](bp-055-condenser-control.md), [BP-056 Feed water for a boiler](bp-056-feed-water-for-a-boiler.md), [BP-057 Fuel feed](bp-057-fuel-feed.md), [BP-058 Generator control](bp-058-generator-control.md), [BP-059 Battery charging](bp-059-battery-charging.md), [BP-061 Backup supply](bp-061-backup-supply.md), [BP-063 Store control](bp-063-store-control.md), [BP-067 Occupied track](bp-067-occupied-track.md), [BP-069 Loading a wagon](bp-069-loading-a-wagon.md), [BP-070 Monitoring hub](bp-070-monitoring-hub.md)

[All blueprints](README.md)
