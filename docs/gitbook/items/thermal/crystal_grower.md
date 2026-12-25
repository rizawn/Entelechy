# Crystal grower

Pulls one single crystal out of molten silicon, a hair at a time. Its walls want cooling water.

| | |
|---|---|
| Identifier | `crystal_grower` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 6 [Heating wire](../materials/heating_wire.md), 2 [Glass pane](../materials/glass_pane.md), 1 [Induction motor](../electrical/induction_motor.md), 2 [Precision gear](../materials/precision_gear.md), 4 [Copper tube](../materials/copper_tube.md) → 1 [Crystal grower](../thermal/crystal_grower.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | water at the right, left; cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: none. Up to 2400 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms; 60 litres of water |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 4200.0 W |

### Recipes

- 3 [Refined silicon](../materials/refined_silicon.md) → 2 [Electronic silicon](../materials/electronic_silicon.md) (5 litres of water a run, 100 kJ of fire, 1.4 runs a minute in a hot fire)
- 4 [Electronic silicon](../materials/electronic_silicon.md), 1 [Quartz crucible](../materials/quartz_crucible.md) → 1 [Silicon crystal](../materials/silicon_crystal.md) (10 litres of water a run, 160 kJ of fire, 0.9 runs a minute in a hot fire)

### What its panel says, and what to do

- NO FUEL
- HEATING UP
- DAMPER CLOSED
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

[Steel machine frame](../materials/steel_frame.md), [Heating wire](../materials/heating_wire.md), [Glass pane](../materials/glass_pane.md), [Induction motor](../electrical/induction_motor.md), [Precision gear](../materials/precision_gear.md), [Copper tube](../materials/copper_tube.md)

[All thermal](README.md)
