# Lathe

Turns rods, gear blanks and pegs. Makes twice as much of a timber as a workbench.

| | |
|---|---|
| Identifier | `lathe` |
| Era | Era I, Mechanical Age |
| Category | Processing |
| Required research | Stage 4, Mechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Machine frame](../materials/frame.md), 1 [Wooden gear](../materials/gear_wood.md), 1 [Blade](../materials/blade.md), 2 [Copper plate](../materials/copper_plate.md) → 1 [Lathe](../manufacturing/lathe.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.6 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Copper plate](../materials/copper_plate.md) → 2 [Copper rod](../materials/copper_rod.md) (9.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Timber](../materials/timber.md) → 4 [Wooden rod](../materials/rod.md) (6.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Planks](../materials/planks.md) → 1 [Gear blank](../materials/gear_blank.md) (6.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Wooden rod](../materials/rod.md) → 6 [Pegs](../materials/peg.md) (4.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Refined iron](../materials/refined_iron.md) → 2 [Iron rod](../materials/iron_rod.md) (10.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Iron rod](../materials/iron_rod.md) → 2 [Anchor bolt](../materials/anchor_bolt.md) (9.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel rod](../materials/steel_rod.md) → 2 [Steel bolts](../materials/steel_bolt.md), 1 [Steel scrap](../materials/steel_scrap.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md) → 1 [Pipe flange](../materials/pipe_flange.md), 1 [Steel scrap](../materials/steel_scrap.md) (14.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Gear casting](../materials/gear_casting.md) → 1 [Machined gear](../materials/steel_gear.md), 1 [Steel scrap](../materials/steel_scrap.md) (14.0 N·m, 3.0 runs a minute at 60 rpm)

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

[Machine frame](../materials/frame.md), [Wooden gear](../materials/gear_wood.md), [Blade](../materials/blade.md), [Copper plate](../materials/copper_plate.md)

[All manufacturing](README.md)
