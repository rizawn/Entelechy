# Oil cooler

Blows air through a bundle of tubes with oil in them. Takes four kilowatts of heat out of hot oil while its fan turns.

| | |
|---|---|
| Identifier | `oil_cooler` |
| Era | Era VII, Precision Engineering |
| Category | Fluid power |
| Required research | Stage 57, Oil under pressure |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Copper tube](../materials/copper_tube.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Oil cooler](../power/oil_cooler.md) (needs a [Wrench](../tools/wrench.md) in the bag)
- Industrial assembler: 6 [Copper tube](../materials/copper_tube.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Oil cooler](../power/oil_cooler.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 6 [Copper tube](../materials/copper_tube.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Oil cooler](../power/oil_cooler.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | L, N, +, - |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 250.0 W |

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

[Copper tube](../materials/copper_tube.md), [Steel sheet](../materials/steel_sheet.md), [Motor kit, 230 V](../materials/motor_kit.md), [Bronze fitting](../materials/bronze_fitting.md)

[All power](README.md)
