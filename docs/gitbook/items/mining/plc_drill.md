# Controlled drill

Made for a controller: ENABLE and SLOW tell it what to do, RUN, FAULT, FULL and a pulse for every load tell what it does. Without wires it just works.

| | |
|---|---|
| Identifier | `plc_drill` |
| Era | Era VI, Automation |
| Category | Processing |
| Required research | Stage 47, The operator |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 3 [Steel machine frame](../materials/steel_frame.md), 4 [Drill head](../materials/drill_head.md), 2 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 1 [Motor drive](../electronics/motor_drive.md), 1 [Input board](../materials/input_board.md), 1 [Output board](../materials/output_board.md), 1 [Load sensor](../electronics/load_sensor.md), 4 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Controlled drill](../mining/plc_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N, +, -, ENABLE, SLOW, RESET, READY, RUN, FAULT, FULL, PULSE |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 4500.0 W |

### Recipes

- from the patch → 16 [Coal](../resources/coal.md) (139.333333333333 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 16 [Iron ore](../resources/iron_ore.md) (190.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 16 [Copper ore](../resources/copper_ore.md) (177.333333333333 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 16 [Clay](../resources/clay.md) (88.6666666666667 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 16 [Sand](../resources/sand.md) (76.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 16 [Limestone](../resources/limestone.md) (164.666666666667 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 16 [Gravel](../materials/gravel.md) (88.6666666666667 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 16 [Tin ore](../resources/tin_ore.md) (177.333333333333 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 16 [Silica sand](../resources/silica_sand.md) (76.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 16 [Fireclay](../resources/fireclay.md) (101.333333333333 N·m, 5.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- USED UP: this patch has nothing left. Move the drill
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Steel machine frame](../materials/steel_frame.md), [Drill head](../materials/drill_head.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Motor drive](../electronics/motor_drive.md), [Input board](../materials/input_board.md), [Output board](../materials/output_board.md), [Load sensor](../electronics/load_sensor.md), [Industrial bearing](../materials/industrial_bearing.md)

[All mining](README.md)
