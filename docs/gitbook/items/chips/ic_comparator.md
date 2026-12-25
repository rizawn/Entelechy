# Comparator chip

Tells whether four bits A are less than B, equal or greater.

| | |
|---|---|
| Identifier | `ic_comparator` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 32, Digital logic |
| Workstation | Electronics workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 24 [NPN transistor](../components/npn_transistor.md), 12 [Carbon resistor](../components/carbon_resistor.md), 1 [Ceramic plate](../materials/ceramic_substrate.md), 1 [Lead frame](../materials/lead_frame.md) → 1 [Comparator chip](../chips/ic_comparator.md) (needs a [Tweezers](../tools/tweezers.md) in the bag)
- Packaging press: 1 [Mounted logic die](../materials/mounted_logic_die.md), 1 [Chip package](../materials/ic_package.md) → 1 [Comparator chip](../chips/ic_comparator.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | chip |
| Pins | 1 A0, 2 A1, 3 A2, 4 A3, 5 B0, 6 B1, 7 GND, 8 B2, 9 B3, 10 LT, 11 EQ, 12 GT, 13 E, 14 VCC |
| Supply | 3 to 18 V between VCC and GND |
| Current, at most | 50 mA |

### Inside

The game runs these gates, nothing else:

```
e0=XNOR(A0,B0)  e1=XNOR(A1,B1)  e2=XNOR(A2,B2)  e3=XNOR(A3,B3)  EQ=AND(e0,e1,e2,e3,E)  n0=NOT(B0)
n1=NOT(B1)  n2=NOT(B2)  n3=NOT(B3)  g3=AND(A3,n3)  g2=AND(e3,A2,n2)  g1=AND(e3,e2,A1,n1)
g0=AND(e3,e2,e1,A0,n0)  g=OR(g3,g2,g1,g0)  GT=AND(g,E)  l=NOR(g,EQ)  LT=AND(l,E)
```

### What ends it

- More than 18 V, or its supply the wrong way round
- An output that is held down by force: two outputs on one line that want different things
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Board tester](../manufacturing/board_tester.md), [Wafer tester](../manufacturing/chip_tester.md), [Item reader](../electronics/item_reader.md)

## Related

[NPN transistor](../components/npn_transistor.md), [Carbon resistor](../components/carbon_resistor.md), [Ceramic plate](../materials/ceramic_substrate.md), [Lead frame](../materials/lead_frame.md), [Mounted logic die](../materials/mounted_logic_die.md), [Chip package](../materials/ic_package.md), [Board tester](../manufacturing/board_tester.md), [Wafer tester](../manufacturing/chip_tester.md), [Item reader](../electronics/item_reader.md)

[All integrated circuits](README.md)
