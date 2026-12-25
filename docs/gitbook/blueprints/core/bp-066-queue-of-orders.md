# BP-066 Queue of orders

Up to eight orders wait in a row; whoever is free takes the first.

| | |
|---|---|
| Identifier | `BP-066` |
| Kind | Works and railway |
| Required research | Stage 44, Works under control |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| JOB0 | in | 1 |
| JOB1 | in | 2 |
| JOB2 | in | 3 |
| PUT | in | 4 |
| TAKE | in | 5 |
| CLEAR | in | 6 |
| NEXT0 | out | 7 |
| NEXT1 | out | 8 |
| NEXT2 | out | 9 |
| VALID | out | 10 |
| FULL | out | 11 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in JOB0@1
in JOB1@2
in JOB2@3
in PUT@4
in TAKE@5
in CLEAR@6
out NEXT0@7
out NEXT1@8
out NEXT2@9
out VALID@10
out FULL@11
r#13 PUT -
r#13 TAKE -
r#13 CLEAR -
r#13 + p
ce#0 p -
schmitt p fresh
or CLEAR fresh zero
clock#8 c
dff PUT c zero x .
dff x c zero y ny
dff y c zero z nz
dff TAKE c zero u .
dff u c zero v nv
not FULL room
BP-003(n=3,make=3) x nz room look
BP-003(n=3,make=3) y nz room put
not c nc
and put nc we
BP-003(n=3,make=3) u nv VALID take
BP-014(n=4,make=4) c put zero w0 w1 w2 w3 .
BP-014(n=4,make=4) c take zero r0 r1 r2 r3 .
xor w0 r0 d0
xor w1 r1 d1
xor w2 r2 d2
xor w3 r3 d3
BP-004(n=3,make=3) d0 d1 d2 e
not e same
and same d3 FULL
or e d3 VALID
BP-009(n=3,make=3) r0 r1 r2 w0 w1 w2 a0 a1 a2 look
ic_memory a0 a1 a2 - we JOB0 JOB1 JOB2 - + . o2 o1 o0
latch o0 hold k0
latch o1 hold k1
latch o2 hold k2
not look hold
and k0 VALID NEXT0
and k1 VALID NEXT1
and k2 VALID NEXT2
```

## Dependencies

Built with: [BP-003 AND](bp-003-and.md), [BP-014 Counter](bp-014-counter.md), [BP-004 OR](bp-004-or.md), [BP-009 Selector, 2 to 1](bp-009-selector-2-to-1.md).

## Component list

22 components, 89 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 4 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 1 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Counter chip](../../items/chips/ic_counter.md) | 2 |
| [Selector chip](../../items/chips/ic_mux.md) | 1 |
| [Memory chip, 16 by 4](../../items/chips/ic_memory.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 3 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 3 |
| [XOR chip](../../items/chips/ic_xor.md) | 1 |
| [Latch chip](../../items/chips/ic_latch.md) | 2 |

## How it behaves

JOB is the kind of an order, 0 to 7. PUT and TAKE count when they rise: held down they count once. A ninth order is refused while FULL is high, and TAKE does nothing to an empty row, so a doubled answer takes nothing away. CLEAR throws all away. The row lives in chips: without current it is gone.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **First come, first served**, 10 V, 8 looks, passed:
  `wait=0.3 VALID?0 JOB=5 PUT^ wait=0.1 VALID?1 NEXT?5 JOB=2 PUT^ JOB=7 PUT^ wait=0.1 NEXT?5 TAKE^ wait=0.1 NEXT?2 TAKE^ wait=0.1 NEXT?7 TAKE^ wait=0.1 VALID?0 NEXT?0`
- **Full, and once more**, 10 V, 13 looks, passed:
  `wait=0.3 JOB=7 PUT^ wait=0.03 JOB=6 PUT^ wait=0.03 JOB=5 PUT^ wait=0.03 JOB=4 PUT^ wait=0.03 JOB=3 PUT^ wait=0.03 JOB=2 PUT^ wait=0.03 JOB=1 PUT^ wait=0.03 JOB=0 PUT^ wait=0.03 FULL?1 NEXT?7 JOB=0 PUT^ wait=0.1 FULL?1 NEXT?7 TAKE^ wait=0.1 NEXT?6 TAKE^ wait=0.1 NEXT?5 TAKE^ wait=0.1 NEXT?4 TAKE^ wait=0.1 NEXT?3 TAKE^ wait=0.1 NEXT?2 TAKE^ wait=0.1 NEXT?1 TAKE^ wait=0.1 NEXT?0 TAKE^ wait=0.1 VALID?0 FULL?0`
- **Answers too many**, 10 V, 6 looks, passed:
  `wait=0.3 TAKE^3 wait=0.1 VALID?0 JOB=3 PUT^ wait=0.1 NEXT?3 TAKE=1 wait=0.5 VALID?0 JOB=4 PUT^ wait=0.1 VALID?1 NEXT?4 wait=0.5 VALID?1`
- **Thrown away, power cut**, 10 V, 4 looks, passed:
  `wait=0.3 JOB=3 PUT^ PUT^ wait=0.1 VALID?1 CLEAR^ VALID?0 JOB=6 PUT^ wait=0.1 NEXT?6 off=1 wait=0.3 VALID?0`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 679 pieces of copper track and 94 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 4 [Carbon resistor](../../items/components/carbon_resistor.md), 1 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 2 [Counter chip](../../items/chips/ic_counter.md), 1 [Selector chip](../../items/chips/ic_mux.md), 1 [Memory chip, 16 by 4](../../items/chips/ic_memory.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 1 [OR chip](../../items/chips/ic_or.md), 3 [D flip-flop chip](../../items/chips/ic_flipflop.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 3 [AND chip](../../items/chips/ic_and.md), 1 [XOR chip](../../items/chips/ic_xor.md), 2 [Latch chip](../../items/chips/ic_latch.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead JOB0 to screw 1, JOB1 to screw 2, JOB2 to screw 3, PUT to screw 4, TAKE to screw 5, CLEAR to screw 6; NEXT0 to screw 7, NEXT1 to screw 8, NEXT2 to screw 9, VALID to screw 10, FULL to screw 11 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Orders from a panel to an assembler
- Pieces that need the same machine in the order they came

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
