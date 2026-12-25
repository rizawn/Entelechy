# BP-049 Stall detector

Tells a motor that is stuck from one that is still starting, and from one that has no current.

| | |
|---|---|
| Identifier | `BP-049` |
| Kind | Time and order |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| SPEED | in | 1 |
| CURRENT | in | 2 |
| RUN | in | 3 |
| RESET | in | 4 |
| FAULT | out | 5 |
| TRIP | out | 6 |
| READY | out | 7 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Stands below, tenths of the scale (`slow`) | 1 | 1 to 8 |
| Draws much above, tenths of the scale (`heavy`) | 6 | 2 to 9 |
| Time to start (`grace`) | 5 s | 0.1 s, 1 s, 5 s, 11 s |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in SPEED@1
in CURRENT@2
in RUN@3
in RESET@4
out FAULT@5
out TRIP@6
out READY@7
r#11 SPEED -
r#11 CURRENT -
r#13 RUN -
r#13 RESET -
r#13 + p
ce#0 p -
schmitt p fresh
rp#2 + a
rp#2 a hi
rp#2 lo b
rp#2 b -
pot#1 lo ps hi
pot#6 lo ph hi
opamp still SPEED ps
opamp much ph CURRENT
and RUN still stuck
r#13 stuck t
ce#2 t -
d t stuck
schmitt t t1
schmitt t1 long
or RESET fresh clear
BP-011(wins=1,make=2) long clear FAULT fine
and long much jam
BP-011(wins=1,make=2) jam clear TRIP .
and fine fine READY
```

## Dependencies

Built with: [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-002 Inverter](bp-002-inverter.md).

## Component list

22 components, 44 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 6 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Precision resistor](../../items/components/precision_resistor.md) | 4 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 2 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 2 |

## How it behaves

TRIP: it is told to run, stands and draws much: take it off the line. FAULT: it is told to run and stands, whatever the reason, also when the speed sensor is cut off. Both stay until RESET. A motor nobody told to run is never stuck.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Starts in time**, 10 V, 5 looks, passed:
  `RUN=0 SPEED=0% CURRENT=0% wait=7 FAULT?0 READY?1 RUN=1 CURRENT=90% wait=4 FAULT?0 SPEED=25% CURRENT=30% wait=4 FAULT?0 TRIP?0`
- **Stuck**, 10 V, 8 looks, passed:
  `wait=0.3 RUN=1 SPEED=25% CURRENT=30% wait=1 SPEED=0% CURRENT=65% wait=3 TRIP?0 wait=4 TRIP?1 FAULT?1 READY?0 RUN=0 wait=0.5 TRIP?1 RESET^ TRIP?0 FAULT?0 READY?1`
- **It has no current**, 10 V, 2 looks, passed:
  `wait=0.3 RUN=1 SPEED=0% CURRENT=0% wait=7 FAULT?1 TRIP?0`
- **Sensor cut off**, 10 V, 2 looks, passed:
  `wait=0.3 RUN=1 SPEED=95% CURRENT=10% wait=1 SPEED=~ wait=7 FAULT?1 TRIP?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 303 pieces of copper track and 10 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 6 [Carbon resistor](../../items/components/carbon_resistor.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 4 [Precision resistor](../../items/components/precision_resistor.md), 2 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 2 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Signal diode](../../items/components/signal_diode.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [AND chip](../../items/chips/ic_and.md), 1 [OR chip](../../items/chips/ic_or.md), 2 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead SPEED to screw 1, CURRENT to screw 2, RUN to screw 3, RESET to screw 4; FAULT to screw 5, TRIP to screw 6, READY to screw 7 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A crusher with a stone too many
- A belt whose drive has slipped off

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
