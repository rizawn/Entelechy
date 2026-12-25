# BP-059 Battery charging

Charges a battery when it is low, stops when it is full and never from a source that does not fit.

| | |
|---|---|
| Identifier | `BP-059` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| CHARGE_LEVEL | in | 1 |
| VOLTAGE | in | 2 |
| CURRENT | in | 3 |
| ENABLE | in | 4 |
| RESET | in | 5 |
| CHARGE | out | 6 |
| FULL | out | 7 |
| SOURCE_BAD | out | 8 |
| FAULT | out | 9 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Charges below, tenths (`low`) | 4 | 1 to 8 |
| Full at, tenths (`high`) | 9 | 2 to 9 |
| Least voltage of the source, tenths (`least`) | 3 | 1 to 8 |
| Highest voltage, tenths (`most`) | 6 | 2 to 9 |
| Most current, tenths (`amps`) | 8 | 2 to 9 |

Charging has to start below full.

The least voltage has to be below the highest.

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in CHARGE_LEVEL@1
in VOLTAGE@2
in CURRENT@3
in ENABLE@4
in RESET@5
out CHARGE@6
out FULL@7
out SOURCE_BAD@8
out FAULT@9
r#11 VOLTAGE -
r#11 CURRENT -
r#13 RESET -
r#13 + p
ce#0 p -
schmitt p fresh
BP-018(low=4,high=9,mode=0) CHARGE_LEVEL ENABLE want bv . FULL
rp#2 + a
rp#2 a hi
rp#2 lo b
rp#2 b -
pot#3 lo pl hi
pot#6 lo pm hi
pot#8 lo pa hi
opamp under VOLTAGE pl
opamp above pm VOLTAGE
opamp much pa CURRENT
rp#13 + z
rp#5 z -
opamp ci z CURRENT
or under above off
and off ENABLE SOURCE_BAD
not off fits
not TRIPPED calm
BP-003(n=5,make=3) want fits calm ci bv CHARGE
and much ENABLE heavy
r#13 heavy t
ce#1 t -
d t heavy
schmitt t t1
schmitt t1 long
or RESET fresh clear
BP-011(wins=1,make=2) long clear TRIPPED .
nand bv ci lost
or TRIPPED lost bad
and bad ENABLE FAULT
BP-020(kind=1) CHARGE
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

47 components, 93 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 9 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 3 |
| [Precision resistor](../../items/components/precision_resistor.md) | 12 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 5 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 7 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [Relay module](../../items/components/relay_board.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [NAND chip](../../items/chips/ic_nand.md) | 3 |

## How it behaves

The contactor before the charger hangs at K1. CHARGE_LEVEL is a level sensor at the battery, VOLTAGE and CURRENT are measured at the charger's line. A wrong voltage only makes it wait. Too much current for a second stops it until RESET. The charger limits the battery's current by itself.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Low, full, between**, 10 V, 7 looks, passed:
  `ENABLE=1 VOLTAGE=45% CURRENT=20% CHARGE_LEVEL=35% wait=0.5 CHARGE?1 K1?1 CHARGE_LEVEL=65% wait=0.2 CHARGE?1 CHARGE_LEVEL=95% wait=0.2 CHARGE?0 FULL?1 CHARGE_LEVEL=65% wait=0.2 CHARGE?0 FAULT?0`
- **A source that does not fit**, 10 V, 6 looks, passed:
  `ENABLE=1 VOLTAGE=25% CURRENT=0% CHARGE_LEVEL=35% wait=0.5 CHARGE?0 SOURCE_BAD?1 VOLTAGE=65% wait=0.2 CHARGE?0 SOURCE_BAD?1 VOLTAGE=45% wait=0.2 CHARGE?1 SOURCE_BAD?0`
- **Too much current**, 10 V, 6 looks, passed:
  `ENABLE=1 VOLTAGE=45% CURRENT=20% CHARGE_LEVEL=35% wait=0.5 CURRENT=85% wait=0.5 CHARGE?1 wait=1.5 CHARGE?0 FAULT?1 CURRENT=0% wait=1 CHARGE?0 RESET^ CHARGE?1 FAULT?0`
- **Sensor cut off**, 10 V, 2 looks, passed:
  `ENABLE=1 VOLTAGE=45% CURRENT=20% CHARGE_LEVEL=35% wait=0.5 CHARGE_LEVEL=~ wait=0.2 CHARGE?0 FAULT?1`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 658 pieces of copper track and 34 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 9 [Carbon resistor](../../items/components/carbon_resistor.md), 3 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 12 [Precision resistor](../../items/components/precision_resistor.md), 5 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 7 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Signal diode](../../items/components/signal_diode.md), 1 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [OR chip](../../items/chips/ic_or.md), 3 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead CHARGE_LEVEL to screw 1, VOLTAGE to screw 2, CURRENT to screw 3, ENABLE to screw 4, RESET to screw 5; CHARGE to screw 6, FULL to screw 7, SOURCE_BAD to screw 8, FAULT to screw 9 can be read there. Its relay module switches K1: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A bank that carries the works over the night
- Charging only while the turbine has power to spare

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
