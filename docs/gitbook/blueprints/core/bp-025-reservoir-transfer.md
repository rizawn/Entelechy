# BP-025 Reservoir transfer

Moves water from one tank to another, while the first has enough and the second has room.

| | |
|---|---|
| Identifier | `BP-025` |
| Kind | Industrial control |
| Required research | Stage 41, Industrial control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| SOURCE_LEVEL | in | 1 |
| DESTINATION_LEVEL | in | 2 |
| ENABLE | in | 3 |
| PUMP_REQUEST | out | 5 |
| SOURCE_LOW | out | 6 |
| DESTINATION_FULL | out | 7 |
| FAULT | out | 8 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Least in the source, tenths (`least`) | 2 | 1 to 7 |
| Starts at, tenths of the second tank (`low`) | 3 | 1 to 8 |
| Stops at, tenths of the second tank (`high`) | 8 | 2 to 9 |
| Flow sensor (`flow`) | none | none, watched |

The pump has to start below the level where it stops.

## Schematic

![Drawing of BP-025](img/bp-025.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in SOURCE_LEVEL@1
in DESTINATION_LEVEL@2
in ENABLE@3
out PUMP_REQUEST@5
out SOURCE_LOW@6
out DESTINATION_FULL@7
out FAULT@8
BP-018(low=2,high=4,mode=1) SOURCE_LEVEL ENABLE enough sv below .
BP-018(low=3,high=8,mode=0) DESTINATION_LEVEL ENABLE wants dv . DESTINATION_FULL
BP-003(n=3,make=3) enough wants free PUMP_REQUEST
BP-003(n=2,make=3) below sv SOURCE_LOW
BP-003(n=2,make=3) sv dv both
BP-002(make=3) both lost
BP-004(n=2,make=3) lost - bad
BP-003(n=2,make=3) ENABLE bad FAULT
BP-002(make=3) - free
BP-020(kind=1) PUMP_REQUEST
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

40 components, 81 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 7 |
| [Precision resistor](../../items/components/precision_resistor.md) | 12 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 4 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 6 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Relay module](../../items/components/relay_board.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [NAND chip](../../items/chips/ic_nand.md) | 2 |

## How it behaves

The source counts as good once it is two tenths above its least level. With a flow sensor it stops after five seconds without flow, a closed valve for instance, and waits until ENABLE goes low once.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Moves while it may**, 10 V, 5 looks, passed:
  `ENABLE=1 FLOW:=50% SOURCE_LEVEL=95% DESTINATION_LEVEL=25% wait=0.5 PUMP_REQUEST?1 K1?1 DESTINATION_LEVEL=85% wait=0.2 PUMP_REQUEST?0 DESTINATION_FULL?1 K1?0`
- **Leaves the source its least**, 10 V, 5 looks, passed:
  `ENABLE=1 FLOW:=50% SOURCE_LEVEL=95% DESTINATION_LEVEL=25% wait=0.5 PUMP_REQUEST?1 SOURCE_LEVEL=15% wait=0.2 PUMP_REQUEST?0 SOURCE_LOW?1 SOURCE_LEVEL=30% wait=0.2 PUMP_REQUEST?0 SOURCE_LEVEL=95% wait=0.2 PUMP_REQUEST?1`
- **Sensor cut off**, 10 V, 3 looks, passed:
  `ENABLE=1 FLOW:=50% SOURCE_LEVEL=95% DESTINATION_LEVEL=25% wait=0.5 FAULT?0 DESTINATION_LEVEL=~ wait=0.2 PUMP_REQUEST?0 FAULT?1`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 542 pieces of copper track and 39 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 7 [Carbon resistor](../../items/components/carbon_resistor.md), 12 [Precision resistor](../../items/components/precision_resistor.md), 4 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 6 [Operational amplifier](../../items/components/operational_amplifier.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [OR chip](../../items/chips/ic_or.md), 2 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead SOURCE_LEVEL to screw 1, DESTINATION_LEVEL to screw 2, ENABLE to screw 3; PUMP_REQUEST to screw 5, SOURCE_LOW to screw 6, DESTINATION_FULL to screw 7, FAULT to screw 8 can be read there. Its relay module switches K1: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A tower tank filled out of a basin
- A chain of tanks across a factory

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
