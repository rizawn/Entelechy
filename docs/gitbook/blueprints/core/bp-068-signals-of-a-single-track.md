# BP-068 Signals of a single track

Two trains want over the same piece of track from both ends: only one signal ever shows clear.

| | |
|---|---|
| Identifier | `BP-068` |
| Kind | Works and railway |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| ASK_A | in | 1 |
| ASK_B | in | 2 |
| OCCUPIED | in | 3 |
| VALID | in | 4 |
| ROUTE_A | in | 5 |
| ROUTE_B | in | 6 |
| STOP | in | 7 |
| SIGNAL_A | out | 8 |
| SIGNAL_B | out | 9 |
| DANGER | out | 10 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in ASK_A@1
in ASK_B@2
in OCCUPIED@3
in VALID@4
in ROUTE_A@5
in ROUTE_B@6
in STOP@7
out SIGNAL_A@8
out SIGNAL_B@9
out DANGER@10
r#13 ASK_A -
r#13 ASK_B -
r#13 OCCUPIED +
r#13 VALID -
r#13 ROUTE_A -
r#13 ROUTE_B -
r#13 STOP +
r#13 + p
ce#0 p -
schmitt p fresh
clock#8 c
not VALID nv
BP-004(n=4,make=3) OCCUPIED nv STOP fresh clear
not SIGNAL_A na
not SIGNAL_B nb
or SIGNAL_A last_a sa
and sa nb da
dff da c fresh last_a .
nand last_a ASK_B way_a
or way_a SIGNAL_A may_a
BP-003(n=4,make=3) ASK_A ROUTE_A nb may_a go_a
not go_a no_a
BP-003(n=4,make=3) ASK_B ROUTE_B na no_a go_b
dff go_a c clear SIGNAL_A .
dff go_b c clear SIGNAL_B .
nor SIGNAL_A SIGNAL_B DANGER
BP-020(kind=1) SIGNAL_A
BP-020(kind=1) SIGNAL_B
```

## Dependencies

Built with: [BP-004 OR](bp-004-or.md), [BP-003 AND](bp-003-and.md), [BP-020 Relay driver](bp-020-relay-driver.md).

## Component list

24 components, 60 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 10 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Relay module](../../items/components/relay_board.md) | 2 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 2 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |
| [NOR chip](../../items/chips/ic_nor.md) | 1 |

## How it behaves

A rail signal shows clear only while it has its 24 V: lead them over K1 for side A and K2 for side B. Without current, without a reading or with a switch set the other way both show danger. The signal that is clear falls back as soon as the train is on the track; the next is decided when the track is free again. ROUTE_A and ROUTE_B tell that the switches lie right for that side.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **One side**, 10 V, 7 looks, passed:
  `VALID=1 OCCUPIED=0 STOP=0 ROUTE_A=1 ROUTE_B=1 wait=0.3 DANGER?1 ASK_A=1 SIGNAL_A?1 K1?1 SIGNAL_B?0 OCCUPIED=1 SIGNAL_A?0 K1?0 ASK_A=0 OCCUPIED=0 DANGER?1`
- **Both sides**, 10 V, 8 looks, passed:
  `VALID=1 OCCUPIED=0 STOP=0 ROUTE_A=1 ROUTE_B=1 wait=0.3 ASK_A=1 ASK_B=1 SIGNAL_A?1 SIGNAL_B?0 OCCUPIED=1 wait=0.2 SIGNAL_A?0 SIGNAL_B?0 OCCUPIED=0 SIGNAL_B?1 SIGNAL_A?0 OCCUPIED=1 wait=0.2 OCCUPIED=0 SIGNAL_A?1 SIGNAL_B?0`
- **Switches the other way**, 10 V, 3 looks, passed:
  `VALID=1 OCCUPIED=0 STOP=0 ROUTE_A=0 ROUTE_B=1 wait=0.3 ASK_A=1 DANGER?1 ROUTE_A=1 SIGNAL_A?1 ROUTE_A=0 SIGNAL_A?0`
- **Always the safe side**, 10 V, 7 looks, passed:
  `VALID=1 OCCUPIED=0 STOP=0 ROUTE_A=1 ROUTE_B=1 wait=0.3 ASK_A=1 SIGNAL_A?1 VALID=~ wait=0.1 DANGER?1 VALID=1 SIGNAL_A?1 OCCUPIED=~ wait=0.1 DANGER?1 OCCUPIED=0 SIGNAL_A?1 STOP=~ wait=0.1 DANGER?1 K1?0`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 423 pieces of copper track and 24 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 10 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 2 [Relay module](../../items/components/relay_board.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [OR chip](../../items/chips/ic_or.md), 2 [AND chip](../../items/chips/ic_and.md), 2 [D flip-flop chip](../../items/chips/ic_flipflop.md), 1 [NAND chip](../../items/chips/ic_nand.md), 1 [NOR chip](../../items/chips/ic_nor.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead ASK_A to screw 1, ASK_B to screw 2, OCCUPIED to screw 3, VALID to screw 4, ROUTE_A to screw 5, ROUTE_B to screw 6, STOP to screw 7; SIGNAL_A to screw 8, SIGNAL_B to screw 9, DANGER to screw 10 can be read there. Its relay modules switch K1 to K2: the current of a machine goes in and out there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A passing place
- The way in and out of a station

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
