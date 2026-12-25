# Industrial concrete mixer

Double batches, 240 litres of its own water. Feed it by belt and let a belt carry the concrete to the site.

| | |
|---|---|
| Identifier | `concrete_mixer_2` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 19, Precision manufacturing |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 4 [Steel plate](../materials/steel_plate.md), 2 [Machined gear](../materials/steel_gear.md), 2 [Industrial bearing](../materials/industrial_bearing.md), 1 [Industrial pump](../fluids/industrial_pump.md) → 1 [Industrial concrete mixer](../manufacturing/concrete_mixer_2.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | shaft at the back; water at the left; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 2.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms; 240 litres of water |
| Replaced in place by | [Electric concrete mixer](../manufacturing/electric_concrete_mixer.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 2 [Cement powder](../materials/cement.md), 4 [Sand](../resources/sand.md), 6 [Gravel](../materials/gravel.md) → 12 [Wet concrete](../materials/wet_concrete.md) (20 litres of water a run, 45.0 N·m, 3.8 runs a minute at 60 rpm)
- 2 [Cement powder](../materials/cement.md), 4 [Fine sand](../materials/fine_sand.md) → 12 [Mortar](../materials/mortar.md) (12 litres of water a run, 30.0 N·m, 5.0 runs a minute at 60 rpm)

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

- Goes into: [Electric concrete mixer](../manufacturing/electric_concrete_mixer.md), [Mixer wagon](../materials/mixer_wagon.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Steel plate](../materials/steel_plate.md), [Machined gear](../materials/steel_gear.md), [Industrial bearing](../materials/industrial_bearing.md), [Industrial pump](../fluids/industrial_pump.md), [Electric concrete mixer](../manufacturing/electric_concrete_mixer.md), [Mixer wagon](../materials/mixer_wagon.md)

[All manufacturing](README.md)
