# BP-023 Protection monitor

Watches volts and amperes of a machine and asks for a stop when they stay wrong.

| | |
|---|---|
| Identifier | `BP-023` |
| Kind | Industrial control |
| Required research | Stage 41, Industrial control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| VOLTAGE | in | 1 |
| CURRENT | in | 2 |
| ENABLE | in | 3 |
| RESET | in | 4 |
| WARNING | out | 5 |
| TRIP_REQUEST | out | 6 |
| READY | out | 7 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Least voltage, tenths of the scale (`volts`) | 5 | 1 to 9 |
| Most current, tenths of the scale (`amps`) | 8 | 2 to 9 |
| Waits (`delay`) | 1 s | 0.1 s, 1 s |

## Schematic

![Drawing of BP-023](img/bp-023.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in VOLTAGE@1
in CURRENT@2
in ENABLE@3
in RESET@4
out WARNING@5
out TRIP_REQUEST@6
out READY@7
r#11 VOLTAGE -
r#11 CURRENT -
r#13 ENABLE -
r#13 RESET -
rp#2 + a
rp#2 a hi
rp#2 lo b
rp#2 b -
pot#5 lo pv hi
pot#8 lo pa hi
pot#7 lo pw hi
rp#13 + z
rp#5 z -
opamp under VOLTAGE pv
opamp over pa CURRENT
opamp near pw CURRENT
opamp vok z VOLTAGE
opamp iok z CURRENT
BP-003(n=2,make=3) vok iok valid
BP-002(make=3) valid lost
BP-004(n=3,make=3) under over lost fault
r#13 fault t
ce#1 t -
d t fault
schmitt t t1
schmitt t1 long
BP-003(n=2,make=3) long ENABLE set
r#13 + p
ce#0 p -
schmitt p fresh
BP-002(make=3) fault well
BP-003(n=2,make=3) RESET well clear
BP-004(n=2,make=3) clear fresh res
BP-011(wins=1,make=2) set res TRIP_REQUEST calm
BP-004(n=2,make=3) near fault w
BP-003(n=2,make=3) w ENABLE WARNING
BP-003(n=3,make=3) ENABLE calm well READY
```

## Dependencies

Built with: [BP-003 AND](bp-003-and.md), [BP-002 Inverter](bp-002-inverter.md), [BP-004 OR](bp-004-or.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md).

## Component list

29 components, 64 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 6 |
| [Precision resistor](../../items/components/precision_resistor.md) | 6 |
| [Potentiometer 10 kilohm](../../items/components/potentiometer.md) | 3 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 5 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

It asks, it does not cut: TRIP_REQUEST has to lead to STOP of the machine or a contactor. Fuses and breakers stay necessary. A trip stays until RESET is pressed and the cause is gone.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **In order**, 10 V, 3 looks, passed:
  `ENABLE=1 VOLTAGE=55% CURRENT=5% wait=2 READY?1 WARNING?0 TRIP_REQUEST?0`
- **Too much current**, 10 V, 9 looks, passed:
  `ENABLE=1 VOLTAGE=55% CURRENT=5% wait=1 CURRENT=75% WARNING?1 TRIP_REQUEST?0 READY?1 CURRENT=85% wait=2 TRIP_REQUEST?1 READY?0 RESET=1 TRIP_REQUEST?1 RESET=0 CURRENT=5% wait=0.1 TRIP_REQUEST?1 RESET=1 TRIP_REQUEST?0 RESET=0 READY?1`
- **Too little voltage**, 10 V, 2 looks, passed:
  `ENABLE=1 VOLTAGE=55% CURRENT=5% wait=1 VOLTAGE=45% wait=2 TRIP_REQUEST?1 WARNING?1`
- **A short peak passes**, 10 V, 2 looks, passed:
  `ENABLE=1 VOLTAGE=55% CURRENT=5% wait=1 CURRENT=85% wait=0.3 CURRENT=5% wait=2 TRIP_REQUEST?0 READY?1`
- **Sensor cut off**, 10 V, 2 looks, passed:
  `ENABLE=1 VOLTAGE=55% CURRENT=5% wait=1 CURRENT=~ wait=2 TRIP_REQUEST?1 READY?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 453 pieces of copper track and 40 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 6 [Carbon resistor](../../items/components/carbon_resistor.md), 6 [Precision resistor](../../items/components/precision_resistor.md), 3 [Potentiometer 10 kilohm](../../items/components/potentiometer.md), 5 [Operational amplifier](../../items/components/operational_amplifier.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Signal diode](../../items/components/signal_diode.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead VOLTAGE to screw 1, CURRENT to screw 2, ENABLE to screw 3, RESET to screw 4; WARNING to screw 5, TRIP_REQUEST to screw 6, READY to screw 7 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A press that jams and draws too much
- A branch whose voltage sags

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
