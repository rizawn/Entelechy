# Charcoal kiln

Chars wood without letting it burn. Needs fuel of its own.

| | |
|---|---|
| Identifier | `charcoal_kiln` |
| Era | Era 1.5, Steambridge |
| Category | Processing |
| Required research | Stage 9, Phase B: Controlled heat |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Stone block](../materials/stone_block.md), 2 [Clay](../resources/clay.md), 1 [Timber](../materials/timber.md) → 1 [Charcoal kiln](../thermal/charcoal_kiln.md)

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

- 2 [Wood](../resources/wood.md) → 1 [Charcoal](../materials/charcoal.md) (40 kJ of fire, 3.6 runs a minute in a hot fire)
- 4 [Coal](../resources/coal.md) → 3 [Coke](../materials/coke.md), 1 [Coal tar](../materials/coal_tar.md) (60 kJ of fire, 2.4 runs a minute in a hot fire)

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

[Stone block](../materials/stone_block.md), [Clay](../resources/clay.md), [Timber](../materials/timber.md)

[All thermal](README.md)
