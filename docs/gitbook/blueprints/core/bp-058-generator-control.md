# BP-058 Generator control

Holds the speed of an engine and its generator while the load changes, and says when the engine can give no more.

| | |
|---|---|
| Identifier | `BP-058` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| SPEED | in | 1 |
| LOAD | in | 2 |
| READY | in | 3 |
| ENABLE | in | 4 |
| GOVERNOR | out | 5 |
| AT_SPEED | out | 6 |
| LIMIT | out | 7 |
| HEAVY | out | 8 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Speed, tenths of the scale of the sensor (`speed`) | 5 | 1 to 8 |
| Load is high above, tenths (`heavy`) | 8 | 2 to 9 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in SPEED@1
in LOAD@2
in READY@3
in ENABLE@4
out GOVERNOR@5
out AT_SPEED@6
out LIMIT@7
out HEAVY@8
r#13 READY +
r#13 ENABLE -
and READY ENABLE go
rp#2 + a
rp#2 a hi
rp#2 lo b
rp#2 b -
pot#5 lo asked hi
opamp want want asked
BP-048(band=1) want SPEED go GOVERNOR AT_SPEED LIMIT
BP-018(low=7,high=8,mode=1) LOAD ENABLE HEAVY . . .
```

## Dependencies

Built with: [BP-048 Two belts at one speed](bp-048-two-belts-at-one-speed.md), [BP-003 AND](bp-003-and.md), [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md).

## Component list

62 components, 115 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 12 |
| [Precision resistor](../../items/components/precision_resistor.md) | 19 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 3 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 12 |
| [Film capacitor](../../items/components/film_capacitor.md) | 1 |
| [Signal relay 12 V](../../items/components/signal_relay.md) | 1 |
| [NPN transistor](../../items/components/npn_transistor.md) | 1 |
| [Signal diode](../../items/components/signal_diode.md) | 2 |
| [N-channel MOSFET](../../items/components/nmos_transistor.md) | 1 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [AND chip](../../items/chips/ic_and.md) | 3 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 2 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |

## How it behaves

GOVERNOR leads to SPEED of a governor drive, its STEAM to READY, against a steam engine or turbine; other engines cannot be told a speed. LIMIT: it gives all it has for five seconds and the speed is still low, or the speed is not known. It makes no power: more steam does. At a stop the governor is told nothing and closes.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Holds the speed**, 10 V, 6 looks, passed:
  `ENABLE=1 READY=1 LOAD=10% SPEED=50% wait=1 AT_SPEED?1 LIMIT?0 HEAVY?0 GOVERNOR?>0.5V SPEED=65% wait=6 GOVERNOR?<2V AT_SPEED?0`
- **More than the engine has**, 10 V, 3 looks, passed:
  `ENABLE=1 READY=1 LOAD=95% SPEED=2% wait=0.5 HEAVY?1 wait=25 GOVERNOR?>9V LIMIT?1`
- **Speed unknown, not ready**, 10 V, 4 looks, passed:
  `ENABLE=1 READY=1 LOAD=10% SPEED=50% wait=1 SPEED=~ wait=0.3 GOVERNOR?<0.5V LIMIT?1 SPEED=50% READY=0 wait=0.3 GOVERNOR?<0.5V LIMIT?0`

## Making the board

Laid out by itself it takes a board of 110 by 76 steps, with 762 pieces of copper track and 54 vias.

One board from the industrial electronics assembler: 5 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 3 [Solder paste](../../items/materials/solder_paste.md), 12 [Carbon resistor](../../items/components/carbon_resistor.md), 19 [Precision resistor](../../items/components/precision_resistor.md), 3 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 12 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Film capacitor](../../items/components/film_capacitor.md), 1 [Signal relay 12 V](../../items/components/signal_relay.md), 1 [NPN transistor](../../items/components/npn_transistor.md), 2 [Signal diode](../../items/components/signal_diode.md), 1 [N-channel MOSFET](../../items/components/nmos_transistor.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 3 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [NAND chip](../../items/chips/ic_nand.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead SPEED to screw 1, LOAD to screw 2, READY to screw 3, ENABLE to screw 4; GOVERNOR to screw 5, AT_SPEED to screw 6, LIMIT to screw 7, HEAVY to screw 8 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Keeps 50 hertz while machines come and go
- Tells BP-060 to switch something off

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
