# Drill press

Drills flanges and mounting plates.

| | |
|---|---|
| Identifier | `drill_press` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 19, Precision manufacturing |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Machine spindle](../materials/spindle.md), 1 [Machined gear](../materials/steel_gear.md), 1 [Cutting tool](../materials/cutting_tool.md) → 1 [Drill press](../manufacturing/drill_press.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.8 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric drill press](../manufacturing/electric_drill_press.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Steel plate](../materials/steel_plate.md) → 2 [Pipe flange](../materials/pipe_flange.md), 1 [Steel scrap](../materials/steel_scrap.md) (26.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md) → 3 [Mounting plate](../materials/mounting_plate.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md) → 1 [Machine plate](../materials/machine_plate.md) (45.0 N·m, 15.0 runs a minute at 60 rpm)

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

- Goes into: [Electric drill press](../manufacturing/electric_drill_press.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Machine spindle](../materials/spindle.md), [Machined gear](../materials/steel_gear.md), [Cutting tool](../materials/cutting_tool.md), [Electric drill press](../manufacturing/electric_drill_press.md)

[All manufacturing](README.md)
