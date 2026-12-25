# BP-024 Water level control

Keeps a tank between two levels: starts the pump at the lower one and stops it at the upper one.

| | |
|---|---|
| Identifier | `BP-024` |
| Kind | Industrial control |
| Required research | Stage 41, Industrial control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| TANK_LEVEL | in | 1 |
| SOURCE_OK | in | 2 |
| AUTO | in | 3 |
| STOP | in | 4 |
| PUMP_REQUEST | out | 5 |
| LOW_WARNING | out | 6 |
| FAULT | out | 7 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Starts at, tenths of the tank (`low`) | 3 | 1 to 8 |
| Stops at, tenths of the tank (`high`) | 8 | 2 to 9 |

The pump has to start below the level where it stops.

## Schematic

![Drawing of BP-024](img/bp-024.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in TANK_LEVEL@1
in SOURCE_OK@2
in AUTO@3
in STOP@4
out PUMP_REQUEST@5
out LOW_WARNING@6
out FAULT@7
r#13 SOURCE_OK +
r#13 AUTO -
r#13 STOP -
BP-002(make=3) STOP ns
BP-003(n=3,make=3) AUTO SOURCE_OK ns en
BP-018(low=3,high=8,mode=0) TANK_LEVEL en PUMP_REQUEST v below .
BP-003(n=2,make=3) below v LOW_WARNING
BP-002(make=3) v nv
BP-003(n=2,make=3) AUTO nv FAULT
BP-020(kind=1) PUMP_REQUEST
```

## Dependencies

Built with: [BP-002 Inverter](bp-002-inverter.md), [BP-003 AND](bp-003-and.md), [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

26 components, 54 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 7 |
| [Precision resistor](../../items/components/precision_resistor.md) | 6 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 3 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Relay module](../../items/components/relay_board.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

Without a reading it stops the pump and raises FAULT. It asks for the pump; without current, water or an open valve nothing flows. Its inputs are pulled to a known side, so that a cut cable means STOP and not RUN.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Fills once and waits**, 10 V, 9 looks, passed:
  `AUTO=1 SOURCE_OK=1 TANK_LEVEL=25% wait=0.5 PUMP_REQUEST?1 K1?1 LOW_WARNING?1 TANK_LEVEL=55% wait=0.2 PUMP_REQUEST?1 LOW_WARNING?0 TANK_LEVEL=85% wait=0.2 PUMP_REQUEST?0 K1?0 TANK_LEVEL=55% wait=0.2 PUMP_REQUEST?0 FAULT?0`
- **Sensor cut off**, 10 V, 4 looks, passed:
  `AUTO=1 SOURCE_OK=1 TANK_LEVEL=25% wait=0.5 K1?1 TANK_LEVEL=~ wait=0.2 PUMP_REQUEST?0 K1?0 FAULT?1`
- **No water at the source**, 10 V, 2 looks, passed:
  `AUTO=1 SOURCE_OK=0 TANK_LEVEL=25% wait=0.5 PUMP_REQUEST?0 SOURCE_OK=~ wait=0.2 PUMP_REQUEST?1`
- **Stop, and by hand**, 10 V, 5 looks, passed:
  `AUTO=1 SOURCE_OK=1 TANK_LEVEL=25% wait=0.5 PUMP_REQUEST?1 STOP=1 wait=0.1 PUMP_REQUEST?0 STOP=0 wait=0.1 PUMP_REQUEST?1 AUTO=0 wait=0.1 PUMP_REQUEST?0 FAULT?0`
- **After a power cut**, 10 V, 2 looks, passed:
  `AUTO=1 SOURCE_OK=1 TANK_LEVEL=25% wait=0.5 K1?1 off=1 AUTO=1 SOURCE_OK=1 TANK_LEVEL=25% wait=0.5 K1?1`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 330 pieces of copper track and 18 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 7 [Carbon resistor](../../items/components/carbon_resistor.md), 6 [Precision resistor](../../items/components/precision_resistor.md), 2 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 3 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Relay module](../../items/components/relay_board.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead TANK_LEVEL to screw 1, SOURCE_OK to screw 2, AUTO to screw 3, STOP to screw 4; PUMP_REQUEST to screw 5, LOW_WARNING to screw 6, FAULT to screw 7 can be read there. Its relay module switches K1: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A pump through a contactor at K1
- Feed water for boilers
- Cooling water for the crystal grower

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
