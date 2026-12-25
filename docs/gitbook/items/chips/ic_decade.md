# Decade counter chip

0 to 9. CO is high at 9.

| | |
|---|---|
| Identifier | `ic_decade` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 32 [NPN transistor](../components/npn_transistor.md), 16 [Carbon resistor](../components/carbon_resistor.md), 2 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Decade counter chip](../chips/ic_decade.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Decade counter chip](../chips/ic_decade.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 C, 2 R, 3 EN, 4 Q0, 5 GND, 6 Q1, 7 Q2, 8 Q3, 9 CO, 10 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
nine=AND(Q0,Q3)  other=NOT(nine)  t1=AND(EN,Q0,other)  t2=AND(EN,Q0,Q1)  u3=AND(EN,Q0,Q1,Q2)
CO=AND(EN,nine)  t3=OR(u3,CO)  x0=XOR(Q0,EN)  x1=XOR(Q1,t1)  x2=XOR(Q2,t2)  x3=XOR(Q3,t3)
Q0=DFF(x0,C,R)  Q1=DFF(x1,C,R)  Q2=DFF(x2,C,R)  Q3=DFF(x3,C,R)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Counter with a figure: An adjustable clock, a decade counter, a decoder and seven strokes. Screw 1 starts it again from 0.

## Main uses

- Used by hand, as described above.

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md)

[All integrated circuits](README.md)
