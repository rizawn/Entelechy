# Rock drill

Drills deep under a cleared rock or ore deposit. Slow, but it never tires.

| | |
|---|---|
| Identifier | `drill` |
| Era | Era I, Mechanical Age |
| Category | Processing |
| Required research | Stage 7, Mechanical factory |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Machine frame](../materials/frame.md), 2 [Wooden gear](../materials/gear_wood.md), 2 [Blade](../materials/blade.md), 1 [Shaft](../power/shaft.md) → 1 [Rock drill](../mining/drill.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- from the patch → 1 [Ore](../resources/ore.md) (15.0 N·m, 2.1 runs a minute at 60 rpm)
- from the patch → 1 [Stone](../resources/stone.md) (13.0 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 2 [Coal](../resources/coal.md) (11.0 N·m, 1.5 runs a minute at 60 rpm)
- from the patch → 2 [Iron ore](../resources/iron_ore.md) (15.0 N·m, 1.1 runs a minute at 60 rpm)
- from the patch → 2 [Copper ore](../resources/copper_ore.md) (14.0 N·m, 1.1 runs a minute at 60 rpm)
- from the patch → 2 [Clay](../resources/clay.md) (7.0 N·m, 1.9 runs a minute at 60 rpm)
- from the patch → 2 [Sand](../resources/sand.md) (6.0 N·m, 1.9 runs a minute at 60 rpm)
- from the patch → 2 [Limestone](../resources/limestone.md) (13.0 N·m, 1.3 runs a minute at 60 rpm)
- from the patch → 2 [Gravel](../materials/gravel.md) (7.0 N·m, 1.9 runs a minute at 60 rpm)
- from the patch → 2 [Tin ore](../resources/tin_ore.md) (14.0 N·m, 1.1 runs a minute at 60 rpm)
- from the patch → 2 [Silica sand](../resources/silica_sand.md) (6.0 N·m, 1.9 runs a minute at 60 rpm)
- from the patch → 2 [Fireclay](../resources/fireclay.md) (8.0 N·m, 1.9 runs a minute at 60 rpm)

### What its panel says, and what to do

- RUNNING
- WAITING: a material is missing, it says which
- STOPPED: output full. Collect it or lead it away
- BLOCKED: what stands ahead cannot take more
- NO POWER: no source reaches it
- TOO SLOW: under 5 rpm
- STALLED: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Placed in the world.

## Related

[Machine frame](../materials/frame.md), [Wooden gear](../materials/gear_wood.md), [Blade](../materials/blade.md), [Shaft](../power/shaft.md)

[All mining](README.md)
