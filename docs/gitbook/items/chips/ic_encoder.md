# Encoder chip

The number of the highest input that is high, in three bits. ANY tells whether there is one.

| | |
|---|---|
| Identifier | `ic_encoder` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 18 [NPN transistor](../components/npn_transistor.md), 9 [Carbon resistor](../components/carbon_resistor.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Encoder chip](../chips/ic_encoder.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Encoder chip](../chips/ic_encoder.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 I0, 2 I1, 3 I2, 4 I3, 5 I4, 6 I5, 7 GND, 8 I6, 9 I7, 10 A, 11 B, 12 C, 13 ANY, 14 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
C=OR(I4,I5,I6,I7)  n2=NOT(I2)  n4=NOT(I4)  n5=NOT(I5)  n6=NOT(I6)  o23=OR(I2,I3)  x=AND(o23,n4,n5)
B=OR(I6,I7,x)  y1=AND(I1,n2,n4,n6)  y3=AND(I3,n4,n6)  y5=AND(I5,n6)  A=OR(I7,y5,y3,y1)
ANY=OR(I0,I1,I2,I3,I4,I5,I6,I7)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Keyboard](../electronics/keyboard.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Keyboard](../electronics/keyboard.md)

[All integrated circuits](README.md)
