# Stone furnace

Refines copper and iron ore. Needs fuel and one crucible built in. Slag is left over.

| | |
|---|---|
| Identifier | `stone_furnace` |
| Era | Era 1.5, Steambridge |
| Category | Processing |
| Required research | Stage 9, Phase B: Controlled heat |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Stone block](../materials/stone_block.md), 4 [Fired brick](../materials/fired_brick.md), 2 [Refractory brick](../materials/refractory_brick.md) → 1 [Stone furnace](../thermal/stone_furnace.md)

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

- 2 [Copper ore](../resources/copper_ore.md) → 1 [Refined copper](../materials/refined_copper.md), 1 [Slag](../materials/slag.md) (50 kJ of fire, 2.9 runs a minute in a hot fire)
- 2 [Iron ore](../resources/iron_ore.md) → 1 [Refined iron](../materials/refined_iron.md), 1 [Slag](../materials/slag.md) (60 kJ of fire, 2.4 runs a minute in a hot fire)
- 10 [Copper offcut](../materials/wire_offcut.md) → 1 [Refined copper](../materials/refined_copper.md) (30 kJ of fire, 4.8 runs a minute in a hot fire)
- 2 [Tin ore](../resources/tin_ore.md) → 1 [Tin ingot](../materials/tin_ingot.md), 1 [Slag](../materials/slag.md) (40 kJ of fire, 3.6 runs a minute in a hot fire)
- 3 [Refined copper](../materials/refined_copper.md), 1 [Tin ingot](../materials/tin_ingot.md) → 4 [Bronze ingot](../materials/bronze_ingot.md) (60 kJ of fire, 2.4 runs a minute in a hot fire)
- 3 [Silica sand](../resources/silica_sand.md), 1 [Ash](../materials/ash.md), 1 [Crushed limestone](../materials/crushed_limestone.md) → 3 [Glass pane](../materials/glass_pane.md) (70 kJ of fire, 2.1 runs a minute in a hot fire)
- 2 [Quartz powder](../materials/quartz_powder.md), 1 [Ash](../materials/ash.md) → 2 [Clear glass](../materials/electronic_glass.md) (60 kJ of fire, 2.4 runs a minute in a hot fire)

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

[Stone block](../materials/stone_block.md), [Fired brick](../materials/fired_brick.md), [Refractory brick](../materials/refractory_brick.md)

[All thermal](README.md)
