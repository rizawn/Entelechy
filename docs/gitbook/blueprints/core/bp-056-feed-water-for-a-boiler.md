# BP-056 Feed water for a boiler

Keeps the water of a boiler between two marks and notices when the pump brings none.

| | |
|---|---|
| Identifier | `BP-056` |
| Kind | Machines and utilities |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| WATER | in | 1 |
| FLOW | in | 2 |
| SOURCE_OK | in | 3 |
| ENABLE | in | 4 |
| TRIP | in | 5 |
| RESET | in | 6 |
| FEED | out | 7 |
| LOW | out | 8 |
| DRY | out | 9 |
| FAULT | out | 10 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Feeds below, tenths (`low`) | 5 | 2 to 8 |
| Stops at, tenths (`high`) | 8 | 3 to 9 |

Feeding has to start below the level where it stops.

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in WATER@1
in FLOW@2
in SOURCE_OK@3
in ENABLE@4
in TRIP@5
in RESET@6
out FEED@7
out LOW@8
out DRY@9
out FAULT@10
r#11 FLOW -
r#13 SOURCE_OK +
r#13 TRIP -
r#13 RESET -
r#13 + p
ce#0 p -
schmitt p fresh
BP-018(low=5,high=8,mode=0) WATER ENABLE want wv wl .
and wl wv LOW
not TRIP free
not NOFLOW fine
BP-003(n=4,make=3) want SOURCE_OK free fine FEED
rp#10 + q
rp#5 q y
rp#6 y -
opamp still FLOW y
rp#10 + g
rp#6 g w
rp#7 w -
opamp gone WATER w
and gone ENABLE DRY
and FEED still idle
r#13 idle t
ce#2 t -
d t idle
schmitt t t1
schmitt t1 long
or RESET fresh clear
BP-011(wins=1,make=2) long clear NOFLOW .
not wv lost
or NOFLOW lost bad
and bad ENABLE FAULT
BP-020(kind=1) FEED
```

## Dependencies

Built with: [BP-018 Threshold with hysteresis](bp-018-threshold-with-hysteresis.md), [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

41 components, 74 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 10 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 3 |
| [Precision resistor](../../items/components/precision_resistor.md) | 12 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 5 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [Relay module](../../items/components/relay_board.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 2 |

## How it behaves

Feed pump at K1. It stops when nothing flows for five seconds and waits for RESET, so that no pump runs dry for hours. DRY means that hardly any water is left: lead it to whatever holds the fuel. TRIP holds the pump. The float and the safety valve of the boiler work without this board.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Between the marks**, 10 V, 9 looks, passed:
  `ENABLE=1 SOURCE_OK=1 FLOW=60% WATER=45% wait=0.5 FEED?1 K1?1 LOW?1 DRY?0 WATER=65% wait=0.2 FEED?1 LOW?0 WATER=85% wait=0.2 FEED?0 WATER=65% wait=0.2 FEED?0 FAULT?0`
- **Nothing flows**, 10 V, 6 looks, passed:
  `ENABLE=1 SOURCE_OK=1 FLOW=60% WATER=45% wait=0.5 FLOW=0% wait=3 FEED?1 wait=4 FEED?0 FAULT?1 FLOW=60% wait=1 FEED?0 RESET^ FEED?1 FAULT?0`
- **Trip, source, dry**, 10 V, 5 looks, passed:
  `ENABLE=1 SOURCE_OK=1 FLOW=60% WATER=45% wait=0.5 TRIP=1 FEED?0 TRIP=0 FEED?1 SOURCE_OK=0 FEED?0 FAULT?0 WATER=2% wait=0.2 DRY?1`
- **Sensor cut off**, 10 V, 3 looks, passed:
  `ENABLE=1 SOURCE_OK=1 FLOW=60% WATER=45% wait=0.5 WATER=~ wait=0.2 FEED?0 FAULT?1 DRY?1`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 575 pieces of copper track and 42 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 10 [Carbon resistor](../../items/components/carbon_resistor.md), 3 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 12 [Precision resistor](../../items/components/precision_resistor.md), 2 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 5 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Signal diode](../../items/components/signal_diode.md), 1 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [OR chip](../../items/chips/ic_or.md), 2 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead WATER to screw 1, FLOW to screw 2, SOURCE_OK to screw 3, ENABLE to screw 4, TRIP to screw 5, RESET to screw 6; FEED to screw 7, LOW to screw 8, DRY to screw 9, FAULT to screw 10 can be read there. Its relay module switches K1: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- One board for each boiler of a power house
- Behind BP-026 for the feed pump alone

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
