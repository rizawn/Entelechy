# BP-047 Interlock for three motors

Only one of three motors may run, and the next one starts only when the one before really stands.

| | |
|---|---|
| Identifier | `BP-047` |
| Kind | Time and order |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| REQUEST0 | in | 1 |
| REQUEST1 | in | 2 |
| REQUEST2 | in | 3 |
| RUNNING0 | in | 4 |
| RUNNING1 | in | 5 |
| RUNNING2 | in | 6 |
| STOP | in | 7 |
| RESET | in | 8 |
| ENABLE0 | out | 9 |
| ENABLE1 | out | 10 |
| ENABLE2 | out | 11 |
| FAULT | out | 12 |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in REQUEST0@1
in REQUEST1@2
in REQUEST2@3
in RUNNING0@4
in RUNNING1@5
in RUNNING2@6
in STOP@7
in RESET@8
out ENABLE0@9
out ENABLE1@10
out ENABLE2@11
out FAULT@12
r#13 REQUEST0 -
r#13 REQUEST1 -
r#13 REQUEST2 -
r#13 RUNNING0 -
r#13 RUNNING1 -
r#13 RUNNING2 -
r#13 STOP -
r#13 RESET -
r#13 + p
ce#0 p -
schmitt p fresh
BP-004(n=3,make=3) STOP FAULT fresh clear
clock#8 c
or ENABLE0 RUNNING0 b0
or ENABLE1 RUNNING1 b1
or ENABLE2 RUNNING2 b2
nor b1 b2 q0
nor b0 b2 q1
nor b0 b1 q2
not REQUEST0 n0
nor REQUEST0 REQUEST1 n1
or n0 ENABLE1 r1
or n1 ENABLE2 r2
and REQUEST0 q0 d0
BP-003(n=3,make=3) REQUEST1 q1 r1 d1
BP-003(n=3,make=3) REQUEST2 q2 r2 d2
dff d0 c clear ENABLE0 .
dff d1 c clear ENABLE1 .
dff d2 c clear ENABLE2 .
xor ENABLE0 RUNNING0 w0
xor ENABLE1 RUNNING1 w1
xor ENABLE2 RUNNING2 w2
BP-004(n=3,make=3) w0 w1 w2 wrong
r#14 wrong t
ce#1 t -
d t wrong
schmitt t t1
schmitt t1 long
not wrong right
and RESET right ok
or ok fresh rest
BP-011(wins=1,make=2) long rest FAULT .
```

## Dependencies

Built with: [BP-004 OR](bp-004-or.md), [BP-003 AND](bp-003-and.md), [BP-011 Set-reset latch](bp-011-set-reset-latch.md), [BP-001 NAND](bp-001-nand.md), [BP-002 Inverter](bp-002-inverter.md).

## Component list

26 components, 70 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Carbon resistor](../../items/components/carbon_resistor.md) | 10 |
| [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md) | 2 |
| [Adjustable clock](../../items/chips/clock_module.md) | 1 |
| [Signal diode](../../items/components/signal_diode.md) | 1 |
| [Schmitt inverter chip](../../items/chips/ic_schmitt.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 3 |
| [NOR chip](../../items/chips/ic_nor.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 2 |
| [D flip-flop chip](../../items/chips/ic_flipflop.md) | 2 |
| [XOR chip](../../items/chips/ic_xor.md) | 1 |
| [NAND chip](../../items/chips/ic_nand.md) | 1 |

## How it behaves

RUNNING has to come from the motor itself, RUN of a machine interface for instance, not from the order. A motor that does not do what it is told for two seconds, or runs without being told, raises FAULT and all stop. RESET works once all of them stand.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **One after the other**, 10 V, 6 looks, passed:
  `wait=0.3 REQUEST=2 ENABLE?2 RUNNING=2 REQUEST=3 ENABLE?2 REQUEST=1 ENABLE?0 wait=0.5 ENABLE?0 RUNNING=0 ENABLE?1 RUNNING=1 FAULT?0`
- **All three at once**, 10 V, 3 looks, passed:
  `wait=0.3 REQUEST=7 ENABLE?1 RUNNING=1 wait=3 ENABLE?1 FAULT?0`
- **It does not start**, 10 V, 5 looks, passed:
  `wait=0.3 REQUEST=4 ENABLE?4 wait=1 FAULT?0 wait=3 FAULT?1 ENABLE?0 REQUEST=0 RESET^ FAULT?0`
- **It does not stop**, 10 V, 6 looks, passed:
  `wait=0.3 REQUEST=1 RUNNING=1 wait=0.5 REQUEST=2 ENABLE?0 wait=4 FAULT?1 ENABLE?0 RESET^ FAULT?1 RUNNING=0 RESET^ FAULT?0 ENABLE?2`
- **Stop beats all**, 10 V, 2 looks, passed:
  `wait=0.3 REQUEST=1 RUNNING=1 STOP=1 ENABLE?0 RUNNING=0 STOP=0 ENABLE?1`

## Making the board

Laid out by itself it takes a board of 84 by 56 steps, with 581 pieces of copper track and 47 vias.

One board from the industrial electronics assembler: 3 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 2 [Solder paste](../../items/materials/solder_paste.md), 10 [Carbon resistor](../../items/components/carbon_resistor.md), 2 [Electrolytic capacitor](../../items/components/electrolytic_capacitor.md), 1 [Adjustable clock](../../items/chips/clock_module.md), 1 [Signal diode](../../items/components/signal_diode.md), 1 [Schmitt inverter chip](../../items/chips/ic_schmitt.md), 3 [OR chip](../../items/chips/ic_or.md), 1 [NOR chip](../../items/chips/ic_nor.md), 1 [Inverter chip](../../items/chips/ic_inverter.md), 2 [AND chip](../../items/chips/ic_and.md), 2 [D flip-flop chip](../../items/chips/ic_flipflop.md), 1 [XOR chip](../../items/chips/ic_xor.md), 1 [NAND chip](../../items/chips/ic_nand.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead REQUEST0 to screw 1, REQUEST1 to screw 2, REQUEST2 to screw 3, RUNNING0 to screw 4, RUNNING1 to screw 5, RUNNING2 to screw 6, STOP to screw 7, RESET to screw 8; ENABLE0 to screw 9, ENABLE1 to screw 10, ENABLE2 to screw 11, FAULT to screw 12 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Three drives on one shaft
- Three pumps on a cable that carries one
- A line that runs one way or the other

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
