# Grading rig

Cuts and fills: earth from the high places of 21 by 21 cells goes into the low ones. A controller sets level and speed over the data cable.

| | |
|---|---|
| Identifier | `grading_rig` |
| Era | Era VI, Automation |
| Category | Processing |
| Required research | Stage 47, The operator |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Steel machine frame](../materials/steel_frame.md), 2 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 1 [Motor drive](../electronics/motor_drive.md), 1 [Input board](../materials/input_board.md), 1 [Output board](../materials/output_board.md), 1 [Laser level](../tools/laser_level.md), 12 [Steel plate](../materials/steel_plate.md), 6 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Grading rig](../manufacturing/grading_rig.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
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
| Rated power | 6000.0 W |

### Recipes

- from the patch → 20 [Soil](../resources/soil.md) (200.0 N·m, 5.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Earthmover](../manufacturing/earthmover.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Motor drive](../electronics/motor_drive.md), [Input board](../materials/input_board.md), [Output board](../materials/output_board.md), [Laser level](../tools/laser_level.md), [Steel plate](../materials/steel_plate.md), [Industrial bearing](../materials/industrial_bearing.md), [Earthmover](../manufacturing/earthmover.md)

[All manufacturing](README.md)
