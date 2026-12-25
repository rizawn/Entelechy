# BP-039 Fixed memory

Eight numbers of four bits set with switches: they stand there without current and nothing can write over them.

| | |
|---|---|
| Identifier | `BP-039` |
| Kind | Advanced logic |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| ADDR0 | in | 1 |
| ADDR1 | in | 2 |
| ADDR2 | in | 3 |
| ADDR3 | in | 4 |
| ENABLE | in | 5 |
| DATA0 | out | 6 |
| DATA1 | out | 7 |
| DATA2 | out | 8 |
| DATA3 | out | 9 |
| VALID | out | 10 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Number 0 (`w0`) | 3 | 0 to 15 |
| Number 1 (`w1`) | 1 | 0 to 15 |
| Number 2 (`w2`) | 4 | 0 to 15 |
| Number 3 (`w3`) | 12 | 0 to 15 |
| Number 4 (`w4`) | 5 | 0 to 15 |
| Number 5 (`w5`) | 9 | 0 to 15 |
| Number 6 (`w6`) | 2 | 0 to 15 |
| Number 7 (`w7`) | 6 | 0 to 15 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in ADDR0@1
in ADDR1@2
in ADDR2@3
in ADDR3@4
in ENABLE@5
out DATA0@6
out DATA1@7
out DATA2@8
out DATA3@9
out VALID@10
r#13 ENABLE -
not ADDR3 mine
and mine ENABLE VALID
ic_decoder ADDR0 ADDR1 ADDR2 VALID y0 y1 y2 y3 y4 y5 y6 y7
dip#3 y0 y0 y0 y0 s3 s2 s1 s0
dip#1 y1 y1 y1 y1 s7 s6 s5 s4
dip#4 y2 y2 y2 y2 s11 s10 s9 s8
dip#12 y3 y3 y3 y3 s15 s14 s13 s12
dip#5 y4 y4 y4 y4 s19 s18 s17 s16
dip#9 y5 y5 y5 y5 s23 s22 s21 s20
dip#2 y6 y6 y6 y6 s27 s26 s25 s24
dip#6 y7 y7 y7 y7 s31 s30 s29 s28
d s0 t0
d s1 t1
d s2 t2
d s3 t3
d s4 t0
d s5 t1
d s6 t2
d s7 t3
d s8 t0
d s9 t1
d s10 t2
d s11 t3
d s12 t0
d s13 t1
d s14 t2
d s15 t3
d s16 t0
d s17 t1
d s18 t2
d s19 t3
d s20 t0
d s21 t1
d s22 t2
d s23 t3
d s24 t0
d s25 t1
d s26 t2
d s27 t3
d s28 t0
d s29 t1
d s30 t2
d s31 t3
r#10 t0 -
r#10 t1 -
r#10 t2 -
r#10 t3 -
tri t0 VALID DATA0
tri t1 VALID DATA1
tri t2 VALID DATA2
tri t3 VALID DATA3
```

## Dependencies

Built of components alone, no other blueprint is inside.

## Component list

49 components, 65 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 5 |
| [Decoder chip](../../items/chips/ic_decoder.md) | 1 |
| [Switch row](../../items/components/dip_switch.md) | 8 |
| [Signal diode](../../items/components/signal_diode.md) | 32 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 1 |
| [Three-state buffer chip](../../items/chips/ic_buffer.md) | 1 |

## How it behaves

ADDR3 high is out of range: VALID is low and DATA lets go of its wires, as while ENABLE is low. So two of them make sixteen places. To change a number turn a switch.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every place**, 10 V, 16 rows, passed:
  `with ENABLE=1; VALID = ADDR < 8; DATA = VALID * ((ADDR == 0) * 3 + (ADDR == 1) * 1 + (ADDR == 2) * 4 + (ADDR == 3) * 12 + (ADDR == 4) * 5 + (ADDR == 5) * 9 + (ADDR == 6) * 2 + (ADDR == 7) * 6)`
- **Keeps without current**, 10 V, 4 looks, passed:
  `ENABLE=1 ADDR=3 DATA?12 off=2 ENABLE=1 ADDR=3 DATA?12 ENABLE=0 DATA?0 VALID?0`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 509 pieces of copper track and 56 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 5 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Decoder chip](../../items/chips/ic_decoder.md), 8 [Switch row](../../items/components/dip_switch.md), 32 [Signal diode](../../items/components/signal_diode.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 1 [AND chip](../../items/chips/ic_and.md), 1 [Three-state buffer chip](../../items/chips/ic_buffer.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead ADDR0 to screw 1, ADDR1 to screw 2, ADDR2 to screw 3, ADDR3 to screw 4, ENABLE to screw 5; DATA0 to screw 6, DATA1 to screw 7, DATA2 to screw 8, DATA3 to screw 9, VALID to screw 10 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- The recipe number for each kind of piece
- The first orders of a computer of your own

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
