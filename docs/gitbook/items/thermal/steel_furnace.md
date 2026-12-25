# Steel furnace

Burns the carbon out of cast iron until steel is left. Also melts scrap.

| | |
|---|---|
| Identifier | `steel_furnace` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 16, Iron and steel |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 12 [Refractory brick](../materials/refractory_brick.md), 6 [Furnace lining](../materials/furnace_lining.md), 8 [Cast iron](../materials/cast_iron.md), 4 [Anchor bolt](../materials/anchor_bolt.md) → 1 [Steel furnace](../thermal/steel_furnace.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
| Input ports | goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: [Coke](../materials/coke.md), [Coal](../resources/coal.md). Up to 14400 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 3 [Cast iron](../materials/cast_iron.md), 1 [Crushed limestone](../materials/crushed_limestone.md) → 3 [Steel ingot](../materials/steel_ingot.md), 1 [Slag](../materials/slag.md) (260 kJ of fire, 3.3 runs a minute in a hot fire)
- 3 [Refined iron](../materials/refined_iron.md), 1 [Coke](../materials/coke.md) → 3 [Steel ingot](../materials/steel_ingot.md) (300 kJ of fire, 2.9 runs a minute in a hot fire)
- 6 [Steel scrap](../materials/steel_scrap.md) → 2 [Steel ingot](../materials/steel_ingot.md), 1 [Slag](../materials/slag.md) (160 kJ of fire, 5.4 runs a minute in a hot fire)

### What its panel says, and what to do

- NO FUEL
- HEATING UP
- DAMPER CLOSED
- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more

## Main uses

- Placed in the world.

## Related

[Refractory brick](../materials/refractory_brick.md), [Furnace lining](../materials/furnace_lining.md), [Cast iron](../materials/cast_iron.md), [Anchor bolt](../materials/anchor_bolt.md)

[All thermal](README.md)
