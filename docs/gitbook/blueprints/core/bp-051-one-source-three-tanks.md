# BP-051 One source, three tanks

Fills three tanks one after the other from one source, and leaves the source its reserve.

| | |
|---|---|
| Identifier | `BP-051` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| LEVEL0 | in | 1 |
| LEVEL1 | in | 2 |
| LEVEL2 | in | 3 |
| SOURCE | in | 4 |
| ENABLE | in | 5 |
| VALVE0 | out | 6 |
| VALVE1 | out | 7 |
| VALVE2 | out | 8 |
| PUMP | out | 9 |
| SOURCE_LOW | out | 10 |
| FAULT | out | 11 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Least in the source, tenths (`least`) | 2 | 1 to 7 |
| Fills below, tenths (`low`) | 3 | 1 to 8 |
| Full at, tenths (`high`) | 8 | 2 to 9 |
| Order (`way`) | in turns | in turns, by rank |

Filling has to start below the level where it stops.

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in LEVEL0@1
in LEVEL1@2
in LEVEL2@3
in SOURCE@4
in ENABLE@5
out VALVE0@6
out VALVE1@7
out VALVE2@8
out PUMP@9
out SOURCE_LOW@10
out FAULT@11
BP-018(low=2,high=4,mode=1) SOURCE ENABLE enough sv below .
BP-018(low=3,high=8,mode=0) LEVEL0 ENABLE w0 v0 . .
BP-018(low=3,high=8,mode=0) LEVEL1 ENABLE w1 v1 . .
BP-018(low=3,high=8,mode=0) LEVEL2 ENABLE w2 v2 . .
BP-046(way=0,limit=0) w0 w1 w2 - enough VALVE0 VALVE1 VALVE2 . PUMP
and below sv SOURCE_LOW
BP-003(n=4,make=3) v0 v1 v2 sv all
not all lost
and lost ENABLE FAULT
BP-020(kind=1) PUMP
BP-020(kind=1) VALVE0
BP-020(kind=1) VALVE1
BP-020(kind=1) VALVE2
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-046 Who may go first](bp-046-who-may-go-first.md), [BP-014 Counter](bp-014-counter.md), [BP-006 Half adder](bp-006-half-adder.md), [BP-005 XOR](bp-005-xor.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

93 components, 168 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 22 |
| [Precision resistor](../../items/components/precision_resistor.md) | 24 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 8 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 12 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 5 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Decoder chip](../../items/chips/ic_decoder.md) | 1 |
| [Relay module](../../items/components/relay_board.md) | 4 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 5 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 3 |
| [NAND chip](../../items/chips/ic_nand.md) | 4 |
| [XOR chip](../../items/chips/ic_xor.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 1 |

## How it behaves

Pump at K1, valves at K2 to K4. One tank at a time; the one that began is filled up first. In turns everybody comes round, by rank tank 0 goes first. A tank whose sensor is cut off is left out and FAULT is raised. Water only comes out of the source: below its least level all stop.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **One tank at a time**, 10 V, 12 looks, passed:
  `ENABLE=1 SOURCE=95% LEVEL0=85% LEVEL1=25% LEVEL2=85% wait=0.5 VALVE?2 PUMP?1 K1?1 K3?1 K2?0 LEVEL0=25% wait=0.2 VALVE?2 LEVEL1=85% wait=0.2 VALVE?1 PUMP?1 LEVEL0=85% wait=0.2 VALVE?0 PUMP?0 K1?0 FAULT?0`
- **The source runs low**, 10 V, 5 looks, passed:
  `ENABLE=1 SOURCE=95% LEVEL0=25% LEVEL1=95% LEVEL2=95% wait=0.5 PUMP?1 SOURCE=15% wait=0.2 PUMP?0 VALVE?0 SOURCE_LOW?1 SOURCE=95% wait=0.2 VALVE?1`
- **Sensor cut off**, 10 V, 4 looks, passed:
  `ENABLE=1 SOURCE=95% LEVEL0=25% LEVEL1=25% LEVEL2=95% wait=0.5 VALVE0?1 LEVEL0=~ wait=0.2 VALVE?2 FAULT?1 SOURCE=~ wait=0.2 PUMP?0`

## Making the board

Laid out by itself it takes a board of 110 by 76 steps, with 1280 pieces of copper track and 178 vias.

One board from the industrial electronics assembler: 5 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 4 [Solder paste](../../items/materials/solder_paste.md), 22 [Carbon resistor](../../items/components/carbon_resistor.md), 24 [Precision resistor](../../items/components/precision_resistor.md), 8 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 12 [Operational amplifier](../../items/components/operational_amplifier.md), 5 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 1 [Decoder chip](../../items/chips/ic_decoder.md), 4 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 5 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 3 [OR chip](../../items/chips/ic_or.md), 4 [NAND chip](../../items/chips/ic_nand.md), 1 [XOR chip](../../items/chips/ic_xor.md), 1 [D flip-flop chip](../../items/chips/ic_flipflop.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead LEVEL0 to screw 1, LEVEL1 to screw 2, LEVEL2 to screw 3, SOURCE to screw 4, ENABLE to screw 5; VALVE0 to screw 6, VALVE1 to screw 7, VALVE2 to screw 8, PUMP to screw 9, SOURCE_LOW to screw 10, FAULT to screw 11 can be read there. Its relay modules switch K1 to K4: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Boilers, cooling and a workshop from one lake pump
- A tower that feeds three halls

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
