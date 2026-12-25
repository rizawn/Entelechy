# BP-040 Instruction decoder

Reads an instruction of the E8 and says what it is going to need, and whether there is such an instruction.

| | |
|---|---|
| Identifier | `BP-040` |
| Kind | Advanced logic |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| OPCODE0 | in | 1 |
| OPCODE1 | in | 2 |
| OPCODE2 | in | 3 |
| OPCODE3 | in | 4 |
| OPCODE4 | in | 5 |
| OPCODE5 | in | 6 |
| OPCODE6 | in | 7 |
| OPCODE7 | in | 8 |
| VALID | out | 9 |
| LENGTH0 | out | 10 |
| LENGTH1 | out | 11 |
| READS | out | 12 |
| WRITES | out | none, inside another drawing only |
| COMPUTES | out | none, inside another drawing only |
| JUMPS | out | none, inside another drawing only |
| PORTS | out | none, inside another drawing only |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in OPCODE0@1
in OPCODE1@2
in OPCODE2@3
in OPCODE3@4
in OPCODE4@5
in OPCODE5@6
in OPCODE6@7
in OPCODE7@8
out VALID@9
out LENGTH0@10
out LENGTH1@11
out READS@12
out WRITES
out COMPUTES
out JUMPS
out PORTS
not OPCODE0 n0
not OPCODE1 n1
not OPCODE2 n2
not OPCODE3 n3
not OPCODE7 n7
ic_decoder OPCODE4 OPCODE5 OPCODE6 n7 y0 y1 y2 y3 y4 y5 y6 y7
BP-003(n=3,make=3) OPCODE0 OPCODE1 OPCODE2 seven
and OPCODE1 OPCODE2 six
not seven s7
and n3 s7 low7
and y0 low7 v0
and OPCODE3 n2 up4
and y1 low7 v1
and y1 up4 STORE
and OPCODE3 OPCODE2 twelve
not twelve less12
and y2 less12 v2
or y3 y4 v3
not six s6
BP-003(n=3,make=3) y5 n3 s6 v5
and y6 n3 JUMPS
BP-003(n=4,make=3) y7 n3 n2 n1 PORTS
BP-004(n=4,make=3) v0 v1 STORE v2 w0
BP-004(n=4,make=3) v3 v5 JUMPS PORTS w1
or w0 w1 VALID
or OPCODE1 OPCODE0 low2
and v3 OPCODE0 far
nor OPCODE0 OPCODE1 zero
and v3 zero near
BP-003(n=3,make=3) n2 n1 OPCODE0 l1
BP-003(n=3,make=3) n2 OPCODE1 n0 l2
and OPCODE2 n0 l4
BP-004(n=3,make=3) l1 l2 l4 la
and v1 la load
or load far READS
and STORE STORE WRITES
BP-004(n=3,make=3) READS STORE JUMPS three
BP-003(n=3,make=3) n2 n1 n0 l0
BP-003(n=3,make=3) n2 OPCODE1 OPCODE0 l3
BP-003(n=3,make=3) OPCODE2 n1 OPCODE0 l5
BP-004(n=3,make=3) l0 l3 l5 li
and v1 li short
and v5 l5 cpx
BP-004(n=4,make=3) near short cpx PORTS two
or two three LENGTH1
not two t2
and VALID t2 LENGTH0
BP-003(n=3,make=3) y2 n3 OPCODE2 step
BP-004(n=3,make=3) v3 v5 step COMPUTES
```

## Dependencies

Built with: [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md).

## Component list

19 components, 94 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Decoder chip](../../items/chips/ic_decoder.md) | 1 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 2 |
| [AND chip](../../items/chips/ic_and.md) | 9 |
| [OR chip](../../items/chips/ic_or.md) | 6 |
| [NOR chip](../../items/chips/ic_nor.md) | 1 |

## How it behaves

For all 78 instructions. LENGTH is the number of its bytes. READS and WRITES mean the memory its address points to, not the stack. COMPUTES: the arithmetic unit is needed. An illegal one has all outputs low.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Every byte there is**, 10 V, 256 rows, passed:
  `VALID = (OPCODE < 7) | ((OPCODE > 15) & (OPCODE < 23)) | ((OPCODE > 23) & (OPCODE < 28)) | ((OPCODE > 31) & (OPCODE < 44)) | ((OPCODE > 47) & (OPCODE < 86)) | ((OPCODE > 95) & (OPCODE < 104)) | (OPCODE == 112) | (OPCODE == 113)`
- **What it needs**, 10 V, 256 rows, passed:
  `READS = (OPCODE == 17) | (OPCODE == 18) | (OPCODE == 20) | (OPCODE == 22) | ((OPCODE > 47) & (OPCODE < 80) & (OPCODE % 2 == 1)); WRITES = (OPCODE > 23) & (OPCODE < 28); JUMPS = (OPCODE > 95) & (OPCODE < 104); PORTS = (OPCODE == 112) | (OPCODE == 113); COMPUTES = ((OPCODE > 35) & (OPCODE < 40)) | ((OPCODE > 47) & (OPCODE < 86))`
- **How long it is**, 10 V, 256 rows, passed:
  `LENGTH = VALID * (1 + (PORTS | (OPCODE == 16) | (OPCODE == 19) | (OPCODE == 21) | (OPCODE == 85) | ((OPCODE > 47) & (OPCODE < 80) & (OPCODE % 4 == 0))) + 2 * (READS | WRITES | JUMPS))`

## Making the board

It is a module: WRITES has no screw. A board has 12 of them; without a screw it is a module. Use it inside another drawing.

## What it is good for

- A processor of your own that runs programs of the E8
- Shows what a computer is doing

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
