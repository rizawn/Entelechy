# Register chip, 4 bits

Takes D at the edge while LD is high and shows it while OE is high.

| | |
|---|---|
| Identifier | `ic_register` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 24 [NPN transistor](../components/npn_transistor.md), 12 [Carbon resistor](../components/carbon_resistor.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Register chip, 4 bits](../chips/ic_register.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Register chip, 4 bits](../chips/ic_register.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 D0, 2 D1, 3 D2, 4 D3, 5 C, 6 LD, 7 GND, 8 R, 9 OE, 10 Q3, 11 Q2, 12 Q1, 13 Q0, 14 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
m0=MUX(q0,D0,LD)  m1=MUX(q1,D1,LD)  m2=MUX(q2,D2,LD)  m3=MUX(q3,D3,LD)  q0=DFF(m0,C,R)
q1=DFF(m1,C,R)  q2=DFF(m2,C,R)  q3=DFF(m3,C,R)  Q0=TRI(q0,OE)  Q1=TRI(q1,OE)  Q2=TRI(q2,OE)
Q3=TRI(q3,OE)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Register of four bits: Screws 1 to 4 are taken over when screw 5 rises, and stay at 6 to 9.

## Main uses

- Used by hand, as described above.

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md)

[All integrated circuits](README.md)
