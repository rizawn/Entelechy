# Blast furnace

Ore, coke and limestone go in, cast iron and slag come out. Burns coke or charcoal only. Needs a heavy foundation.

| | |
|---|---|
| Identifier | `blast_furnace` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 16, Iron and steel |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 16 [Refractory brick](../materials/refractory_brick.md), 6 [Furnace lining](../materials/furnace_lining.md), 8 [Iron plate](../materials/iron_plate.md), 4 [Metal tube](../materials/metal_tube.md), 4 [Anchor bolt](../materials/anchor_bolt.md) → 1 [Blast furnace](../thermal/blast_furnace.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 3: [Heavy machine foundation](../construction/heavy_foundation.md) |
| Input ports | goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: [Coke](../materials/coke.md), [Charcoal](../materials/charcoal.md). Up to 14400 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 4 [Iron concentrate](../materials/iron_concentrate.md), 2 [Coke](../materials/coke.md), 1 [Crushed limestone](../materials/crushed_limestone.md) → 4 [Cast iron](../materials/cast_iron.md), 2 [Slag](../materials/slag.md) (200 kJ of fire, 4.3 runs a minute in a hot fire)
- 6 [Crushed iron ore](../materials/crushed_iron_ore.md), 2 [Coke](../materials/coke.md), 2 [Crushed limestone](../materials/crushed_limestone.md) → 4 [Cast iron](../materials/cast_iron.md), 4 [Slag](../materials/slag.md) (240 kJ of fire, 3.6 runs a minute in a hot fire)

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

[Refractory brick](../materials/refractory_brick.md), [Furnace lining](../materials/furnace_lining.md), [Iron plate](../materials/iron_plate.md), [Metal tube](../materials/metal_tube.md), [Anchor bolt](../materials/anchor_bolt.md)

[All thermal](README.md)
