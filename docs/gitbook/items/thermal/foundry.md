# Foundry

Pours iron and bronze into sand moulds. Needs a casting frame built in and fresh foundry sand.

| | |
|---|---|
| Identifier | `foundry` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 16, Iron and steel |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 8 [Fired brick](../materials/fired_brick.md), 2 [Furnace lining](../materials/furnace_lining.md), 2 [Iron plate](../materials/iron_plate.md), 1 [Crucible](../tools/crucible.md) → 1 [Foundry](../thermal/foundry.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: [Coke](../materials/coke.md), [Coal](../resources/coal.md), [Charcoal](../materials/charcoal.md). Up to 4800 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Cast iron](../materials/cast_iron.md), 1 [Foundry sand](../materials/foundry_sand.md) → 1 [Gear casting](../materials/gear_casting.md), 1 [Burnt moulding sand](../materials/foundry_waste.md) (60 kJ of fire, 4.8 runs a minute in a hot fire)
- 1 [Cast iron](../materials/cast_iron.md), 1 [Foundry sand](../materials/foundry_sand.md) → 2 [Housing casting](../materials/housing_casting.md), 1 [Burnt moulding sand](../materials/foundry_waste.md) (60 kJ of fire, 4.8 runs a minute in a hot fire)
- 3 [Cast iron](../materials/cast_iron.md), 2 [Foundry sand](../materials/foundry_sand.md) → 1 [Cylinder casting](../materials/cylinder_casting.md), 2 [Burnt moulding sand](../materials/foundry_waste.md) (90 kJ of fire, 3.2 runs a minute in a hot fire)
- 3 [Cast iron](../materials/cast_iron.md), 2 [Foundry sand](../materials/foundry_sand.md) → 1 [Machine casing](../materials/machine_casing.md), 2 [Burnt moulding sand](../materials/foundry_waste.md) (90 kJ of fire, 3.2 runs a minute in a hot fire)
- 5 [Cast iron](../materials/cast_iron.md), 2 [Foundry sand](../materials/foundry_sand.md) → 1 [Flywheel rim](../materials/flywheel_rim.md), 2 [Burnt moulding sand](../materials/foundry_waste.md) (120 kJ of fire, 2.4 runs a minute in a hot fire)
- 1 [Bronze ingot](../materials/bronze_ingot.md), 1 [Foundry sand](../materials/foundry_sand.md) → 2 [Bronze bushing](../materials/bronze_bushing.md), 1 [Burnt moulding sand](../materials/foundry_waste.md) (40 kJ of fire, 7.2 runs a minute in a hot fire)
- 1 [Bronze ingot](../materials/bronze_ingot.md), 1 [Foundry sand](../materials/foundry_sand.md) → 2 [Bronze fitting](../materials/bronze_fitting.md), 1 [Burnt moulding sand](../materials/foundry_waste.md) (40 kJ of fire, 7.2 runs a minute in a hot fire)
- 2 [Bronze ingot](../materials/bronze_ingot.md), 1 [Foundry sand](../materials/foundry_sand.md) → 1 [Valve body](../materials/valve_body.md), 1 [Burnt moulding sand](../materials/foundry_waste.md) (50 kJ of fire, 5.8 runs a minute in a hot fire)
- 4 [Cast iron](../materials/cast_iron.md), 2 [Foundry sand](../materials/foundry_sand.md) → 1 [Robot foot](../materials/robot_foot.md) (80 kJ of fire, 3.6 runs a minute in a hot fire)
- 12 [Cast iron](../materials/cast_iron.md), 4 [Foundry sand](../materials/foundry_sand.md) → 1 [Machine bed](../materials/machine_bed.md) (120 kJ of fire, 2.4 runs a minute in a hot fire)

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

[Fired brick](../materials/fired_brick.md), [Furnace lining](../materials/furnace_lining.md), [Iron plate](../materials/iron_plate.md), [Crucible](../tools/crucible.md)

[All thermal](README.md)
