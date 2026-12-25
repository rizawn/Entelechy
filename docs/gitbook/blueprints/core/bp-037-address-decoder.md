# BP-037 Address decoder

Which of four devices an address belongs to. Each has a range of its own, from a first to a last address.

| | |
|---|---|
| Identifier | `BP-037` |
| Kind | Advanced logic |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| ADDRESS0 | in | 1 |
| ADDRESS1 | in | 2 |
| ADDRESS2 | in | 3 |
| ADDRESS3 | in | 4 |
| ENABLE | in | 5 |
| SELECT0 | out | 6 |
| SELECT1 | out | 7 |
| SELECT2 | out | 8 |
| SELECT3 | out | 9 |
| UNMAPPED | out | 10 |
| CONFLICT | out | 11 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| First of range 0 (`a0`) | 0 | 0 to 15 |
| Last of range 0 (`b0`) | 3 | 0 to 15 |
| First of range 1 (`a1`) | 4 | 0 to 15 |
| Last of range 1 (`b1`) | 7 | 0 to 15 |
| First of range 2 (`a2`) | 8 | 0 to 15 |
| Last of range 2 (`b2`) | 11 | 0 to 15 |
| First of range 3 (`a3`) | 12 | 0 to 15 |
| Last of range 3 (`b3`) | 13 | 0 to 15 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in ADDRESS0@1
in ADDRESS1@2
in ADDRESS2@3
in ADDRESS3@4
in ENABLE@5
out SELECT0@6
out SELECT1@7
out SELECT2@8
out SELECT3@9
out UNMAPPED@10
out CONFLICT@11
r#13 ENABLE -
dip#0 + + + + f0.3 f0.2 f0.1 f0.0
dip#3 + + + + l0.3 l0.2 l0.1 l0.0
dip#4 + + + + f1.3 f1.2 f1.1 f1.0
dip#7 + + + + l1.3 l1.2 l1.1 l1.0
dip#8 + + + + f2.3 f2.2 f2.1 f2.0
dip#11 + + + + l2.3 l2.2 l2.1 l2.0
dip#12 + + + + f3.3 f3.2 f3.1 f3.0
dip#13 + + + + l3.3 l3.2 l3.1 l3.0
r#10 f0.0 -
r#10 f0.1 -
r#10 f0.2 -
r#10 f0.3 -
r#10 f1.0 -
r#10 f1.1 -
r#10 f1.2 -
r#10 f1.3 -
r#10 f2.0 -
r#10 f2.1 -
r#10 f2.2 -
r#10 f2.3 -
r#10 f3.0 -
r#10 f3.1 -
r#10 f3.2 -
r#10 f3.3 -
r#10 l0.0 -
r#10 l0.1 -
r#10 l0.2 -
r#10 l0.3 -
r#10 l1.0 -
r#10 l1.1 -
r#10 l1.2 -
r#10 l1.3 -
r#10 l2.0 -
r#10 l2.1 -
r#10 l2.2 -
r#10 l2.3 -
r#10 l3.0 -
r#10 l3.1 -
r#10 l3.2 -
r#10 l3.3 -
BP-008(n=4,make=4) ADDRESS0 ADDRESS1 ADDRESS2 ADDRESS3 f0.0 f0.1 f0.2 f0.3 . . u0
BP-008(n=4,make=4) ADDRESS0 ADDRESS1 ADDRESS2 ADDRESS3 f1.0 f1.1 f1.2 f1.3 . . u1
BP-008(n=4,make=4) ADDRESS0 ADDRESS1 ADDRESS2 ADDRESS3 f2.0 f2.1 f2.2 f2.3 . . u2
BP-008(n=4,make=4) ADDRESS0 ADDRESS1 ADDRESS2 ADDRESS3 f3.0 f3.1 f3.2 f3.3 . . u3
BP-008(n=4,make=4) ADDRESS0 ADDRESS1 ADDRESS2 ADDRESS3 l0.0 l0.1 l0.2 l0.3 o0 . .
BP-008(n=4,make=4) ADDRESS0 ADDRESS1 ADDRESS2 ADDRESS3 l1.0 l1.1 l1.2 l1.3 o1 . .
BP-008(n=4,make=4) ADDRESS0 ADDRESS1 ADDRESS2 ADDRESS3 l2.0 l2.1 l2.2 l2.3 o2 . .
BP-008(n=4,make=4) ADDRESS0 ADDRESS1 ADDRESS2 ADDRESS3 l3.0 l3.1 l3.2 l3.3 o3 . .
nor u0 o0 in0
nor u1 o1 in1
nor u2 o2 in2
nor u3 o3 in3
or in0 in1 p
or in2 in3 q
nor p q none
and in0 in1 c0
and in2 in3 c1
and p q c2
BP-004(n=3,make=3) c0 c1 c2 two
not two one
and one ENABLE go
and in0 go SELECT0
and in1 go SELECT1
and in2 go SELECT2
and in3 go SELECT3
and none ENABLE UNMAPPED
and two ENABLE CONFLICT
```

## Dependencies

Built with: [BP-008 Comparator](bp-008-comparator.md), [BP-004 OR](bp-004-or.md).

## Component list

56 components, 93 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 33 |
| [Switch row](../../items/components/dip_switch.md) | 8 |
| [Comparator chip](../../items/chips/ic_comparator.md) | 8 |
| [NOR chip](../../items/chips/ic_nor.md) | 2 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 3 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |

## How it behaves

An address that belongs to nobody raises UNMAPPED. One that belongs to two selects none of them and raises CONFLICT: two devices never answer at once. A range whose first is above its last is empty.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every address**, 10 V, 32 rows, passed:
  `UNMAPPED = ENABLE & (((ADDRESS >= 0) & (ADDRESS <= 3)) + ((ADDRESS >= 4) & (ADDRESS <= 7)) + ((ADDRESS >= 8) & (ADDRESS <= 11)) + ((ADDRESS >= 12) & (ADDRESS <= 13)) == 0); CONFLICT = ENABLE & (((ADDRESS >= 0) & (ADDRESS <= 3)) + ((ADDRESS >= 4) & (ADDRESS <= 7)) + ((ADDRESS >= 8) & (ADDRESS <= 11)) + ((ADDRESS >= 12) & (ADDRESS <= 13)) > 1); SELECT0 = ENABLE & !CONFLICT & (ADDRESS >= 0) & (ADDRESS <= 3); SELECT1 = ENABLE & !CONFLICT & (ADDRESS >= 4) & (ADDRESS <= 7); SELECT2 = ENABLE & !CONFLICT & (ADDRESS >= 8) & (ADDRESS <= 11); SELECT3 = ENABLE & !CONFLICT & (ADDRESS >= 12) & (ADDRESS <= 13)`

## Making the board

Laid out by itself it takes a board of 150 by 110 steps, with 914 pieces of copper track and 116 vias.

One board from the industrial electronics assembler: 9 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 3 [Solder paste](../../items/materials/solder_paste.md), 33 [Carbon resistor](../../items/components/carbon_resistor.md), 8 [Switch row](../../items/components/dip_switch.md), 8 [Comparator chip](../../items/chips/ic_comparator.md), 2 [NOR chip](../../items/chips/ic_nor.md), 1 [OR chip](../../items/chips/ic_or.md), 3 [AND chip](../../items/chips/ic_and.md), 1 [Inverter chip](../../items/chips/ic_inverter.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead ADDRESS0 to screw 1, ADDRESS1 to screw 2, ADDRESS2 to screw 3, ADDRESS3 to screw 4, ENABLE to screw 5; SELECT0 to screw 6, SELECT1 to screw 7, SELECT2 to screw 8, SELECT3 to screw 9, UNMAPPED to screw 10, CONFLICT to screw 11 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Memory, inputs and outputs on one set of wires
- Boards of a rack that are called by number

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
