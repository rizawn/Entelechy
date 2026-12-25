# BP-046 Who may go first

Four want the same thing. One gets it and keeps it until it lets go, then the next.

| | |
|---|---|
| Identifier | `BP-046` |
| Kind | Time and order |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| REQUEST0 | in | 1 |
| REQUEST1 | in | 2 |
| REQUEST2 | in | 3 |
| REQUEST3 | in | 4 |
| READY | in | 5 |
| GRANT0 | out | 6 |
| GRANT1 | out | 7 |
| GRANT2 | out | 8 |
| GRANT3 | out | 9 |
| BUSY | out | 10 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Order (`way`) | in turns | in turns, fixed ranks |
| Longest (`limit`) | no limit | no limit, 1 s, 5 s, 11 s, 52 s |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in REQUEST0@1
in REQUEST1@2
in REQUEST2@3
in REQUEST3@4
in READY@5
out GRANT0@6
out GRANT1@7
out GRANT2@8
out GRANT3@9
out BUSY@10
r#13 REQUEST0 -
r#13 REQUEST1 -
r#13 REQUEST2 -
r#13 REQUEST3 -
r#13 READY +
clock#8 c
r#13 + p
ce#0 p -
schmitt p fresh
ic_decoder a b - + y0 y1 y2 y3 . . . .
and y0 REQUEST0 h0
and y1 REQUEST1 h1
and y2 REQUEST2 h2
and y3 REQUEST3 h3
BP-004(n=4,make=3) h0 h1 h2 h3 owned
and h0 READY GRANT0
and h1 READY GRANT1
and h2 READY GRANT2
and h3 READY GRANT3
and owned READY BUSY
not owned free
BP-014(n=2,make=3) c free fresh a b .
```

## Dependencies

Built with: [BP-004 OR](bp-004-or.md), [BP-014 Counter](bp-014-counter.md), [BP-006 Half adder](bp-006-half-adder.md), [BP-005 XOR](bp-005-xor.md), [BP-003 AND](bp-003-and.md), [BP-012 D flip-flop](bp-012-d-flip-flop.md).

## Component list

17 components, 56 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 6 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Decoder chip](../../items/chips/ic_decoder.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 3 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [XOR chip](../../items/chips/ic_xor.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 1 |

## How it behaves

Never two at once. Taking turns, everybody comes round; with a limit whoever keeps it too long goes to the end of the row. With fixed ranks REQUEST0 goes first and REQUEST3 may wait for ever. READY low means that the thing itself is out of order: nobody has it, and its owner gets it back.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **One at a time**, 10 V, 7 looks, passed:
  `READY=1 wait=0.3 GRANT?0 BUSY?0 REQUEST2=1 GRANT?4 BUSY?1 REQUEST=15 GRANT?4 REQUEST=11 GRANT?8 REQUEST=0 GRANT?0`
- **Everybody comes round**, 10 V, 6 looks, passed:
  `READY=1 wait=0.3 REQUEST=15 wait=0.1 REQUEST0=0 REQUEST0=1 REQUEST1=0 REQUEST1=1 REQUEST2=0 REQUEST2=1 REQUEST3=0 REQUEST3=1 REQUEST0=0 REQUEST0=1 REQUEST1=0 REQUEST1=1 REQUEST2=0 REQUEST2=1 REQUEST3=0 REQUEST3=1 REQUEST0=0 REQUEST0=1 REQUEST1=0 REQUEST1=1 REQUEST2=0 REQUEST2=1 REQUEST3=0 REQUEST3=1 REQUEST0=0 REQUEST0=1 REQUEST1=0 REQUEST1=1 REQUEST2=0 REQUEST2=1 REQUEST3=0 REQUEST3=1 REQUEST0=0 REQUEST0=1 REQUEST1=0 REQUEST1=1 REQUEST2=0 REQUEST2=1 REQUEST3=0 REQUEST3=1 REQUEST0=0 REQUEST0=1 REQUEST1=0 REQUEST1=1 REQUEST2=0 REQUEST2=1 REQUEST3=0 REQUEST3=1 REQUEST0=0 REQUEST0=1 REQUEST1=0 REQUEST1=1 REQUEST2=0 REQUEST2=1 REQUEST3=0 REQUEST3=1 REQUEST0=0 REQUEST0=1 REQUEST1=0 REQUEST1=1 REQUEST2=0 REQUEST2=1 REQUEST3=0 REQUEST3=1 BUSY?1 REQUEST=1 GRANT?1 REQUEST=9 GRANT?1 REQUEST=8 GRANT?8 REQUEST=9 GRANT?8 REQUEST=1 GRANT?1`
- **Out of order**, 10 V, 5 looks, passed:
  `READY=1 wait=0.3 REQUEST=2 GRANT?2 READY=0 GRANT?0 BUSY?0 REQUEST=3 GRANT?0 READY=1 GRANT?2`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 405 pieces of copper track and 38 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 6 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Decoder chip](../../items/chips/ic_decoder.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 3 [AND chip](../../items/chips/ic_and.md), 1 [OR chip](../../items/chips/ic_or.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [XOR chip](../../items/chips/ic_xor.md), 1 [D flip-flop chip](../../items/chips/ic_flipflop.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead REQUEST0 to screw 1, REQUEST1 to screw 2, REQUEST2 to screw 3, REQUEST3 to screw 4, READY to screw 5; GRANT0 to screw 6, GRANT1 to screw 7, GRANT2 to screw 8, GRANT3 to screw 9, BUSY to screw 10 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- One crane for four machines
- A crossing of two tracks
- One pump for four tanks

## Used in

[BP-051 One source, three tanks](bp-051-one-source-three-tanks.md)

[All blueprints](README.md)
