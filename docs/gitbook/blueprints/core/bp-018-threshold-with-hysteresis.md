# BP-018 Threshold with hysteresis

Two limits instead of one: switches at the first, holds in between, switches back at the second.

| | |
|---|---|
| Identifier | `BP-018` |
| Kind | Electronic interfaces |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| MEASUREMENT | in | 1 |
| ENABLE | in | 2 |
| CONTROL | out | 3 |
| VALID | out | 4 |
| BELOW | out | 5 |
| ABOVE | out | 6 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Lower limit, tenths of the scale (`low`) | 3 | 1 to 8 |
| Upper limit, tenths of the scale (`high`) | 8 | 2 to 9 |
| Switches on (`mode`) | below the lower limit | below the lower limit, above the upper limit |

The lower limit has to be below the upper one.

## Schematic

![Drawing of BP-018](img/bp-018.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in MEASUREMENT@1
in ENABLE@2
out CONTROL@3
out VALID@4
out BELOW@5
out ABOVE@6
r#11 MEASUREMENT -
r#13 ENABLE -
rp#2 + a
rp#2 a hi
rp#2 lo b
rp#2 b -
pot#3 lo pl hi
pot#8 lo ph hi
rp#13 + z
rp#5 z -
opamp BELOW MEASUREMENT pl
opamp ABOVE ph MEASUREMENT
opamp VALID z MEASUREMENT
r#13 + p
ce#0 p -
schmitt p fresh
BP-003(n=2,make=3) ENABLE VALID go
BP-002(make=3) go stop
BP-004(n=3,make=3) ABOVE stop fresh off
BP-011(wins=1,make=2) BELOW off CONTROL .
```

## Dependencies

Built with: [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md).

## Component list

20 components, 48 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 3 |
| [Precision resistor](../../items/components/precision_resistor.md) | 6 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 3 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

It starts switched off and waits until the first limit is passed. A sensor that is cut off, or ENABLE low, switches it off. Settings are steps of a tenth; the potentiometers on the board can be turned later.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Fills**, 10 V, 8 looks, passed:
  `ENABLE=1 MEASUREMENT=55% wait=0.5 CONTROL?0 VALID?1 MEASUREMENT=25% CONTROL?1 BELOW?1 MEASUREMENT=55% CONTROL?1 MEASUREMENT=85% CONTROL?0 ABOVE?1 MEASUREMENT=55% CONTROL?0`
- **Sensor cut off**, 10 V, 5 looks, passed:
  `ENABLE=1 MEASUREMENT=25% wait=0.5 CONTROL?1 MEASUREMENT=~ wait=0.1 VALID?0 CONTROL?0 MEASUREMENT=25% CONTROL?1 ENABLE=0 CONTROL?0`
- **After a power cut**, 10 V, 3 looks, passed:
  `ENABLE=1 MEASUREMENT=25% wait=0.5 CONTROL?1 MEASUREMENT=55% off=1 ENABLE=1 MEASUREMENT=55% wait=0.5 CONTROL?0 MEASUREMENT=25% CONTROL?1`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 294 pieces of copper track and 13 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 3 [Carbon resistor](../../items/components/carbon_resistor.md), 6 [Precision resistor](../../items/components/precision_resistor.md), 2 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 3 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead MEASUREMENT to screw 1, ENABLE to screw 2; CONTROL to screw 3, VALID to screw 4, BELOW to screw 5, ABOVE to screw 6 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Fills a tank from 30 to 80 %
- Keeps a temperature or a pressure
- Charges a battery only when it is low

## Used in

[BP-024 Water level control](bp-024-water-level-control.md), [BP-025 Reservoir transfer](bp-025-reservoir-transfer.md), [BP-026 Boiler supervisor](bp-026-boiler-supervisor.md), [BP-027 Cooling control](bp-027-cooling-control.md), [BP-051 One source, three tanks](bp-051-one-source-three-tanks.md), [BP-052 Valve control](bp-052-valve-control.md), [BP-053 Flow monitor](bp-053-flow-monitor.md), [BP-054 Cooling for three branches](bp-054-cooling-for-three-branches.md), [BP-055 Condenser control](bp-055-condenser-control.md), [BP-056 Feed water for a boiler](bp-056-feed-water-for-a-boiler.md), [BP-057 Fuel feed](bp-057-fuel-feed.md), [BP-058 Generator control](bp-058-generator-control.md), [BP-059 Battery charging](bp-059-battery-charging.md), [BP-061 Backup supply](bp-061-backup-supply.md), [BP-063 Store control](bp-063-store-control.md)

[All blueprints](README.md)
