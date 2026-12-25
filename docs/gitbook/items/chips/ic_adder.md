# Adder chip

Two numbers of four bits and a carry. CO leads to CI of the next one.

| | |
|---|---|
| Identifier | `ic_adder` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 24 [NPN transistor](../components/npn_transistor.md), 12 [Carbon resistor](../components/carbon_resistor.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Adder chip](../chips/ic_adder.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Adder chip](../chips/ic_adder.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 A0, 2 B0, 3 A1, 4 B1, 5 A2, 6 B2, 7 CI, 8 GND, 9 CO, 10 A3, 11 B3, 12 S0, 13 S1, 14 S2, 15 S3, 16 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
x0=XOR(A0,B0)  S0=XOR(x0,CI)  g0=AND(A0,B0)  p0=AND(x0,CI)  c1=OR(g0,p0)  x1=XOR(A1,B1)
S1=XOR(x1,c1)  g1=AND(A1,B1)  p1=AND(x1,c1)  c2=OR(g1,p1)  x2=XOR(A2,B2)  S2=XOR(x2,c2)
g2=AND(A2,B2)  p2=AND(x2,c2)  c3=OR(g2,p2)  x3=XOR(A3,B3)  S3=XOR(x3,c3)  g3=AND(A3,B3)
p3=AND(x3,c3)  CO=OR(g3,p3)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Four-bit adder: Screws 1 to 4 and 5 to 8 are two numbers, 9 to 12 their sum.

## Main uses

- Used by hand, as described above.

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md)

[All integrated circuits](README.md)
