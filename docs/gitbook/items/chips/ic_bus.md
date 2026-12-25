# Bus chip

Eight lines, both ways: from A to B while DIR is high. E low separates both sides.

| | |
|---|---|
| Identifier | `ic_bus` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 24 [NPN transistor](../components/npn_transistor.md), 12 [Carbon resistor](../components/carbon_resistor.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Bus chip](../chips/ic_bus.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Bus chip](../chips/ic_bus.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 A0, 2 A1, 3 A2, 4 A3, 5 A4, 6 A5, 7 A6, 8 A7, 9 DIR, 10 GND, 11 E, 12 B7, 13 B6, 14 B5, 15 B4, 16 B3, 17 B2, 18 B1, 19 B0, 20 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
back=NOT(DIR)  f=AND(DIR,E)  r=AND(back,E)  B0=TRI(A0<,f)  B1=TRI(A1<,f)  B2=TRI(A2<,f)
B3=TRI(A3<,f)  B4=TRI(A4<,f)  B5=TRI(A5<,f)  B6=TRI(A6<,f)  B7=TRI(A7<,f)  A0=TRI(B0<,r)
A1=TRI(B1<,r)  A2=TRI(B2<,r)  A3=TRI(B3<,r)  A4=TRI(B4<,r)  A5=TRI(B5<,r)  A6=TRI(B6<,r)
A7=TRI(B7<,r)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Motherboard](../electronics/motherboard.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Motherboard](../electronics/motherboard.md)

[All integrated circuits](README.md)
