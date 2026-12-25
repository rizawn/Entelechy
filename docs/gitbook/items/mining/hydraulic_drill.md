# Hydraulic deep drill

Oil turns it, slow and strong, down to the deep layer. One hydraulic unit of 20 litres a minute brings it close to its full speed; all the oil comes back.

| | |
|---|---|
| Identifier | `hydraulic_drill` |
| Era | Era VII, Precision Engineering |
| Category | Processing |
| Required research | Stage 57, Oil under pressure |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 5 [Steel machine frame](../materials/steel_frame.md), 8 [Drill head](../materials/drill_head.md), 2 [Hydraulic motor](../power/hydraulic_motor.md), 2 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 1 [Valve block](../materials/valve_block.md), 4 [Hydraulic hose](../materials/hydraulic_hose.md), 6 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Hydraulic deep drill](../mining/hydraulic_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | none |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.5 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- from the patch → 24 [Coal](../resources/coal.md) (139.333333333333 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 24 [Iron ore](../resources/iron_ore.md) (190.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 24 [Copper ore](../resources/copper_ore.md) (177.333333333333 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 24 [Clay](../resources/clay.md) (88.6666666666667 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 24 [Sand](../resources/sand.md) (76.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 24 [Limestone](../resources/limestone.md) (164.666666666667 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 24 [Gravel](../materials/gravel.md) (88.6666666666667 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 24 [Tin ore](../resources/tin_ore.md) (177.333333333333 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 24 [Silica sand](../resources/silica_sand.md) (76.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 24 [Fireclay](../resources/fireclay.md) (101.333333333333 N·m, 5.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- USED UP: this patch has nothing left. Move the drill

## Main uses

- Placed in the world.

## Related

[Steel machine frame](../materials/steel_frame.md), [Drill head](../materials/drill_head.md), [Hydraulic motor](../power/hydraulic_motor.md), [Hydraulic cylinder](../materials/hydraulic_cylinder.md), [Valve block](../materials/valve_block.md), [Hydraulic hose](../materials/hydraulic_hose.md), [Industrial bearing](../materials/industrial_bearing.md)

[All mining](README.md)
