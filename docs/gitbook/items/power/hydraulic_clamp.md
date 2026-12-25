# Hydraulic clamp

Holds the work of the machine in front of it. That machine then works only while the clamp is tight.

| | |
|---|---|
| Identifier | `hydraulic_clamp` |
| Era | Era VII, Precision Engineering |
| Category | Fluid power |
| Required research | Stage 57, Oil under pressure |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 2 [Clamp arm](../materials/clamp_arm.md), 1 [Steel plate](../materials/steel_plate.md), 1 [Limit switch](../electrical/limit_switch.md) → 1 [Hydraulic clamp](../power/hydraulic_clamp.md) (needs a [Wrench](../tools/wrench.md) in the bag)
- Industrial assembler: 1 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 2 [Clamp arm](../materials/clamp_arm.md), 1 [Steel plate](../materials/steel_plate.md), 1 [Limit switch](../electrical/limit_switch.md) → 1 [Hydraulic clamp](../power/hydraulic_clamp.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 2 [Clamp arm](../materials/clamp_arm.md), 1 [Steel plate](../materials/steel_plate.md), 1 [Limit switch](../electrical/limit_switch.md) → 1 [Hydraulic clamp](../power/hydraulic_clamp.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, -, TIGHT |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.2 W |
| Resistance | 500.0 ohm |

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

[Hydraulic cylinder](../materials/hydraulic_cylinder.md), [Clamp arm](../materials/clamp_arm.md), [Steel plate](../materials/steel_plate.md), [Limit switch](../electrical/limit_switch.md)

[All power](README.md)
