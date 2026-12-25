# Concrete mixer

Turns cement, sand, gravel and water into wet concrete. Pour water in or lead a pipe to its side.

| | |
|---|---|
| Identifier | `concrete_mixer` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 15, Concrete |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine frame](../materials/frame.md), 4 [Iron plate](../materials/iron_plate.md), 2 [Iron gear](../materials/iron_gear.md), 2 [Bearing](../materials/bearing.md), 1 [Water pipe](../fluids/water_pipe.md) → 1 [Concrete mixer](../manufacturing/concrete_mixer.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; water at the right, left; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms; 60 litres of water |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Cement powder](../materials/cement.md), 2 [Sand](../resources/sand.md), 3 [Gravel](../materials/gravel.md) → 6 [Wet concrete](../materials/wet_concrete.md) (10 litres of water a run, 16.0 N·m, 3.8 runs a minute at 60 rpm)
- 1 [Cement powder](../materials/cement.md), 2 [Fine sand](../materials/fine_sand.md) → 6 [Mortar](../materials/mortar.md) (6 litres of water a run, 10.0 N·m, 5.0 runs a minute at 60 rpm)
- 1 [Cement powder](../materials/cement.md), 2 [Sand](../resources/sand.md), 3 [Gravel](../materials/gravel.md) → 6 [Dry concrete mix](../materials/dry_concrete_mix.md) (14.0 N·m, 5.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied
- NEEDS WATER: lead water to its side or pour a bucket in

## Main uses

- Placed in the world.

## Related

[Machine frame](../materials/frame.md), [Iron plate](../materials/iron_plate.md), [Iron gear](../materials/iron_gear.md), [Bearing](../materials/bearing.md), [Water pipe](../fluids/water_pipe.md)

[All manufacturing](README.md)
