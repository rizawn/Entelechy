# Mechanical assembler

Cams and fingers put parts together: walls, frames, gears, crates, shafts, conveyors.

| | |
|---|---|
| Identifier | `assembler` |
| Era | Era I, Mechanical Age |
| Category | Processing |
| Required research | Stage 7, Mechanical factory |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Machine frame](../materials/frame.md), 1 [Large gear](../materials/gear_large.md), 2 [Bearing](../materials/bearing.md), 4 [Bracket](../materials/bracket.md) → 1 [Mechanical assembler](../manufacturing/assembler.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Timber](../materials/timber.md), 2 [Pegs](../materials/peg.md) → 1 [Wall](../construction/wall.md) (8.0 N·m, 5.0 runs a minute at 60 rpm)
- 2 [Timber](../materials/timber.md), 2 [Copper nails](../materials/nails.md) → 1 [Machine frame](../materials/frame.md) (9.0 N·m, 5.0 runs a minute at 60 rpm)
- 1 [Gear blank](../materials/gear_blank.md), 3 [Pegs](../materials/peg.md) → 1 [Wooden gear](../materials/gear_wood.md) (7.0 N·m, 5.0 runs a minute at 60 rpm)
- 4 [Planks](../materials/planks.md), 4 [Copper nails](../materials/nails.md) → 1 [Storage crate](../logistics/crate.md) (9.0 N·m, 5.0 runs a minute at 60 rpm)
- 1 [Wooden rod](../materials/rod.md), 1 [Coupling](../materials/coupling.md) → 2 [Shaft](../power/shaft.md) (7.0 N·m, 5.0 runs a minute at 60 rpm)
- 1 [Planks](../materials/planks.md), 1 [Wooden rod](../materials/rod.md), 1 [Belt](../materials/belt.md) → 2 [Conveyor](../logistics/conveyor.md) (10.0 N·m, 5.0 runs a minute at 60 rpm)
- 4 [Cement powder](../materials/cement.md), 1 [Fibre sheet](../materials/prepared_fibre_sheet.md) → 1 [Cement sack](../materials/cement_sack.md) (5.0 N·m, 15.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Placed in the world.

## Related

[Machine frame](../materials/frame.md), [Large gear](../materials/gear_large.md), [Bearing](../materials/bearing.md), [Bracket](../materials/bracket.md)

[All manufacturing](README.md)
