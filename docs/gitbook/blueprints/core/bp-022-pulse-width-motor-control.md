# BP-022 Pulse width motor control

Switches a motor on and off many times a second. The share of the time it is on sets its speed.

| | |
|---|---|
| Identifier | `BP-022` |
| Kind | Industrial control |
| Required research | Stage 41, Industrial control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| SPEED | in | 1 |
| ENABLE | in | 2 |
| DRIVE | out | 3 |
| SMOOTH | out | 4 |
| MOTOR | both | 5 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pulses a second (`pace`) | 33 | 72, 33 |

## Schematic

![Drawing of BP-022](img/bp-022.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in SPEED@1
in ENABLE@2
out DRIVE@3
out SMOOTH@4
io MOTOR@5
r#13 SPEED -
r#13 ENABLE -
schmitt o q
rp#11 q o
cf#4 o -
rp#11 SPEED m
rp#11 + m1
rp#4 m1 m
rp#4 m m2
rp#11 m2 -
opamp c1 o m
r#16 c1 m
rp#13 + z
rp#5 z -
opamp some z SPEED
BP-003(n=3,make=3) c1 some ENABLE DRIVE
r#3 DRIVE g
r#13 g -
power_mosfet g MOTOR -
power_diode MOTOR +
rp#11 DRIVE slow
ce#1 slow -
opamp SMOOTH SMOOTH slow
```

## Dependencies

Built with: [BP-003 AND](bp-003-and.md).

## Component list

23 components, 34 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 5 |
| [Precision resistor](../../items/components/precision_resistor.md) | 9 |
| [Film capacitor](../../items/components/film_capacitor.md) | 1 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 3 |
| [Power MOSFET](../../items/components/power_mosfet.md) | 1 |
| [Power diode](../../items/components/power_diode.md) | 1 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |

## How it behaves

SPEED goes from 0 to 10 V; below half a volt it stands. MOTOR pulls to minus: the motor hangs between it and plus.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Share of the time**, 10 V, 3 looks, passed:
  `ENABLE=1 SPEED=5V wait=0.3 DRIVE?50% SPEED=2.5V wait=0.1 DRIVE?25% SPEED=7.5V wait=0.1 DRIVE?75%`
- **Nothing and everything**, 10 V, 2 looks, passed:
  `ENABLE=1 SPEED=0V wait=0.2 DRIVE?0% SPEED=10V wait=0.2 DRIVE?100%`
- **Not enabled it stands**, 10 V, 2 looks, passed:
  `ENABLE=1 SPEED=5V wait=0.2 ENABLE=0 DRIVE?0% ENABLE=~ DRIVE?0%`
- **Smooth for a drive**, 10 V, 2 looks, passed:
  `ENABLE=1 SPEED=5V wait=1 SMOOTH?4..6V ENABLE=0 wait=1 SMOOTH?<0.3V`
- **Works a load**, 10 V, 4 looks, passed:
  `ENABLE=1 SPEED=10V pull=MOTOR:10 wait=0.2 MOTOR?<0.5V I?0.8..1.2 ENABLE=0 wait=0.1 MOTOR?>9V burnt?0`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 218 pieces of copper track and 2 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 5 [Carbon resistor](../../items/components/carbon_resistor.md), 9 [Precision resistor](../../items/components/precision_resistor.md), 1 [Film capacitor](../../items/components/film_capacitor.md), 3 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Power MOSFET](../../items/components/power_mosfet.md), 1 [Power diode](../../items/components/power_diode.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [AND chip](../../items/chips/ic_and.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead SPEED to screw 1, ENABLE to screw 2, MOTOR to screw 5; DRIVE to screw 3, SMOOTH to screw 4 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A small motor or a lamp on the board, up to 3 A
- SMOOTH leads to S of a motor drive: speed with an enable and a soft start

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
