# Foil mill

Six ground rolls behind each other. Copper foil and film of one even thickness, half as much again as a rolling mill makes of a strip.

| | |
|---|---|
| Identifier | `foil_mill` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Processing |
| Required research | Stage 36, Materials engineering |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 1 [Three-phase motor](../electrical/three_phase_motor.md), 6 [Steel rod](../materials/steel_rod.md), 4 [Precision gear](../materials/precision_gear.md), 4 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Foil mill](../manufacturing/foil_mill.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.2 N·m on top |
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
| Rated speed | 180.0 rpm |
| Efficiency | 88 % |

### Recipes

- 1 [Rigid polymer](../materials/rigid_polymer.md) → 3 [Polymer sheet](../materials/polymer_sheet.md) (30.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Copper strip](../materials/copper_strip.md) → 6 [Fine copper foil](../materials/fine_copper_foil.md) (45.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Insulating polymer](../materials/insulation_polymer.md) → 6 [Insulating film](../materials/insulating_film.md) (25.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Steel machine frame](../materials/steel_frame.md), [Three-phase motor](../electrical/three_phase_motor.md), [Steel rod](../materials/steel_rod.md), [Precision gear](../materials/precision_gear.md), [Industrial bearing](../materials/industrial_bearing.md)

[All manufacturing](README.md)
