# Fibre loom

Draws threads out of clear glass and weaves them into cloth.

| | |
|---|---|
| Identifier | `fibre_loom` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Processing |
| Required research | Stage 36, Materials engineering |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Induction motor](../electrical/induction_motor.md), 6 [Steel rod](../materials/steel_rod.md), 2 [Machine spindle](../materials/spindle.md), 2 [Machined gear](../materials/steel_gear.md) → 1 [Fibre loom](../manufacturing/fibre_loom.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.8 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 400.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 85 % |

### Recipes

- 1 [Clear glass](../materials/electronic_glass.md) → 6 [Glass fibre](../materials/glass_fibre.md) (10.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Glass fibre](../materials/glass_fibre.md) → 2 [Glass cloth](../materials/glass_cloth.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Steel machine frame](../materials/steel_frame.md), [Induction motor](../electrical/induction_motor.md), [Steel rod](../materials/steel_rod.md), [Machine spindle](../materials/spindle.md), [Machined gear](../materials/steel_gear.md)

[All manufacturing](README.md)
