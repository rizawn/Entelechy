# Composite press

Hot plates that press cloth, resin and copper into one board. Each kind of board stands something the others do not.

| | |
|---|---|
| Identifier | `composite_press` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Processing |
| Required research | Stage 36, Materials engineering |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 6 [Steel plate](../materials/steel_plate.md), 6 [Heating wire](../materials/heating_wire.md), 1 [Industrial piston](../materials/industrial_piston.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Composite press](../thermal/composite_press.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: none. Up to 1200 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 3500.0 W |

### Recipes

- 1 [Electrical rubber](../materials/electrical_rubber.md), 1 [Glass cloth](../materials/glass_cloth.md) → 3 [Reinforced insulation](../materials/reinforced_insulation.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 2 [Insulating paper](../materials/insulating_paper.md), 1 [Industrial resin](../materials/industrial_resin.md) → 4 [Resin paper board](../materials/paper_board.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 1 [Glass cloth](../materials/glass_cloth.md), 1 [Board resin](../materials/substrate_resin.md) → 4 [Fibreglass board](../materials/fibreglass_board.md) (25 kJ of fire, 2.9 runs a minute in a hot fire)
- 3 [Glass cloth](../materials/glass_cloth.md), 2 [Board resin](../materials/substrate_resin.md) → 3 [Reinforced board](../materials/reinforced_substrate.md) (35 kJ of fire, 2.1 runs a minute in a hot fire)
- 1 [Glass cloth](../materials/glass_cloth.md), 1 [Heat-proof polymer](../materials/heat_polymer.md), 1 [Dense ceramic](../materials/dense_ceramic.md) → 2 [Heat-proof board](../materials/heat_substrate.md) (40 kJ of fire, 1.8 runs a minute in a hot fire)
- 2 [Cooling plate](../materials/heat_plate.md), 1 [Insulating film](../materials/insulating_film.md), 1 [Thermal pad](../materials/thermal_pad.md) → 1 [Metal core board](../materials/metal_substrate.md) (30 kJ of fire, 2.4 runs a minute in a hot fire)
- 2 [Resin paper board](../materials/paper_board.md), 1 [Fine copper foil](../materials/fine_copper_foil.md) → 2 [Copper-clad paper board](../materials/clad_paper_board.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 2 [Fibreglass board](../materials/fibreglass_board.md), 3 [Fine copper foil](../materials/fine_copper_foil.md) → 2 [Copper-clad board](../materials/copper_clad_board.md) (25 kJ of fire, 2.9 runs a minute in a hot fire)
- 1 [Reinforced board](../materials/reinforced_substrate.md), 2 [Fine copper foil](../materials/fine_copper_foil.md) → 1 [Copper-clad reinforced board](../materials/clad_reinforced_board.md) (25 kJ of fire, 2.9 runs a minute in a hot fire)
- 1 [Heat-proof board](../materials/heat_substrate.md), 2 [Fine copper foil](../materials/fine_copper_foil.md) → 1 [Copper-clad heat-proof board](../materials/clad_heat_board.md) (25 kJ of fire, 2.9 runs a minute in a hot fire)
- 1 [Metal core board](../materials/metal_substrate.md), 1 [Fine copper foil](../materials/fine_copper_foil.md) → 1 [Copper-clad metal core board](../materials/clad_metal_board.md) (25 kJ of fire, 2.9 runs a minute in a hot fire)
- 1 [Refined rubber](../materials/refined_rubber.md), 1 [Ceramic powder](../materials/ceramic_powder.md) → 6 [Thermal pad](../materials/thermal_pad.md) (15 kJ of fire, 4.8 runs a minute in a hot fire)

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

[Steel machine frame](../materials/steel_frame.md), [Steel plate](../materials/steel_plate.md), [Heating wire](../materials/heating_wire.md), [Industrial piston](../materials/industrial_piston.md), [Switch box](../materials/electrical_enclosure.md)

[All thermal](README.md)
