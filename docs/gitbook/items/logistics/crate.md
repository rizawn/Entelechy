# Storage crate

Holds 200 items. Hoppers empty it, conveyors and chutes fill it.

| | |
|---|---|
| Identifier | `crate` |
| Era | Era I, Mechanical Age |
| Category | Logistics |
| Required research | Stage 3, Mechanical transmission |
| Workstation | Workbench, Mechanical assembler, Steam assembler |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 5 [Planks](../materials/planks.md), 4 [Pegs](../materials/peg.md) → 1 [Storage crate](../logistics/crate.md)
- Mechanical assembler: 4 [Planks](../materials/planks.md), 4 [Copper nails](../materials/nails.md) → 1 [Storage crate](../logistics/crate.md) (9.0 N·m, 5.0 runs a minute at 60 rpm)
- Steam assembler: 4 [Planks](../materials/planks.md), 4 [Copper nails](../materials/nails.md) → 1 [Storage crate](../logistics/crate.md) (12 turns a run, steam 400 W)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | goods from belts and arms at every side |
| Output ports | goods, taken by hoppers and arms |
| Energy | none |
| Buffer | 200 items |
| Replaced in place by | [Steel crate](../logistics/steel_crate.md) |
| Automation | belts dock to it by themselves, arms reach it |

### What its panel says, and what to do

- It has no states of its own. The panel shows what is in it and what it is connected to.

## Main uses

- Placed in the world.

## Related

[Planks](../materials/planks.md), [Pegs](../materials/peg.md), [Copper nails](../materials/nails.md)

[All logistics](README.md)
