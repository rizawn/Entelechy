# BP-065 Several lines

Runs as many of three lines as are needed, and takes another one when one of them cannot.

| | |
|---|---|
| Identifier | `BP-065` |
| Kind | Works and railway |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| DEMAND0 | in | 1 |
| DEMAND1 | in | 2 |
| READY0 | in | 3 |
| READY1 | in | 4 |
| READY2 | in | 5 |
| FAULT0 | in | 6 |
| FAULT1 | in | 7 |
| FAULT2 | in | 8 |
| LINE0 | out | 9 |
| LINE1 | out | 10 |
| LINE2 | out | 11 |
| SHORT | out | 12 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in DEMAND0@1
in DEMAND1@2
in READY0@3
in READY1@4
in READY2@5
in FAULT0@6
in FAULT1@7
in FAULT2@8
out LINE0@9
out LINE1@10
out LINE2@11
out SHORT@12
r#13 READY0 -
r#13 READY1 -
r#13 READY2 -
r#13 FAULT0 -
r#13 FAULT1 -
r#13 FAULT2 -
r#13 DEMAND0 -
r#13 DEMAND1 -
not FAULT0 f0
not FAULT1 f1
not FAULT2 f2
and READY0 f0 a0
and READY1 f1 a1
and READY2 f2 a2
or DEMAND0 DEMAND1 one
and DEMAND0 DEMAND1 three
and a0 one LINE0
not a0 n0
and n0 one p1
or p1 DEMAND1 w1
and a1 w1 LINE1
and a0 a1 both
nor a0 a1 none
and none one q1
not both nb
and DEMAND1 nb q2
BP-004(n=3,make=3) q1 q2 three w2
and a2 w2 LINE2
BP-006(make=3) LINE0 LINE1 x cy
BP-006(make=3) x LINE2 s0 cz
or cy cz s1
BP-008(n=2,make=3) s0 s1 DEMAND0 DEMAND1 . . SHORT
```

## Dependencies

Built with: [BP-004 OR](bp-004-or.md), [BP-006 Half adder](bp-006-half-adder.md), [BP-005 XOR](bp-005-xor.md), [BP-003 AND](bp-003-and.md), [BP-008 Comparator](bp-008-comparator.md), [BP-002 Inverter](bp-002-inverter.md).

## Component list

19 components, 58 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 8 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 2 |
| [AND chip](../../items/chips/ic_and.md) | 5 |
| [OR chip](../../items/chips/ic_or.md) | 2 |
| [NOR chip](../../items/chips/ic_nor.md) | 1 |
| [XOR chip](../../items/chips/ic_xor.md) | 1 |

## How it behaves

DEMAND is how many lines are to run, 0 to 3. READY of a line is low when it has no material or its output is full. SHORT: fewer can run than are wanted. Line 0 comes first.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every case**, 10 V, 256 rows, passed:
  `LINE0 = READY0 & !FAULT0 & (DEMAND > 0); LINE1 = READY1 & !FAULT1 & (DEMAND > (READY0 & !FAULT0)); LINE2 = READY2 & !FAULT2 & (DEMAND > (READY0 & !FAULT0) + (READY1 & !FAULT1)); SHORT = DEMAND > (READY0 & !FAULT0) + (READY1 & !FAULT1) + (READY2 & !FAULT2)`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 528 pieces of copper track and 79 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 8 [Carbon resistor](../../items/components/carbon_resistor.md), 2 [Inverter chip](../../items/chips/ic_inverter.md), 5 [AND chip](../../items/chips/ic_and.md), 2 [OR chip](../../items/chips/ic_or.md), 1 [NOR chip](../../items/chips/ic_nor.md), 1 [XOR chip](../../items/chips/ic_xor.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead DEMAND0 to screw 1, DEMAND1 to screw 2, READY0 to screw 3, READY1 to screw 4, READY2 to screw 5, FAULT0 to screw 6, FAULT1 to screw 7, FAULT2 to screw 8; LINE0 to screw 9, LINE1 to screw 10, LINE2 to screw 11, SHORT to screw 12 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Three presses, of which one is usually enough
- Two assemblers and one to spare

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
