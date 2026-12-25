# BP-016 Input conditioner

Makes one clean edge out of a contact that chatters, and tells when a level is neither high nor low.

| | |
|---|---|
| Identifier | `BP-016` |
| Kind | Electronic interfaces |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| RAW | in | 1 |
| CLEAN | out | 2 |
| VALID | out | 3 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Waits (`slow`) | 25 ms | 1 ms, 2.5 ms, 5 ms, 11 ms, 25 ms |
| Watches the level (`valid`) | yes | no, yes |

## Schematic

![Drawing of BP-016](img/bp-016.png)

Taken from the design desk, with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in RAW@1
out CLEAN@2
out VALID@3
r#13 RAW -
rp#11 RAW a
cf#4 a -
schmitt a b
schmitt b CLEAN
rp#14 + h
rp#13 h m
rp#13 m l
rp#14 l -
opamp o1 h RAW
opamp o2 RAW l
or o1 o2 VALID
```

## Dependencies

Built of components alone, no other blueprint is inside.

## Component list

11 components, 25 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 1 |
| [Precision resistor](../../items/components/precision_resistor.md) | 5 |
| [Film capacitor](../../items/components/film_capacitor.md) | 1 |
| [Operational amplifier](../../items/components/operational_amplifier.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |

## How it behaves

What is shorter than its time is lost: do not lead fast counts through it. An open input counts as low.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Chatter does not pass**, 10 V, 5 looks, passed:
  `RAW=0 wait=0.2 CLEAN?0 RAW^5 CLEAN?0 RAW=1 wait=0.1 CLEAN?1 RAW=0 wait=0.015 RAW=1 wait=0.02 CLEAN?1 RAW=0 wait=0.2 CLEAN?0`
- **Follows a steady level**, 10 V, 3 looks, passed:
  `RAW=1 wait=0.2 CLEAN?1 RAW=0 wait=0.2 CLEAN?0 RAW=~ wait=0.2 CLEAN?0`
- **Neither high nor low**, 10 V, 3 looks, passed:
  `RAW=1 VALID?1 RAW=5V VALID?0 RAW=0 VALID?1`
- **After a power cut**, 10 V, 3 looks, passed:
  `RAW=1 wait=0.2 CLEAN?1 off=1 wait=0.2 CLEAN?0 RAW=1 wait=0.2 CLEAN?1`

## Making the board

Laid out by itself it takes a board of 48 by 32 steps, with 126 pieces of copper track and 0 vias.

One board from the industrial electronics assembler: 1 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 1 [Carbon resistor](../../items/components/carbon_resistor.md), 5 [Precision resistor](../../items/components/precision_resistor.md), 1 [Film capacitor](../../items/components/film_capacitor.md), 2 [Operational amplifier](../../items/components/operational_amplifier.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [OR chip](../../items/chips/ic_or.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead RAW to screw 1; CLEAN to screw 2, VALID to screw 3 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Push buttons and limit switches
- The signal at the end of a long cable

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
