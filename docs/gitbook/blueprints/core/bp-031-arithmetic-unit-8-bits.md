# BP-031 Arithmetic unit, 8 bits

Two numbers of eight bits and an order what to do with them: the part of a computer that calculates.

| | |
|---|---|
| Identifier | `BP-031` |
| Kind | Advanced logic |
| Required research | Stage 43, Arithmetic and order |
| Status | Available in current release |

## Signals

| Signal | Way | Screw of the housing |
|---|---|---|
| A0 | in | 1 |
| A1 | in | 2 |
| A2 | in | 3 |
| A3 | in | 4 |
| A4 | in | 5 |
| A5 | in | 6 |
| A6 | in | 7 |
| A7 | in | 8 |
| B0 | in | 9 |
| B1 | in | 10 |
| B2 | in | 11 |
| B3 | in | 12 |
| B4 | in | none, inside another drawing only |
| B5 | in | none, inside another drawing only |
| B6 | in | none, inside another drawing only |
| B7 | in | none, inside another drawing only |
| OP0 | in | none, inside another drawing only |
| OP1 | in | none, inside another drawing only |
| OP2 | in | none, inside another drawing only |
| RESULT0 | out | none, inside another drawing only |
| RESULT1 | out | none, inside another drawing only |
| RESULT2 | out | none, inside another drawing only |
| RESULT3 | out | none, inside another drawing only |
| RESULT4 | out | none, inside another drawing only |
| RESULT5 | out | none, inside another drawing only |
| RESULT6 | out | none, inside another drawing only |
| RESULT7 | out | none, inside another drawing only |
| CARRY | out | none, inside another drawing only |
| OVERFLOW | out | none, inside another drawing only |
| ZERO | out | none, inside another drawing only |
| SIGN | out | none, inside another drawing only |

## Schematic

No picture of it was taken yet.

Drawn with the usual settings. The same circuit in the words of the desk (part, then what each pin is joined to):

```
in A0@1
in A1@2
in A2@3
in A3@4
in A4@5
in A5@6
in A6@7
in A7@8
in B0@9
in B1@10
in B2@11
in B3@12
in B4
in B5
in B6
in B7
in OP0
in OP1
in OP2
out RESULT0
out RESULT1
out RESULT2
out RESULT3
out RESULT4
out RESULT5
out RESULT6
out RESULT7
out CARRY
out OVERFLOW
out ZERO
out SIGN
not OP0 n0
not OP1 n1
not OP2 n2
and n1 n2 sums
and sums OP0 less
xor B0 less b0
xor B1 less b1
xor B2 less b2
xor B3 less b3
xor B4 less b4
xor B5 less b5
xor B6 less b6
xor B7 less b7
BP-007(n=8,make=4) A0 A1 A2 A3 A4 A5 A6 A7 b0 b1 b2 b3 b4 b5 b6 b7 s0 s1 s2 s3 s4 s5 s6 s7 less co
and A0 B0 d0
and A1 B1 d1
and A2 B2 d2
and A3 B3 d3
and A4 B4 d4
and A5 B5 d5
and A6 B6 d6
and A7 B7 d7
or A0 B0 e0
or A1 B1 e1
or A2 B2 e2
or A3 B3 e3
or A4 B4 e4
or A5 B5 e5
or A6 B6 e6
or A7 B7 e7
xor A0 B0 f0
xor A1 B1 f1
xor A2 B2 f2
xor A3 B3 f3
xor A4 B4 f4
xor A5 B5 f5
xor A6 B6 f6
xor A7 B7 f7
BP-009(n=8,make=3) d0 d1 d2 d3 d4 d5 d6 d7 e0 e1 e2 e3 e4 e5 e6 e7 p0 p1 p2 p3 p4 p5 p6 p7 OP0
BP-009(n=8,make=3) f0 f1 f2 f3 f4 f5 f6 f7 - A0 A1 A2 A3 A4 A5 A6 q0 q1 q2 q3 q4 q5 q6 q7 OP0
BP-009(n=8,make=3) A1 A2 A3 A4 A5 A6 A7 - B0 B1 B2 B3 B4 B5 B6 B7 r0 r1 r2 r3 r4 r5 r6 r7 OP0
BP-009(n=8,make=3) s0 s1 s2 s3 s4 s5 s6 s7 p0 p1 p2 p3 p4 p5 p6 p7 u0 u1 u2 u3 u4 u5 u6 u7 OP1
BP-009(n=8,make=3) q0 q1 q2 q3 q4 q5 q6 q7 r0 r1 r2 r3 r4 r5 r6 r7 w0 w1 w2 w3 w4 w5 w6 w7 OP1
BP-009(n=8,make=3) u0 u1 u2 u3 u4 u5 u6 u7 w0 w1 w2 w3 w4 w5 w6 w7 RESULT0 RESULT1 RESULT2 RESULT3 RESULT4 RESULT5 RESULT6 RESULT7 OP2
xor co less c1
and c1 sums k0
BP-003(n=4,make=3) OP0 n1 OP2 A7 k1
BP-003(n=4,make=3) n0 OP1 OP2 A0 k2
BP-004(n=3,make=3) k0 k1 k2 CARRY
xnor A7 b7 same
xor A7 s7 turned
BP-003(n=3,make=3) same turned sums OVERFLOW
BP-004(n=4,make=3) RESULT0 RESULT1 RESULT2 RESULT3 z0
BP-004(n=4,make=3) RESULT4 RESULT5 RESULT6 RESULT7 z1
nor z0 z1 ZERO
and RESULT7 RESULT7 SIGN
```

## Dependencies

Built with: [BP-007 Full adder](bp-007-full-adder.md), [BP-009 Selector, 2 to 1](bp-009-selector-2-to-1.md), [BP-003 AND](bp-003-and.md), [BP-004 OR](bp-004-or.md).

## Component list

31 components, 149 nets, with the usual settings and everything inside counted.

| Component | Pieces |
|---|---|
| [Adder chip](../../items/chips/ic_adder.md) | 2 |
| [Selector chip](../../items/chips/ic_mux.md) | 12 |
| [Inverter chip](../../items/chips/ic_inverter.md) | 1 |
| [AND chip](../../items/chips/ic_and.md) | 5 |
| [XOR chip](../../items/chips/ic_xor.md) | 5 |
| [OR chip](../../items/chips/ic_or.md) | 4 |
| [XNOR chip](../../items/chips/ic_xnor.md) | 1 |
| [NOR chip](../../items/chips/ic_nor.md) | 1 |

## How it behaves

OP: 0 A + B, 1 A - B, 2 and, 3 or, 4 exclusive or, 5 A one place up, 6 A one place down, 7 B. CARRY is the carry of a sum, the borrow of a difference, the bit that falls out of a shift and low for the rest. OVERFLOW counts for numbers with a sign. It has 31 signals: a module.

## Test cases

These run when the drawing is tested at the desk, and again on the copper before a board is released.

- **Add**, 10 V, 256 rows, passed:
  `with OP=0; RESULT + CARRY * 256 == A + B; OVERFLOW = ((A > 127) == (B > 127)) & ((RESULT > 127) != (A > 127)); ZERO = RESULT == 0; SIGN = RESULT > 127`
- **Subtract**, 10 V, 256 rows, passed:
  `with OP=1; RESULT == A - B + CARRY * 256; OVERFLOW = ((A > 127) != (B > 127)) & ((RESULT > 127) != (A > 127)); ZERO = A == B`
- **And, or**, 10 V, 10 looks, passed:
  `OP=2 A=204 B=170 RESULT?136 CARRY?0 OVERFLOW?0 A=255 B=0 RESULT?0 ZERO?1 OP=3 A=204 B=170 RESULT?238 CARRY?0 OVERFLOW?0 A=255 B=0 RESULT?255 ZERO?0`
- **Exclusive or**, 10 V, 256 rows, passed:
  `with OP=4; RESULT = A ^ B; CARRY = 0; OVERFLOW = 0; ZERO = A == B`
- **Up**, 10 V, 256 rows, passed:
  `with OP=5; RESULT + CARRY * 256 == A * 2; OVERFLOW = 0`
- **Down**, 10 V, 256 rows, passed:
  `with OP=6; RESULT * 2 + CARRY == A; SIGN = 0`
- **B**, 10 V, 256 rows, passed:
  `with OP=7; RESULT = B; CARRY = 0`
- **At the ends**, 10 V, 17 looks, passed:
  `OP=0 A=255 B=1 RESULT?0 CARRY?1 ZERO?1 OVERFLOW?0 A=127 RESULT?128 CARRY?0 OVERFLOW?1 SIGN?1 OP=1 A=0 RESULT?255 CARRY?1 OVERFLOW?0 A=128 RESULT?127 CARRY?0 OVERFLOW?1 A=1 RESULT?0 ZERO?1 CARRY?0`

## Making the board

It is a module: B4 has no screw. A board has 12 of them; without a screw it is a module. Use it inside another drawing.

## What it is good for

- The heart of a processor of your own
- Takes the empty weight off a reading, then compares

## Used in

No other official blueprint uses it.

[All blueprints](README.md)
