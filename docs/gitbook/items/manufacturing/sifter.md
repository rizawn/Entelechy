# Sifter

Shakes copper grains out of crushed ore. The rest is gravel.

| | |
|---|---|
| Identifier | `sifter` |
| Era | Era I, Mechanical Age |
| Category | Processing |
| Required research | Stage 3, Mechanical transmission |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine frame](../materials/frame.md), 1 [Wooden gear](../materials/gear_wood.md), 4 [Planks](../materials/planks.md), 2 [Rope](../materials/rope.md) → 1 [Sifter](../manufacturing/sifter.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.6 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 2 [Crushed ore](../materials/crushed_ore.md) → 1 [Copper grit](../materials/copper_grit.md), 1 [Gravel](../materials/gravel.md) (5.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Sand](../resources/sand.md) → 1 [Fine sand](../materials/fine_sand.md) (4.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Burnt moulding sand](../materials/foundry_waste.md) → 1 [Foundry sand](../materials/foundry_sand.md), 1 [Gravel](../materials/gravel.md) (5.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Machine frame](../materials/frame.md), [Wooden gear](../materials/gear_wood.md), [Planks](../materials/planks.md), [Rope](../materials/rope.md)

[All manufacturing](README.md)
