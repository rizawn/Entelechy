# BP-048 Two belts at one speed

Measures how fast the first belt runs and turns the drive of the second until it runs as fast.

| | |
|---|---|
| Identifier | `BP-048` |
| Kind | Time and order |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| SPEED_A | in | 1 |
| SPEED_B | in | 2 |
| ENABLE | in | 3 |
| DRIVE | out | 4 |
| IN_STEP | out | 5 |
| FAULT | out | 6 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| In step within (`band`) | 6 % | 3 %, 6 %, 13 % |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in SPEED_A@1
in SPEED_B@2
in ENABLE@3
out DRIVE@4
out IN_STEP@5
out FAULT@6
r#11 SPEED_A -
r#11 SPEED_B -
r#13 ENABLE -
rp#13 + z
rp#5 z -
opamp va z SPEED_A
opamp vb z SPEED_B
BP-003(n=3,make=3) va vb ENABLE go
not go rest
rp#19 SPEED_B m
cf#3 sum m
opamp sum m SPEED_A
r#7 sum m1
relay + m1 m . k
npn b k -
r#8 go b
d k +
r#10 sum o
nmos rest o -
opamp DRIVE DRIVE o
opamp a1 a1 SPEED_A
rp#11 a1 h
rp#18 + h
rp#11 a1 l
rp#18 l -
opamp below SPEED_B h
opamp above l SPEED_B
BP-003(n=3,make=3) below above go IN_STEP
rp#5 + f
rp#11 f -
opamp full f DRIVE
not above slow
BP-003(n=3,make=3) full slow go weak
nand va vb lost
and lost ENABLE cut
or weak cut bad
r#13 bad t
ce#2 t -
d t bad
schmitt t t1
schmitt t1 long
or long cut FAULT
```

## Dependencies

Built with: [BP-003 AND](bp-003-and.md).

## Component list

37 components, 77 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 7 |
| [Precision resistor](../../items/components/precision_resistor.md) | 9 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 8 |
| [Film capacitor](../../items/components/film_capacitor.md) | 1 |
| [Signal relay 12 V](../../items/components/signal_relay.md) | 1 |
| [NPN transistor](../../items/components/npn_transistor.md) | 1 |
| [Signal diode](../../items/components/signal_diode.md) | 2 |
| [N-channel MOSFET](../../items/components/nmos_transistor.md) | 1 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |

## How it behaves

Only for a motor behind a motor drive: DRIVE leads to its S. A motor straight on the line cannot be told a speed. Both speed sensors need the same scale. It takes a few seconds. FAULT: a sensor is cut off, or the drive gives all it has for five seconds and the second belt is still slow. It never drives without a reading.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Too slow, too fast**, 10 V, 7 looks, passed:
  `ENABLE=1 SPEED_A=50% SPEED_B=50% wait=1 IN_STEP?1 FAULT?0 SPEED_B=30% wait=1 IN_STEP?0 DRIVE?>6V SPEED_B=70% wait=4 DRIVE?<4V IN_STEP?0 FAULT?0`
- **The second belt is stuck**, 10 V, 3 looks, passed:
  `ENABLE=1 SPEED_A=60% SPEED_B=0% wait=1.5 FAULT?0 wait=8 FAULT?1 DRIVE?>9V`
- **Sensor cut off**, 10 V, 4 looks, passed:
  `ENABLE=1 SPEED_A=50% SPEED_B=40% wait=1 DRIVE?>4V SPEED_B=~ wait=0.3 DRIVE?<0.5V FAULT?1 SPEED_B=40% wait=0.3 FAULT?0`
- **Switched off**, 10 V, 3 looks, passed:
  `ENABLE=1 SPEED_A=50% SPEED_B=40% wait=1 ENABLE=0 wait=0.2 DRIVE?<0.5V FAULT?0 IN_STEP?0`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 472 pieces of copper track and 14 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 7 [Carbon resistor](../../items/components/carbon_resistor.md), 9 [Precision resistor](../../items/components/precision_resistor.md), 8 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Film capacitor](../../items/components/film_capacitor.md), 1 [Signal relay 12 V](../../items/components/signal_relay.md), 1 [NPN transistor](../../items/components/npn_transistor.md), 2 [Signal diode](../../items/components/signal_diode.md), 1 [N-channel MOSFET](../../items/components/nmos_transistor.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 2 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [NAND chip](../../items/chips/ic_nand.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead SPEED_A to screw 1, SPEED_B to screw 2, ENABLE to screw 3; DRIVE to screw 4, IN_STEP to screw 5, FAULT to screw 6 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Belts that hand pieces over
- A mill that follows the belt before it

## Used in

[BP-058 Generator control](bp-058-generator-control.md)

[All blueprints](README.md)
