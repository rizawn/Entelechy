# Polymer processor

A closed vessel and a heated screw. Makes polymer out of tar and coal, and gives it the kind that is asked for: soft, stiff, insulating or heat-proof.

| | |
|---|---|
| Identifier | `polymer_processor` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Processing |
| Required research | Stage 36, Materials engineering |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 4 [Steel plate](../materials/steel_plate.md), 4 [Heating wire](../materials/heating_wire.md), 1 [Induction motor](../electrical/induction_motor.md), 3 [Copper tube](../materials/copper_tube.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Polymer processor](../thermal/polymer_processor.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | water at the right, left; cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: none. Up to 1200 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms; 60 litres of water |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 3000.0 W |

### Recipes

- 1 [Coal tar](../materials/coal_tar.md), 1 [Charcoal](../materials/charcoal.md) → 3 [Polymer feedstock](../materials/polymer_precursor.md) (2 litres of water a run, 40 kJ of fire, 1.8 runs a minute in a hot fire)
- 2 [Polymer feedstock](../materials/polymer_precursor.md) → 4 [Polymer pellets](../materials/polymer_pellets.md) (2 litres of water a run, 30 kJ of fire, 2.4 runs a minute in a hot fire)
- 2 [Polymer pellets](../materials/polymer_pellets.md), 1 [Rubber gel](../materials/rubber_gel.md) → 3 [Flexible polymer](../materials/flexible_polymer.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 2 [Polymer pellets](../materials/polymer_pellets.md), 1 [Limestone powder](../materials/limestone_powder.md) → 3 [Rigid polymer](../materials/rigid_polymer.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 2 [Polymer pellets](../materials/polymer_pellets.md), 1 [Ceramic powder](../materials/ceramic_powder.md) → 3 [Insulating polymer](../materials/insulation_polymer.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 2 [Rubber gel](../materials/rubber_gel.md), 1 [Ash](../materials/ash.md) → 3 [Refined rubber](../materials/refined_rubber.md) (1 litres of water a run, 20 kJ of fire, 3.6 runs a minute in a hot fire)
- 2 [Refined rubber](../materials/refined_rubber.md), 1 [Insulating polymer](../materials/insulation_polymer.md) → 3 [Electrical rubber](../materials/electrical_rubber.md) (20 kJ of fire, 3.6 runs a minute in a hot fire)
- 1 [Flexible polymer](../materials/flexible_polymer.md) → 4 [Cable jacket](../materials/cable_jacket.md) (1 litres of water a run, 10 kJ of fire, 7.2 runs a minute in a hot fire)
- 1 [Heat-proof polymer](../materials/heat_polymer.md), 1 [Reinforced insulation](../materials/reinforced_insulation.md) → 6 [Heat-proof cable jacket](../materials/heat_cable_jacket.md) (1 litres of water a run, 15 kJ of fire, 4.8 runs a minute in a hot fire)
- 2 [Rigid polymer](../materials/rigid_polymer.md) → 3 [Polymer stock](../materials/polymer_stock.md) (30.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Rigid polymer](../materials/rigid_polymer.md) → 6 [Printing wire](../materials/print_wire.md) (25.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Steel machine frame](../materials/steel_frame.md), [Steel plate](../materials/steel_plate.md), [Heating wire](../materials/heating_wire.md), [Induction motor](../electrical/induction_motor.md), [Copper tube](../materials/copper_tube.md), [Switch box](../materials/electrical_enclosure.md)

[All thermal](README.md)
