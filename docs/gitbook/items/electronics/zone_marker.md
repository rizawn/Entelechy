# Zone marker

Names a piece of room by a number. Robots whose programs claim that number take turns. BUSY is high while one is in it.

| | |
|---|---|
| Identifier | `zone_marker` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 49, The first arm |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Sealed casing](../materials/sealed_casing.md), 4 [Photodiode](../components/photodiode.md), 4 [Light-emitting diode](../components/led.md), 1 [Coloured lens](../materials/coloured_lens.md) → 1 [Zone marker](../electronics/zone_marker.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Sealed casing](../materials/sealed_casing.md), 4 [Photodiode](../components/photodiode.md), 4 [Light-emitting diode](../components/led.md), 1 [Coloured lens](../materials/coloured_lens.md) → 1 [Zone marker](../electronics/zone_marker.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Sealed casing](../materials/sealed_casing.md), 4 [Photodiode](../components/photodiode.md), 4 [Light-emitting diode](../components/led.md), 1 [Coloured lens](../materials/coloured_lens.md) → 1 [Zone marker](../electronics/zone_marker.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, -, BUSY |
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

[Sealed casing](../materials/sealed_casing.md), [Photodiode](../components/photodiode.md), [Light-emitting diode](../components/led.md), [Coloured lens](../materials/coloured_lens.md)

[All electronics and computers](README.md)
