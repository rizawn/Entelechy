# Electric concrete mixer

Double batches, 240 litres of its own water. Feed it by belt and let a belt carry the concrete to the site. Double batches on a building site that has no steam.

| | |
|---|---|
| Identifier | `electric_concrete_mixer` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Industrial concrete mixer](../manufacturing/concrete_mixer_2.md), 1 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric concrete mixer](../manufacturing/electric_concrete_mixer.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | water at the left; cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | current, see below |
| Buffer | 20 pieces of each material from belts and arms; 240 litres of water |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | U, V, W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Rated power | 1200.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 87 % |

### Recipes

- 2 [Cement powder](../materials/cement.md), 4 [Sand](../resources/sand.md), 6 [Gravel](../materials/gravel.md) → 12 [Wet concrete](../materials/wet_concrete.md) (20 litres of water a run, 45.0 N·m, 3.8 runs a minute at 60 rpm)
- 2 [Cement powder](../materials/cement.md), 4 [Fine sand](../materials/fine_sand.md) → 12 [Mortar](../materials/mortar.md) (12 litres of water a run, 30.0 N·m, 5.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- NEEDS WATER: lead water to its side or pour a bucket in
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Industrial concrete mixer](../manufacturing/concrete_mixer_2.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
