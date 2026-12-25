# Industrial furnace

Melts washed iron, copper, tin and bronze four at a time. Needs a reinforced foundation.

| | |
|---|---|
| Identifier | `industrial_furnace` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 17, Heat under control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Furnace lining](../materials/furnace_lining.md), 8 [Fired brick](../materials/fired_brick.md), 4 [Steel plate](../materials/steel_plate.md), 2 [Insulation panel](../materials/insulation_panel.md), 8 [Rivets](../materials/rivet.md) → 1 [Industrial furnace](../thermal/industrial_furnace.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
| Input ports | goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: [Coal](../resources/coal.md), [Coke](../materials/coke.md), [Charcoal](../materials/charcoal.md). Up to 9600 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 4 [Iron concentrate](../materials/iron_concentrate.md) → 4 [Refined iron](../materials/refined_iron.md), 1 [Slag](../materials/slag.md) (180 kJ of fire, 3.2 runs a minute in a hot fire)
- 4 [Copper concentrate](../materials/copper_concentrate.md) → 4 [Refined copper](../materials/refined_copper.md), 1 [Slag](../materials/slag.md) (150 kJ of fire, 3.8 runs a minute in a hot fire)
- 6 [Tin ore](../resources/tin_ore.md) → 4 [Tin ingot](../materials/tin_ingot.md), 2 [Slag](../materials/slag.md) (120 kJ of fire, 4.8 runs a minute in a hot fire)
- 6 [Refined copper](../materials/refined_copper.md), 2 [Tin ingot](../materials/tin_ingot.md) → 8 [Bronze ingot](../materials/bronze_ingot.md) (140 kJ of fire, 4.1 runs a minute in a hot fire)
- 8 [Slag](../materials/slag.md), 1 [Coke](../materials/coke.md) → 1 [Lead ingot](../materials/lead_ingot.md), 6 [Gravel](../materials/gravel.md) (120 kJ of fire, 4.8 runs a minute in a hot fire)

### What its panel says, and what to do

- NO FUEL
- HEATING UP
- DAMPER CLOSED
- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more

## Main uses

- Goes into: [Electric melting furnace](../electrical/electric_arc_furnace.md)

## Related

[Furnace lining](../materials/furnace_lining.md), [Fired brick](../materials/fired_brick.md), [Steel plate](../materials/steel_plate.md), [Insulation panel](../materials/insulation_panel.md), [Rivets](../materials/rivet.md), [Electric melting furnace](../electrical/electric_arc_furnace.md)

[All thermal](README.md)
