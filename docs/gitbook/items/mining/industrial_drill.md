# Industrial drill

Two heads on a line shaft, down to the intermediate layer. Its front cell has to stand on the ore.

| | |
|---|---|
| Identifier | `industrial_drill` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 20, Mining and transport |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 2 [Drill head](../materials/drill_head.md), 4 [Machined gear](../materials/steel_gear.md), 2 [Industrial bearing](../materials/industrial_bearing.md), 1 [Machine casing](../materials/machine_casing.md) → 1 [Industrial drill](../mining/industrial_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 3.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric mining drill](../manufacturing/electric_drill.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- from the patch → 2 [Ore](../resources/ore.md) (60.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 2 [Stone](../resources/stone.md) (52.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Coal](../resources/coal.md) (44.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Iron ore](../resources/iron_ore.md) (60.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Copper ore](../resources/copper_ore.md) (56.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Clay](../resources/clay.md) (28.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Sand](../resources/sand.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Limestone](../resources/limestone.md) (52.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Gravel](../materials/gravel.md) (28.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Tin ore](../resources/tin_ore.md) (56.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Silica sand](../resources/silica_sand.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Fireclay](../resources/fireclay.md) (32.0 N·m, 7.5 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied
- USED UP: this patch has nothing left. Move the drill

## Main uses

- Goes into: [Electric mining drill](../manufacturing/electric_drill.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Drill head](../materials/drill_head.md), [Machined gear](../materials/steel_gear.md), [Industrial bearing](../materials/industrial_bearing.md), [Machine casing](../materials/machine_casing.md), [Electric mining drill](../manufacturing/electric_drill.md)

[All mining](README.md)
