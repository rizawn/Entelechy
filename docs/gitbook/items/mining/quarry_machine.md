# Quarry machine

Breaks stone, limestone and gravel, much at a time. Not for ore.

| | |
|---|---|
| Identifier | `quarry_machine` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 20, Mining and transport |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 1 [Drill head](../materials/drill_head.md), 4 [Cutting tool](../materials/cutting_tool.md), 3 [Machined gear](../materials/steel_gear.md), 2 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Quarry machine](../mining/quarry_machine.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 3.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- from the patch → 3 [Stone](../resources/stone.md) (52.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 8 [Limestone](../resources/limestone.md) (52.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 8 [Gravel](../materials/gravel.md) (28.0 N·m, 5.0 runs a minute at 60 rpm)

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

- Placed in the world.

## Related

[Steel machine frame](../materials/steel_frame.md), [Drill head](../materials/drill_head.md), [Cutting tool](../materials/cutting_tool.md), [Machined gear](../materials/steel_gear.md), [Industrial bearing](../materials/industrial_bearing.md)

[All mining](README.md)
