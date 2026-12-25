# Crusher

Grinds ore, or stone into gravel. Output leaves on the side away from the shaft.

| | |
|---|---|
| Identifier | `crusher` |
| Era | Era I, Mechanical Age |
| Category | Processing |
| Required research | Stage 1, Primitive workshop |
| Workstation | By hand |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- By hand: 4 [Wood](../resources/wood.md), 6 [Stone](../resources/stone.md), 2 [Ore](../resources/ore.md) → 1 [Crusher](../manufacturing/crusher.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Ore](../resources/ore.md) → 1 [Crushed ore](../materials/crushed_ore.md) (11.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Stone](../resources/stone.md) → 2 [Gravel](../materials/gravel.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Slag](../materials/slag.md) → 1 [Gravel](../materials/gravel.md) (9.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Limestone](../resources/limestone.md) → 2 [Crushed limestone](../materials/crushed_limestone.md) (13.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Iron ore](../resources/iron_ore.md) → 1 [Crushed iron ore](../materials/crushed_iron_ore.md) (16.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Copper ore](../resources/copper_ore.md) → 1 [Crushed copper ore](../materials/crushed_copper_ore.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Wood](../resources/wood.md), [Stone](../resources/stone.md), [Ore](../resources/ore.md)

[All manufacturing](README.md)
