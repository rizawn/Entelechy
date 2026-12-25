# Shift register chip

Eight bits that move one place at each edge while E is high.

| | |
|---|---|
| Identifier | `ic_shift` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 32 [NPN transistor](../components/npn_transistor.md), 16 [Carbon resistor](../components/carbon_resistor.md), 2 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Shift register chip](../chips/ic_shift.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Shift register chip](../chips/ic_shift.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 D, 2 C, 3 R, 4 E, 5 Q0, 6 Q1, 7 GND, 8 Q2, 9 Q3, 10 Q4, 11 Q5, 12 Q6, 13 Q7, 14 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
m0=MUX(Q0,D,E)  m1=MUX(Q1,Q0,E)  m2=MUX(Q2,Q1,E)  m3=MUX(Q3,Q2,E)  m4=MUX(Q4,Q3,E)
m5=MUX(Q5,Q4,E)  m6=MUX(Q6,Q5,E)  m7=MUX(Q7,Q6,E)  Q0=DFF(m0,C,R)  Q1=DFF(m1,C,R)  Q2=DFF(m2,C,R)
Q3=DFF(m3,C,R)  Q4=DFF(m4,C,R)  Q5=DFF(m5,C,R)  Q6=DFF(m6,C,R)  Q7=DFF(m7,C,R)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- Running light: A shift register that is fed what is not yet there. Eight lamps fill and empty.

## Main uses

- Goes into: [Serial interface](../components/serial_interface.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Serial interface](../components/serial_interface.md)

[All integrated circuits](README.md)
