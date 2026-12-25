# Sawmill

Saws wood into planks or timber, and planks into shingles.

| | |
|---|---|
| Identifier | `sawmill` |
| Era | Era I, Mechanical Age |
| Category | Processing |
| Required research | Stage 2, Manual mechanics |
| Workstation | By hand |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- By hand: 6 [Wood](../resources/wood.md), 4 [Stone](../resources/stone.md), 2 [Crushed ore](../materials/crushed_ore.md) → 1 [Sawmill](../manufacturing/sawmill.md)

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

- 1 [Wood](../resources/wood.md) → 2 [Planks](../materials/planks.md) (13.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Wood](../resources/wood.md) → 1 [Timber](../materials/timber.md), 1 [Bark](../resources/bark.md) (10.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Planks](../materials/planks.md) → 3 [Shingles](../materials/shingle.md) (8.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Wood](../resources/wood.md), [Stone](../resources/stone.md), [Crushed ore](../materials/crushed_ore.md)

[All manufacturing](README.md)
