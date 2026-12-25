# Grindstone

Grinds stone blocks flat and copper edges sharp.

| | |
|---|---|
| Identifier | `grinder` |
| Era | Era I, Mechanical Age |
| Category | Processing |
| Required research | Stage 3, Mechanical transmission |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine frame](../materials/frame.md), 1 [Shaft](../power/shaft.md), 8 [Stone](../resources/stone.md) → 1 [Grindstone](../manufacturing/grinder.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.8 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 2 [Stone](../resources/stone.md) → 1 [Stone block](../materials/stone_block.md) (12.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Copper plate](../materials/copper_plate.md) → 1 [Blade](../materials/blade.md) (7.0 N·m, 15.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Placed in the world.

## Related

[Machine frame](../materials/frame.md), [Shaft](../power/shaft.md), [Stone](../resources/stone.md)

[All manufacturing](README.md)
