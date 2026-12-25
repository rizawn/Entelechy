# Silicon furnace

An arc between two carbon rods. Turns quartz powder and coke into silicon, and melts it again until it is clean.

| | |
|---|---|
| Identifier | `silicon_furnace` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Furnace lining](../materials/furnace_lining.md), 4 [Copper bar](../materials/copper_bar.md), 4 [Steel plate](../materials/steel_plate.md), 2 [Insulation panel](../materials/insulation_panel.md), 2 [Terminal block](../materials/terminal_block.md) → 1 [Silicon furnace](../thermal/silicon_furnace.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: none. Up to 4800 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 8500.0 W |

### Recipes

- 3 [Quartz powder](../materials/quartz_powder.md), 2 [Coke](../materials/coke.md) → 2 [Industrial silicon](../materials/industrial_silicon.md) (120 kJ of fire, 2.4 runs a minute in a hot fire)
- 3 [Industrial silicon](../materials/industrial_silicon.md), 1 [Limestone powder](../materials/limestone_powder.md) → 2 [Refined silicon](../materials/refined_silicon.md), 1 [Slag](../materials/slag.md) (90 kJ of fire, 3.2 runs a minute in a hot fire)

### What its panel says, and what to do

- NO FUEL
- HEATING UP
- DAMPER CLOSED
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

[Furnace lining](../materials/furnace_lining.md), [Copper bar](../materials/copper_bar.md), [Steel plate](../materials/steel_plate.md), [Insulation panel](../materials/insulation_panel.md), [Terminal block](../materials/terminal_block.md)

[All thermal](README.md)
