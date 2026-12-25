# BP-001 NAND

Low only while both inputs are high. Every other gate can be made of it.

| | |
|---|---|
| Identifier | `BP-001` |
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
| Made of (`make`) | MOSFETs | MOSFETs, transistors, a NAND chip |

## Schematic

![Drawing of BP-001](img/bp-001.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A@1
in B@2
out Y@3
pmos A Y +
pmos B Y +
nmos A Y m
nmos B m -
r#16 A -
r#16 B -
```

## Dependencies

Built of components alone, no other blueprint is inside.

## Component list

6 components, 6 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [P-channel MOSFET](../../items/components/pmos_transistor.md) | 2 |
| [N-channel MOSFET](../../items/components/nmos_transistor.md) | 2 |
| [Carbon resistor](../../items/components/carbon_resistor.md) | 2 |

## How it behaves

Made of MOSFETs or transistors an open input counts as low. A chip wants every input connected.

Measured at 10 V:

| A | B | Y |
|---|---|---|
| 0 | 0 | 1 (10.0 V) |
| 0 | 1 | 1 (10.0 V) |
| 1 | 0 | 1 (10.0 V) |
| 1 | 1 | 0 (0.0 V) |

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Truth table**, 10 V, 4 rows, passed:
  `Y = !(A & B)`
- **Carries a load**, 10 V, 2 looks, passed:
  `A=0 B=1 load=Y:10000 Y?1 A=1 Y?0`
- **No supply, no signal**, 10 V, 2 looks, passed:
  `A=0 B=0 Y?1 supply=0V wait=1 Y?<1V`
- **Open inputs are low**, 10 V, 2 looks, passed:
  `A=~ B=~ Y?1 B=1 Y?1`

## Making the board

Laid out by itself it takes a board of 36 by 24 steps, with 43 pieces of copper track and 1 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 2 [P-channel MOSFET](../../items/components/pmos_transistor.md), 2 [N-channel MOSFET](../../items/components/nmos_transistor.md), 2 [Carbon resistor](../../items/components/carbon_resistor.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A to screw 1, B to screw 2; Y to screw 3 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Two signals that must not both be there
- The brick of all other blueprints

## Used in

[BP-002 Inverter](bp-002-inverter.md), [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md), [BP-005 XOR](bp-005-xor.md), [BP-006 Half adder](bp-006-half-adder.md), [BP-007 Full adder](bp-007-full-adder.md), [BP-009 Selector, 2 to 1](bp-009-selector-2-to-1.md), [BP-010 Decoder, 2 to 4](bp-010-decoder-2-to-4.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md), [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-023 Protection monitor](bp-023-protection-monitor.md), [BP-024 Water level control](bp-024-water-level-control.md), [BP-025 Reservoir transfer](bp-025-reservoir-transfer.md), [BP-026 Boiler supervisor](bp-026-boiler-supervisor.md), [BP-027 Cooling control](bp-027-cooling-control.md), [BP-030 Batch control](bp-030-batch-control.md), [BP-032 Subtractor](bp-032-subtractor.md), [BP-043 Sequence control](bp-043-sequence-control.md), [BP-045 Timetable for a machine](bp-045-timetable-for-a-machine.md), [BP-047 Interlock for three motors](bp-047-interlock-for-three-motors.md), [BP-049 Stall detector](bp-049-stall-detector.md), [BP-050 Motor starter](bp-050-motor-starter.md), [BP-051 One source, three tanks](bp-051-one-source-three-tanks.md), [BP-052 Valve control](bp-052-valve-control.md), [BP-053 Flow monitor](bp-053-flow-monitor.md), [BP-054 Cooling for three branches](bp-054-cooling-for-three-branches.md), [BP-055 Condenser control](bp-055-condenser-control.md), [BP-056 Feed water for a boiler](bp-056-feed-water-for-a-boiler.md), [BP-057 Fuel feed](bp-057-fuel-feed.md), [BP-058 Generator control](bp-058-generator-control.md), [BP-059 Battery charging](bp-059-battery-charging.md), [BP-061 Backup supply](bp-061-backup-supply.md), [BP-063 Store control](bp-063-store-control.md), [BP-067 Occupied track](bp-067-occupied-track.md), [BP-069 Loading a wagon](bp-069-loading-a-wagon.md), [BP-070 Monitoring hub](bp-070-monitoring-hub.md)

[All blueprints](README.md)
