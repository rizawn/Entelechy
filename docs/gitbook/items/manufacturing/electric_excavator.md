# Electric excavator

A chain of buckets on direct current, 120 V. Levels 15 by 15 cells behind it, up to 15 m deep into a slope.

| | |
|---|---|
| Identifier | `electric_excavator` |
| Era | Era 1.5, Steambridge |
| Category | Processing |
| Required research | Stage 25, Electromechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 3 [Steel machine frame](../materials/steel_frame.md), 1 [Heavy direct current motor](../electrical/heavy_dc_motor.md), 1 [Industrial gearbox](../power/industrial_gearbox.md), 8 [Steel plate](../materials/steel_plate.md), 4 [Machined gear](../materials/steel_gear.md), 4 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Electric excavator](../manufacturing/electric_excavator.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.4 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | +, - |
| Current | direct |
| Rated voltage | 120.0 V |
| Rated power | 2000.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 88 % |

### Recipes

- from the patch → 8 [Soil](../resources/soil.md) (95.0 N·m, 7.5 runs a minute at 60 rpm)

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

[Steel machine frame](../materials/steel_frame.md), [Heavy direct current motor](../electrical/heavy_dc_motor.md), [Industrial gearbox](../power/industrial_gearbox.md), [Steel plate](../materials/steel_plate.md), [Machined gear](../materials/steel_gear.md), [Industrial bearing](../materials/industrial_bearing.md)

[All manufacturing](README.md)
