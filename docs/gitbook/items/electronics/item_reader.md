# Item reader

Looks at the piece on a belt or in a route gate behind it. Choose three things: CLASS tells as a number which of them it is, 0 for anything else. MOVE is high while the belt runs, SPACE while there is room ahead.

| | |
|---|---|
| Identifier | `item_reader` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Electronics |
| Required research | Stage 41, Industrial control |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Sealed casing](../materials/sealed_casing.md), 4 [Photodiode](../components/photodiode.md), 4 [Light-emitting diode](../components/led.md), 1 [Comparator chip](../chips/ic_comparator.md), 1 [Clear glass](../materials/electronic_glass.md) → 1 [Item reader](../electronics/item_reader.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Sealed casing](../materials/sealed_casing.md), 4 [Photodiode](../components/photodiode.md), 4 [Light-emitting diode](../components/led.md), 1 [Comparator chip](../chips/ic_comparator.md), 1 [Clear glass](../materials/electronic_glass.md) → 1 [Item reader](../electronics/item_reader.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Sealed casing](../materials/sealed_casing.md), 4 [Photodiode](../components/photodiode.md), 4 [Light-emitting diode](../components/led.md), 1 [Comparator chip](../chips/ic_comparator.md), 1 [Clear glass](../materials/electronic_glass.md) → 1 [Item reader](../electronics/item_reader.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, -, VALID, CLASS0, CLASS1, MOVE, SPACE |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.3 W |
| Resistance | 330.0 ohm |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Sealed casing](../materials/sealed_casing.md), [Photodiode](../components/photodiode.md), [Light-emitting diode](../components/led.md), [Comparator chip](../chips/ic_comparator.md), [Clear glass](../materials/electronic_glass.md)

[All electronics and computers](README.md)
