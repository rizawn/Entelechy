# Electric crusher

Jaws for four pieces at a time. Wants the torque of an engine. Jaws for four pieces on their own motor.

| | |
|---|---|
| Identifier | `electric_crusher` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Ore crusher](../manufacturing/ore_crusher.md), 1 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric crusher](../manufacturing/electric_crusher.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | current, see below |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | U, V, W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Rated power | 1500.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 87 % |

### Recipes

- 4 [Iron ore](../resources/iron_ore.md) → 4 [Crushed iron ore](../materials/crushed_iron_ore.md) (60.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Copper ore](../resources/copper_ore.md) → 4 [Crushed copper ore](../materials/crushed_copper_ore.md) (55.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Limestone](../resources/limestone.md) → 8 [Crushed limestone](../materials/crushed_limestone.md) (50.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Stone](../resources/stone.md) → 8 [Gravel](../materials/gravel.md) (55.0 N·m, 7.5 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Ore crusher](../manufacturing/ore_crusher.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
