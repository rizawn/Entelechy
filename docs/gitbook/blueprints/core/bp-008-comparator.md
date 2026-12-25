# BP-008 Comparator

Tells which of two numbers is greater, or that they are equal.

| | |
|---|---|
| Identifier | `BP-008` |
| Kind | Combinational logic |
| Required research | Stage 40, Logic systems |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A0 | in | 1 |
| A1 | in | 2 |
| A2 | in | 3 |
| A3 | in | 4 |
| B0 | in | 5 |
| B1 | in | 6 |
| B2 | in | 7 |
| B3 | in | 8 |
| GREATER | out | 9 |
| EQUAL | out | 10 |
| LESS | out | 11 |

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Bits (`n`) | 4 | 1 to 8 |
| Made of (`make`) | chips of their own | NAND chips, chips of their own, comparator chips |

## Schematic

![Drawing of BP-008](img/bp-008.png)

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A0@1
in A1@2
in A2@3
in A3@4
in B0@5
in B1@6
in B2@7
in B3@8
out GREATER@9
out EQUAL@10
out LESS@11
BP-002(make=3) B0 b0
BP-002(make=3) B1 b1
BP-002(make=3) B2 b2
BP-002(make=3) B3 b3
BP-003(n=2,make=3) A0 b0 w0
BP-003(n=2,make=3) A1 b1 g1
BP-003(n=2,make=3) A2 b2 g2
BP-003(n=2,make=3) A3 b3 g3
BP-005(make=3) A0 B0 d0
BP-005(make=3) A1 B1 d1
BP-005(make=3) A2 B2 d2
BP-005(make=3) A3 B3 d3
BP-002(make=3) d0 s0
BP-002(make=3) d1 e1
BP-002(make=3) d2 e2
BP-002(make=3) d3 e3
BP-003(n=2,make=3) e1 w0 h1
BP-003(n=2,make=3) e2 w1 h2
BP-003(n=2,make=3) e3 w2 h3
BP-004(n=2,make=3) g1 h1 w1
BP-004(n=2,make=3) g2 h2 w2
BP-004(n=2,make=3) g3 h3 GREATER
BP-003(n=2,make=3) e1 s0 s1
BP-003(n=2,make=3) e2 s1 s2
BP-003(n=2,make=3) e3 s2 EQUAL
BP-004(n=2,make=3) GREATER EQUAL o
BP-002(make=3) o LESS
```

## Dependencies

Built with: [BP-002 Inverter](bp-002-inverter.md), [BP-003 AND](bp-003-and.md), [BP-005 XOR](bp-005-xor.md), [BP-004 OR](bp-004-or.md).

## Component list

7 components, 42 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Inverter chip](../../items/chips/ic_inverter.md) | 2 |
| [AND chip](../../items/chips/ic_and.md) | 3 |
| [XOR chip](../../items/chips/ic_xor.md) | 1 |
| [OR chip](../../items/chips/ic_or.md) | 1 |

## How it behaves

Whole numbers without a sign. Exactly one of its outputs is high.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every pair**, 10 V, 256 rows, passed:
  `GREATER = A > B; EQUAL = A == B; LESS = A < B`

## Making the board

Laid out by itself it takes a board of 64 by 44 steps, with 361 pieces of copper track and 39 vias.

One board from the industrial electronics assembler: 2 [Copper-clad board](../../items/materials/copper_clad_board.md), 1 [Track ink](../../items/materials/etch_resist.md), 1 [Green coat](../../items/materials/solder_mask.md), 1 [Solder paste](../../items/materials/solder_paste.md), 2 [Inverter chip](../../items/chips/ic_inverter.md), 3 [AND chip](../../items/chips/ic_and.md), 1 [XOR chip](../../items/chips/ic_xor.md), 1 [OR chip](../../items/chips/ic_or.md). The board assembler takes everything for one board at a time, only when all of it is there. By hand it takes the workbench, a hand drill and a fine soldering iron.

## Installing it

Put the board into an electronics housing or a control rack that gets 12 to 60 V. Lead A0 to screw 1, A1 to screw 2, A2 to screw 3, A3 to screw 4, B0 to screw 5, B1 to screw 6, B2 to screw 7, B3 to screw 8; GREATER to screw 9, EQUAL to screw 10, LESS to screw 11 can be read there. Boards and devices that share a signal need their minus joined as well.

## What it is good for

- Pieces counted against pieces wanted
- A level that became a number against its limit

## Used in

[BP-030 Batch control](bp-030-batch-control.md), [BP-034 Comparator with sign](bp-034-comparator-with-sign.md), [BP-037 Address decoder](bp-037-address-decoder.md), [BP-041 Timer](bp-041-timer.md), [BP-043 Sequence control](bp-043-sequence-control.md), [BP-045 Timetable for a machine](bp-045-timetable-for-a-machine.md), [BP-062 Energy counter](bp-062-energy-counter.md), [BP-064 Material request](bp-064-material-request.md), [BP-065 Several lines](bp-065-several-lines.md), [BP-069 Loading a wagon](bp-069-loading-a-wagon.md)

[All blueprints](README.md)
