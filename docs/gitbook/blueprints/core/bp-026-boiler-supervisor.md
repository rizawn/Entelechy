# BP-026 Boiler supervisor

Keeps water and pressure of a boiler and asks for a stop when something is wrong.

| | |
|---|---|
| Identifier | `BP-026` |
| Kind | Factory intelligence |
| Required research | Stage 41, Industrial control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| WATER_LEVEL | in | 1 |
| TEMPERATURE | in | 2 |
| PRESSURE | in | 3 |
| FUEL_OK | in | 4 |
| ENABLE | in | 5 |
| WATER_FEED | out | 6 |
| FUEL_FEED | out | 7 |
| WARNING | out | 8 |
| SHUTDOWN | out | 9 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Feeds water at, tenths (`low`) | 5 | 2 to 8 |
| Stops feeding at, tenths (`high`) | 8 | 3 to 9 |
| Burns below this pressure, tenths (`press`) | 6 | 1 to 7 |
| Too hot at, tenths of the scale (`hot`) | 9 | 3 to 9 |

Feeding has to start below the level where it stops.

## Schematic

![Drawing of BP-026](img/bp-026.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in WATER_LEVEL@1
in TEMPERATURE@2
in PRESSURE@3
in FUEL_OK@4
in ENABLE@5
out WATER_FEED@6
out FUEL_FEED@7
out WARNING@8
out SHUTDOWN@9
r#13 FUEL_OK +
BP-018(low=5,high=8,mode=0) WATER_LEVEL ENABLE WATER_FEED wv wl .
BP-018(low=6,high=8,mode=0) PRESSURE ENABLE burn pv . .
BP-018(low=8,high=9,mode=1) TEMPERATURE ENABLE heat tv . .
rp#10 + q
rp#6 q y
rp#7 y -
opamp dry WATER_LEVEL y
BP-003(n=3,make=3) wv pv tv valid
BP-002(make=3) valid lost
BP-004(n=3,make=3) dry heat lost bad
r#13 bad t
ce#1 t -
d t bad
schmitt t t1
schmitt t1 long
r#13 + p
ce#0 p -
schmitt p fresh
BP-002(make=3) ENABLE idle
BP-004(n=2,make=3) idle fresh rest
BP-011(wins=1,make=2) long rest SHUTDOWN calm
BP-003(n=3,make=3) burn calm ENABLE FUEL_FEED
BP-002(make=3) FUEL_OK none
BP-004(n=3,make=3) wl none bad w
BP-003(n=2,make=3) w ENABLE WARNING
BP-020(kind=1) WATER_FEED
BP-020(kind=1) FUEL_FEED
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

70 components, 123 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 14 |
| [Precision resistor](../../items/components/precision_resistor.md) | 21 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 6 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 10 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 5 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [Relay module](../../items/components/relay_board.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 3 |
| [NAND chip](../../items/chips/ic_nand.md) | 4 |

## How it behaves

The safety valve and the float of the boiler stay what they are: this board cannot switch them off. After a stop ENABLE has to go low once.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **In order**, 10 V, 8 looks, passed:
  `ENABLE=1 FUEL_OK=1 WATER_LEVEL=65% TEMPERATURE=10% PRESSURE=55% wait=2 FUEL_FEED?1 K2?1 WATER_FEED?0 WARNING?0 SHUTDOWN?0 PRESSURE=85% wait=0.2 FUEL_FEED?0 WATER_LEVEL=45% wait=0.2 WATER_FEED?1 K1?1`
- **Runs dry**, 10 V, 6 looks, passed:
  `ENABLE=1 FUEL_OK=1 WATER_LEVEL=65% TEMPERATURE=10% PRESSURE=55% wait=1 WATER_LEVEL=3% wait=2 SHUTDOWN?1 FUEL_FEED?0 WATER_FEED?1 WATER_LEVEL=65% wait=0.5 SHUTDOWN?1 ENABLE=0 wait=0.5 ENABLE=1 wait=0.5 SHUTDOWN?0 FUEL_FEED?1`
- **Too hot**, 10 V, 2 looks, passed:
  `ENABLE=1 FUEL_OK=1 WATER_LEVEL=65% TEMPERATURE=10% PRESSURE=55% wait=1 TEMPERATURE=95% wait=2 SHUTDOWN?1 FUEL_FEED?0`
- **Fuel is short**, 10 V, 2 looks, passed:
  `ENABLE=1 FUEL_OK=0 WATER_LEVEL=65% TEMPERATURE=10% PRESSURE=55% wait=1 WARNING?1 SHUTDOWN?0`
- **Sensor cut off**, 10 V, 3 looks, passed:
  `ENABLE=1 FUEL_OK=1 WATER_LEVEL=65% TEMPERATURE=10% PRESSURE=55% wait=1 PRESSURE=~ wait=2 SHUTDOWN?1 FUEL_FEED?0 WARNING?1`
- **After a power cut**, 10 V, 2 looks, passed:
  `ENABLE=1 FUEL_OK=1 WATER_LEVEL=65% TEMPERATURE=10% PRESSURE=55% wait=1 off=1 ENABLE=1 FUEL_OK=1 WATER_LEVEL=65% TEMPERATURE=10% PRESSURE=55% wait=1 SHUTDOWN?0 FUEL_FEED?1`

## Making the board

Laid out by itself it takes a board of 110 by 76 steps, with 912 pieces of copper track and 68 vias.

One board from the industrial electronics assembler: 5 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 3 [Solder paste](../../items/materials/solder_paste.md), 14 [Carbon resistor](../../items/components/carbon_resistor.md), 21 [Precision resistor](../../items/components/precision_resistor.md), 6 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 10 [Operational amplifier](../../items/components/operational_amplifier.md), 5 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Signal diode](../../items/components/signal_diode.md), 2 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 3 [OR chip](../../items/chips/ic_or.md), 4 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead WATER_LEVEL to screw 1, TEMPERATURE to screw 2, PRESSURE to screw 3, FUEL_OK to screw 4, ENABLE to screw 5; WATER_FEED to screw 6, FUEL_FEED to screw 7, WARNING to screw 8, SHUTDOWN to screw 9 can be read there. Its relay modules switch K1 to K2: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Feed pump at K1, fuel arm at K2
- One lamp that says look here

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
