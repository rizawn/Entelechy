# Earthmover

Moves a hill: 600 cubic metres a minute, 31 by 31 cells, up to 60 m deep. Cuts, fills, and stops when all is level.

| | |
|---|---|
| Identifier | `earthmover` |
| Era | Era VII, Precision Engineering |
| Category | Processing |
| Required research | Stage 63, The precision factory |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Grading rig](../manufacturing/grading_rig.md), 4 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 1 [Great three-phase motor](../electrical/great_motor.md), 12 [Machine plate](../materials/machine_plate.md), 2 [Servo drive](../materials/servo_drive.md), 8 [Steel machine frame](../materials/steel_frame.md) → 1 [Earthmover](../manufacturing/earthmover.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 3 by 3 cells (one cell is a metre) |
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
| Rated power | 12000.0 W |

### Recipes

- from the patch → 32 [Soil](../resources/soil.md) (400.0 N·m, 7.5 runs a minute at 60 rpm)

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

- Placed in the world.

## Related

[Grading rig](../manufacturing/grading_rig.md), [Hydraulic cylinder](../materials/hydraulic_cylinder.md), [Great three-phase motor](../electrical/great_motor.md), [Machine plate](../materials/machine_plate.md), [Servo drive](../materials/servo_drive.md), [Steel machine frame](../materials/steel_frame.md)

[All manufacturing](README.md)
