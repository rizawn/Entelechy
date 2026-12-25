# Trip hammer

A cam lifts a heavy hammer and lets it fall: plates, nails and brackets from cold copper.

| | |
|---|---|
| Identifier | `trip_hammer` |
| Era | Era I, Mechanical Age |
| Category | Processing |
| Required research | Stage 4, Mechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Machine frame](../materials/frame.md), 1 [Wooden gear](../materials/gear_wood.md), 6 [Stone](../resources/stone.md) → 1 [Trip hammer](../manufacturing/trip_hammer.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.2 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 2 [Copper grit](../materials/copper_grit.md) → 1 [Copper plate](../materials/copper_plate.md) (18.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Copper rod](../materials/copper_rod.md) → 6 [Copper nails](../materials/nails.md) (9.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Copper plate](../materials/copper_plate.md) → 2 [Bracket](../materials/bracket.md) (12.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Refined copper](../materials/refined_copper.md) → 1 [Copper plate](../materials/copper_plate.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Refined iron](../materials/refined_iron.md) → 1 [Iron plate](../materials/iron_plate.md) (20.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md) → 2 [Mounting plate](../materials/mounting_plate.md) (18.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel rod](../materials/steel_rod.md) → 8 [Rivets](../materials/rivet.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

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

[Machine frame](../materials/frame.md), [Wooden gear](../materials/gear_wood.md), [Stone](../resources/stone.md)

[All manufacturing](README.md)
