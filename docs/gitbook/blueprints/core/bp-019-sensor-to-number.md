# BP-019 Sensor to number

Turns the voltage of a sensor into a number of four bits, a few times a second.

| | |
|---|---|
| Identifier | `BP-019` |
| Kind | Electronic interfaces |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| SENSOR | in | 1 |
| DATA0 | out | 2 |
| DATA1 | out | 3 |
| DATA2 | out | 4 |
| DATA3 | out | 5 |
| VALID | out | 6 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Reads (`rate`) | 10 times a second | every 2 s, every second, 2 times a second, 5 times a second, 10 times a second, 20 times a second, 50 times a second, 100 times a second, 200 times a second |

## Schematic

![Drawing of BP-019](img/bp-019.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in SENSOR@1
out DATA0@2
out DATA1@3
out DATA2@4
out DATA3@5
out VALID@6
r#11 SENSOR -
opamp b b SENSOR
ic_adc b d0 d1 d2 d3
clock#4 c
BP-013(n=4,make=4) d0 d1 d2 d3 c + - DATA0 DATA1 DATA2 DATA3
BP-004(n=4,make=3) DATA0 DATA1 DATA2 DATA3 some
BP-003(n=4,make=3) DATA0 DATA1 DATA2 DATA3 all
BP-002(make=3) all less
BP-003(n=2,make=3) some less VALID
```

## Dependencies

Built with: [BP-013 Register](bp-013-register.md), [BP-004 OR](bp-004-or.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md).

## Component list

8 components, 34 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 1 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 1 |
| [Converter chip, analog to digital](../../items/chips/ic_adc.md) | 1 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Register chip, 4 bits](../../items/chips/ic_register.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |

## How it behaves

DATA is the voltage in sixteenths of the supply: 1 at nothing, 8 just above the middle, 14 at the end of the scale. VALID is low at 0 (no sensor) and at 15 (more than a sensor can give).

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **From end to end**, 10 V, 6 looks, passed:
  `settle=0.6 SENSOR=0% DATA?1 VALID?1 SENSOR=53% DATA?8 VALID?1 SENSOR=100% DATA?14 VALID?1`
- **Out of range**, 10 V, 5 looks, passed:
  `settle=0.6 SENSOR=0V DATA?0 VALID?0 SENSOR=9.8V DATA?15 VALID?0 SENSOR=~ VALID?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 199 pieces of copper track and 7 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Converter chip, analog to digital](../../items/chips/ic_adc.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 1 [Register chip, 4 bits](../../items/chips/ic_register.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead SENSOR to screw 1; DATA0 to screw 2, DATA1 to screw 3, DATA2 to screw 4, DATA3 to screw 5, VALID to screw 6 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A level for a comparator or a computer
- Shows a temperature as a figure

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
