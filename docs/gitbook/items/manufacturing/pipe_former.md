# Pipe former

Rolls plate into tube and closes the seam.

| | |
|---|---|
| Identifier | `pipe_former` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 17, Heat under control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 2 [Machined gear](../materials/steel_gear.md), 2 [Industrial bearing](../materials/industrial_bearing.md), 3 [Cast iron](../materials/cast_iron.md) → 1 [Pipe former](../manufacturing/pipe_former.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.4 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric pipe former](../manufacturing/electric_pipe_former.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Steel plate](../materials/steel_plate.md) → 1 [Steel tube](../materials/steel_tube.md) (32.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Copper plate](../materials/copper_plate.md) → 1 [Copper tube](../materials/copper_tube.md) (18.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Iron plate](../materials/iron_plate.md) → 1 [Metal tube](../materials/metal_tube.md) (24.0 N·m, 15.0 runs a minute at 60 rpm)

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

- Goes into: [Electric pipe former](../manufacturing/electric_pipe_former.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Machined gear](../materials/steel_gear.md), [Industrial bearing](../materials/industrial_bearing.md), [Cast iron](../materials/cast_iron.md), [Electric pipe former](../manufacturing/electric_pipe_former.md)

[All manufacturing](README.md)
