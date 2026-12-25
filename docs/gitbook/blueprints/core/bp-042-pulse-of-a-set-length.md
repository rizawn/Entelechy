# BP-042 Pulse of a set length

However long the trigger lasts, what comes out is as long as you set it.

| | |
|---|---|
| Identifier | `BP-042` |
| Kind | Time and order |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| TRIGGER | in | 1 |
| WIDTH | in | 2 |
| PULSE | out | 3 |
| REST | out | 4 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Length (`width`) | 1 s | 0.1 s, 1 s, 5 s, 10 s, 47 s, 100 s |
| A trigger during the pulse (`again`) | is ignored | is ignored, makes it longer |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in TRIGGER@1
in WIDTH@2
out PULSE@3
out REST@4
r#13 TRIGGER -
rp#8 + WIDTH
rp#9 WIDTH -
r#13 + p
ce#0 p -
schmitt p fresh
schmitt TRIGGER s
schmitt s go
dff + go over PULSE REST
rp#17 PULSE t
ce#1 t -
opamp up WIDTH t
r#10 up up1
c#3 up1 -
schmitt up1 up2
schmitt up2 late
or late fresh over
r#0 t u
power_mosfet REST u -
```

## Dependencies

Built of components alone, no other blueprint is inside.

## Component list

15 components, 28 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 4 |
| [Precision resistor](../../items/components/precision_resistor.md) | 3 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 1 |
| [Ceramic capacitor](../../items/components/ceramic_capacitor.md) | 1 |
| [Power MOSFET](../../items/components/power_mosfet.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |

## How it behaves

It begins when TRIGGER rises; a trigger that stays high gives one pulse. The length is right within a tenth. WIDTH may stay free; a voltage there changes the length: 1 V a tenth of it, 9 V more than double.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **One trigger**, 10 V, 9 looks, passed:
  `WIDTH=~ wait=0.3 PULSE?0 TRIGGER=1 PULSE?1 wait=0.6 PULSE?1 wait=0.7 PULSE?0 wait=1 PULSE?0 REST?1 TRIGGER=0 wait=0.2 PULSE?0 TRIGGER^ PULSE?1 burnt?0`
- **A second one during the pulse**, 10 V, 2 looks, passed:
  `WIDTH=~ wait=0.3 TRIGGER^ wait=0.6 TRIGGER^ PULSE?1 wait=0.6 PULSE?0`
- **Length by voltage**, 10 V, 4 looks, passed:
  `WIDTH=2V wait=0.3 TRIGGER^ PULSE?1 wait=0.3 PULSE?0 WIDTH=9V TRIGGER^ wait=1.6 PULSE?1 wait=1.6 PULSE?0`
- **After a power cut**, 10 V, 2 looks, passed:
  `WIDTH=~ wait=0.3 TRIGGER^ PULSE?1 off=1 wait=0.5 PULSE?0`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 188 pieces of copper track and 5 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 4 [Carbon resistor](../../items/components/carbon_resistor.md), 3 [Precision resistor](../../items/components/precision_resistor.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Ceramic capacitor](../../items/components/ceramic_capacitor.md), 1 [Power MOSFET](../../items/components/power_mosfet.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [D flip-flop chip](../../items/chips/ic_flipflop.md), 1 [OR chip](../../items/chips/ic_or.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead TRIGGER to screw 1, WIDTH to screw 2; PULSE to screw 3, REST to screw 4 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Opens a valve for five seconds for each batch
- Makes a short signal long enough to be seen

## Used in

[BP-045 Timetable for a machine](bp-045-timetable-for-a-machine.md)

[All blueprints](README.md)
