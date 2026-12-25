# Air compressor

Draws in 250 litres a minute and presses them to up to 8 bar. It runs while ON is high, or always when nothing is wired to ON. Give it a tank.

| | |
|---|---|
| Identifier | `air_compressor` |
| Era | Era VII, Precision Engineering |
| Category | Fluid power |
| Required research | Stage 58, Air that works |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Compressor head](../materials/compressor_head.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Silencer](../materials/silencer.md) → 1 [Air compressor](../power/air_compressor.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 1 [Compressor head](../materials/compressor_head.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Silencer](../materials/silencer.md) → 1 [Air compressor](../power/air_compressor.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Compressor head](../materials/compressor_head.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Silencer](../materials/silencer.md) → 1 [Air compressor](../power/air_compressor.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | L, N, +, -, ON, READY |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 2600.0 W |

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

[Compressor head](../materials/compressor_head.md), [Motor kit, 230 V](../materials/motor_kit.md), [Steel sheet](../materials/steel_sheet.md), [Switch box](../materials/electrical_enclosure.md), [Silencer](../materials/silencer.md)

[All power](README.md)
