# Pallet

160 pieces, stacked. Belts, arms and robots put things on it and take them off.

| | |
|---|---|
| Identifier | `pallet` |
| Era | Era VI, Automation |
| Category | Logistics |
| Required research | Stage 49, The first arm |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Planks](../materials/planks.md), 12 [Iron nails](../materials/iron_nails.md) → 1 [Pallet](../logistics/pallet.md) (needs a [Carpenter's hammer](../tools/carpenter_hammer.md) in the bag)
- Industrial assembler: 6 [Planks](../materials/planks.md), 12 [Iron nails](../materials/iron_nails.md) → 1 [Pallet](../logistics/pallet.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 6 [Planks](../materials/planks.md), 12 [Iron nails](../materials/iron_nails.md) → 1 [Pallet](../logistics/pallet.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | goods from belts and arms at every side |
| Output ports | goods, taken by hoppers and arms |
| Energy | none |
| Buffer | 160 items |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### What its panel says, and what to do

- It has no states of its own. The panel shows what is in it and what it is connected to.

## Main uses

- Placed in the world.

## Related

[Planks](../materials/planks.md), [Iron nails](../materials/iron_nails.md)

[All logistics](README.md)
