# Register chip, 8 bits

Eight bits with one clock. Its outputs let go of the bus while OE is low.

| | |
|---|---|
| Identifier | `ic_register_8` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 32 [NPN transistor](../components/npn_transistor.md), 16 [Carbon resistor](../components/carbon_resistor.md), 2 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Register chip, 8 bits](../chips/ic_register_8.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Register chip, 8 bits](../chips/ic_register_8.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 D0, 2 D1, 3 D2, 4 D3, 5 D4, 6 D5, 7 D6, 8 D7, 9 C, 10 LD, 11 GND, 12 R, 13 OE, 14 Q7, 15 Q6, 16 Q5, 17 Q4, 18 Q3, 19 Q2, 20 Q1, 21 Q0, 22 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
m0=MUX(q0,D0,LD)  m1=MUX(q1,D1,LD)  m2=MUX(q2,D2,LD)  m3=MUX(q3,D3,LD)  m4=MUX(q4,D4,LD)
m5=MUX(q5,D5,LD)  m6=MUX(q6,D6,LD)  m7=MUX(q7,D7,LD)  q0=DFF(m0,C,R)  q1=DFF(m1,C,R)
q2=DFF(m2,C,R)  q3=DFF(m3,C,R)  q4=DFF(m4,C,R)  q5=DFF(m5,C,R)  q6=DFF(m6,C,R)  q7=DFF(m7,C,R)
Q0=TRI(q0,OE)  Q1=TRI(q1,OE)  Q2=TRI(q2,OE)  Q3=TRI(q3,OE)  Q4=TRI(q4,OE)  Q5=TRI(q5,OE)
Q6=TRI(q6,OE)  Q7=TRI(q7,OE)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Character display](../components/character_display.md), [Logic analyzer](../electronics/logic_analyzer.md), [Keyboard](../electronics/keyboard.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Character display](../components/character_display.md), [Logic analyzer](../electronics/logic_analyzer.md), [Keyboard](../electronics/keyboard.md)

[All integrated circuits](README.md)
