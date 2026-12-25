# Industrial kiln

Burns raw mix to clinker, and fires bricks, insulators and coke by the load. Four times the fire of a brick kiln.

| | |
|---|---|
| Identifier | `industrial_kiln` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 14, Ground and cement |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 12 [Refractory brick](../materials/refractory_brick.md), 8 [Fired brick](../materials/fired_brick.md), 4 [Iron plate](../materials/iron_plate.md), 2 [Heat insulation](../materials/heat_insulation.md), 1 [Fastener pack](../materials/iron_fastener_pack.md) → 1 [Industrial kiln](../thermal/industrial_kiln.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: [Coke](../materials/coke.md), [Coal](../resources/coal.md), [Charcoal](../materials/charcoal.md), [Wood](../resources/wood.md), [Branch](../resources/branch.md). Up to 9600 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 4 [Raw cement mix](../materials/raw_cement_mix.md) → 3 [Clinker](../materials/clinker.md) (120 kJ of fire, 4.8 runs a minute in a hot fire)
- 6 [Clay](../resources/clay.md) → 6 [Fired brick](../materials/fired_brick.md) (100 kJ of fire, 5.8 runs a minute in a hot fire)
- 4 [Fireclay](../resources/fireclay.md), 1 [Silica sand](../resources/silica_sand.md) → 6 [Refractory brick](../materials/refractory_brick.md) (120 kJ of fire, 4.8 runs a minute in a hot fire)
- 3 [Clay](../resources/clay.md), 1 [Silica sand](../resources/silica_sand.md) → 6 [Ceramic insulator](../materials/ceramic_insulator.md) (100 kJ of fire, 5.8 runs a minute in a hot fire)
- 12 [Coal](../resources/coal.md) → 10 [Coke](../materials/coke.md), 3 [Coal tar](../materials/coal_tar.md) (150 kJ of fire, 3.8 runs a minute in a hot fire)
- 4 [Fireclay](../resources/fireclay.md), 2 [Silica sand](../resources/silica_sand.md) → 6 [Porcelain insulator](../materials/porcelain.md) (110 kJ of fire, 5.2 runs a minute in a hot fire)
- 4 [Quartz powder](../materials/quartz_powder.md), 1 [Fireclay](../resources/fireclay.md) → 2 [Quartz crucible](../materials/quartz_crucible.md) (120 kJ of fire, 4.8 runs a minute in a hot fire)
- 4 [Crushed iron ore](../materials/crushed_iron_ore.md), 2 [Clay](../resources/clay.md) → 10 [Ferrite core](../materials/ferrite_core.md) (100 kJ of fire, 5.8 runs a minute in a hot fire)
- 2 [Ceramic powder](../materials/ceramic_powder.md) → 2 [Dense ceramic](../materials/dense_ceramic.md) (80 kJ of fire, 7.2 runs a minute in a hot fire)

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

[Refractory brick](../materials/refractory_brick.md), [Fired brick](../materials/fired_brick.md), [Iron plate](../materials/iron_plate.md), [Heat insulation](../materials/heat_insulation.md), [Fastener pack](../materials/iron_fastener_pack.md)

[All thermal](README.md)
