# BP-035 Logic to be set

Four terms of three inputs and two outputs made of them. Switches on the board say what it does: one board, many functions.

| | |
|---|---|
| Identifier | `BP-035` |
| Kind | Advanced logic |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A | in | 1 |
| B | in | 2 |
| C | in | 3 |
| Y0 | out | 4 |
| Y1 | out | 5 |
| INVALID | out | 6 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Term 0 (`t0`) | 5 | 0 to 63 |
| Term 1 (`t1`) | 17 | 0 to 63 |
| Term 2 (`t2`) | 20 | 0 to 63 |
| Term 3 (`t3`) | 21 | 0 to 63 |
| Terms of Y0, one bit each (`o0`) | 7 | 0 to 15 |
| Terms of Y1, one bit each (`o1`) | 8 | 0 to 15 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A@1
in B@2
in C@3
out Y0@4
out Y1@5
out INVALID@6
dip#5 + + + + c3 c2 c1 c0
dip#0 + + . . . . c5 c4
dip#1 + + + + c9 c8 c7 c6
dip#1 + + . . . . c11 c10
dip#4 + + + + c15 c14 c13 c12
dip#1 + + . . . . c17 c16
dip#5 + + + + c21 c20 c19 c18
dip#1 + + . . . . c23 c22
dip#7 + + + + p3 p2 p1 p0
dip#8 + + + + q3 q2 q1 q0
r#10 c0 -
r#10 c1 -
r#10 c2 -
r#10 c3 -
r#10 c4 -
r#10 c5 -
r#10 c6 -
r#10 c7 -
r#10 c8 -
r#10 c9 -
r#10 c10 -
r#10 c11 -
r#10 c12 -
r#10 c13 -
r#10 c14 -
r#10 c15 -
r#10 c16 -
r#10 c17 -
r#10 c18 -
r#10 c19 -
r#10 c20 -
r#10 c21 -
r#10 c22 -
r#10 c23 -
r#10 p0 -
r#10 p1 -
r#10 p2 -
r#10 p3 -
r#10 q0 -
r#10 q1 -
r#10 q2 -
r#10 q3 -
not A x0
not B x1
not C x2
nand c0 x0 h0
nand c2 x1 h1
nand c4 x2 h2
nand c6 x0 h3
nand c8 x1 h4
nand c10 x2 h5
nand c12 x0 h6
nand c14 x1 h7
nand c16 x2 h8
nand c18 x0 h9
nand c20 x1 h10
nand c22 x2 h11
nand c1 A l0
nand c3 B l1
nand c5 C l2
nand c7 A l3
nand c9 B l4
nand c11 C l5
nand c13 A l6
nand c15 B l7
nand c17 C l8
nand c19 A l9
nand c21 B l10
nand c23 C l11
and c0 c1 b0
and c2 c3 b1
and c4 c5 b2
and c6 c7 b3
and c8 c9 b4
and c10 c11 b5
and c12 c13 b6
and c14 c15 b7
and c16 c17 b8
and c18 c19 b9
and c20 c21 b10
and c22 c23 b11
BP-003(n=6,make=3) h0 l0 h1 l1 h2 l2 t0
BP-003(n=6,make=3) h3 l3 h4 l4 h5 l5 t1
BP-003(n=6,make=3) h6 l6 h7 l7 h8 l8 t2
BP-003(n=6,make=3) h9 l9 h10 l10 h11 l11 t3
BP-004(n=3,make=3) b0 b1 b2 w0
BP-004(n=3,make=3) b3 b4 b5 w1
BP-004(n=3,make=3) b6 b7 b8 w2
BP-004(n=3,make=3) b9 b10 b11 w3
BP-004(n=4,make=3) w0 w1 w2 w3 INVALID
not INVALID fine
and t0 p0 u0
and t1 p1 u1
and t2 p2 u2
and t3 p3 u3
and t0 q0 v0
and t1 q1 v1
and t2 q2 v2
and t3 q3 v3
BP-004(n=4,make=3) u0 u1 u2 u3 y0
BP-004(n=4,make=3) v0 v1 v2 v3 y1
and y0 fine Y0
and y1 fine Y1
```

## Dependencies

Built with: [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md).

## Component list

65 components, 147 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Switch row](../../items/components/dip_switch.md) | 10 |
| [Carbon resistor](../../items/components/carbon_resistor.md) | 32 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 6 |
| [AND chip](../../items/chips/ic_and.md) | 11 |
| [OR chip](../../items/chips/ic_or.md) | 5 |

## How it behaves

Two switches for each input of a term: must be high, must be low, neither: does not matter. Both are a contradiction: INVALID is high and both outputs stay low. A setting counts the inputs in fours: 1 high, 2 low, so A and not B is 1 + 2 times 4 = 9.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **What is set**, 10 V, 8 rows, passed:
  `INVALID = ((5 & 2 & 21) != 0) | ((17 & 8 & 21) != 0) | ((20 & 10 & 21) != 0) | ((21 & 10 & 21) != 0)`
- **What comes out**, 10 V, 8 rows, passed:
  `Y0 = !INVALID & (((1 == 1) & ((5 & (21 + A + B * 4 + C * 16)) == 0)) | ((1 == 1) & ((17 & (21 + A + B * 4 + C * 16)) == 0)) | ((1 == 1) & ((20 & (21 + A + B * 4 + C * 16)) == 0)) | ((0 == 1) & ((21 & (21 + A + B * 4 + C * 16)) == 0))); Y1 = !INVALID & (((0 == 1) & ((5 & (21 + A + B * 4 + C * 16)) == 0)) | ((0 == 1) & ((17 & (21 + A + B * 4 + C * 16)) == 0)) | ((0 == 1) & ((20 & (21 + A + B * 4 + C * 16)) == 0)) | ((1 == 1) & ((21 & (21 + A + B * 4 + C * 16)) == 0)))`
- **Two of three, and all three**, 10 V, 8 rows, passed:
  `Y0 = A + B + C > 1; Y1 = A & B & C`

## Making the board

Laid out by itself it takes a board of 150 by 110 steps, with 1283 pieces of copper track and 247 vias.

One board from the industrial electronics assembler: 9 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 3 [Solder paste](../../items/materials/solder_paste.md), 10 [Switch row](../../items/components/dip_switch.md), 32 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 6 [NAND chip](../../items/chips/ic_nand.md), 11 [AND chip](../../items/chips/ic_and.md), 5 [OR chip](../../items/chips/ic_or.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A to screw 1, B to screw 2, C to screw 3; Y0 to screw 4, Y1 to screw 5, INVALID to screw 6 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- A rule that is still going to change
- Spare boards that fit anywhere

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
