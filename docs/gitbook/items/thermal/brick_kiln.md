# Brick kiln

Fires clay and sand into bricks, insulators and crucibles. Needs fuel.

| | |
|---|---|
| Identifier | `brick_kiln` |
| Era | Era 1.5, Steambridge |
| Category | Processing |
| Required research | Stage 9, Phase B: Controlled heat |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Stone block](../materials/stone_block.md), 3 [Clay](../resources/clay.md), 1 [Copper plate](../materials/copper_plate.md) → 1 [Brick kiln](../thermal/brick_kiln.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | fire: [Coke](../materials/coke.md), [Coal](../resources/coal.md), [Charcoal](../materials/charcoal.md), [Wood](../resources/wood.md), [Branch](../resources/branch.md). Up to 2400 W of heat, 20 pieces of fuel inside |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 2 [Clay](../resources/clay.md) → 2 [Fired brick](../materials/fired_brick.md) (40 kJ of fire, 3.6 runs a minute in a hot fire)
- 2 [Clay](../resources/clay.md), 1 [Sand](../resources/sand.md) → 2 [Refractory brick](../materials/refractory_brick.md) (50 kJ of fire, 2.9 runs a minute in a hot fire)
- 1 [Clay](../resources/clay.md), 1 [Sand](../resources/sand.md) → 2 [Ceramic insulator](../materials/ceramic_insulator.md) (40 kJ of fire, 3.6 runs a minute in a hot fire)
- 2 [Clay](../resources/clay.md), 1 [Sand](../resources/sand.md) → 1 [Crucible](../tools/crucible.md) (60 kJ of fire, 2.4 runs a minute in a hot fire)
- 2 [Fireclay](../resources/fireclay.md), 1 [Silica sand](../resources/silica_sand.md) → 2 [Porcelain insulator](../materials/porcelain.md) (60 kJ of fire, 2.4 runs a minute in a hot fire)
- 2 [Crushed iron ore](../materials/crushed_iron_ore.md), 1 [Clay](../resources/clay.md) → 4 [Ferrite core](../materials/ferrite_core.md) (50 kJ of fire, 2.9 runs a minute in a hot fire)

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

[Stone block](../materials/stone_block.md), [Clay](../resources/clay.md), [Copper plate](../materials/copper_plate.md)

[All thermal](README.md)
