# Precision drill

Measures while it drills: load, speed and what lies in the layers it does not reach. Needs no program.

| | |
|---|---|
| Identifier | `precision_drill` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 35, Control everywhere |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 3 [Drill head](../materials/drill_head.md), 1 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 4 [Precision gear](../materials/precision_gear.md), 4 [Industrial bearing](../materials/industrial_bearing.md), 1 [Sensor controller](../electronics/sensor_controller.md), 1 [Current sensor](../electronics/current_sensor.md), 1 [Speed sensor](../electronics/speed_sensor.md) → 1 [Precision drill](../mining/precision_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.4 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | U, V, W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Rated power | 3000.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 90 % |

### Recipes

- from the patch → 8 [Coal](../resources/coal.md) (95.3333333333333 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 8 [Iron ore](../resources/iron_ore.md) (130.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 8 [Copper ore](../resources/copper_ore.md) (121.333333333333 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 8 [Clay](../resources/clay.md) (60.6666666666667 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 8 [Sand](../resources/sand.md) (52.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 8 [Limestone](../resources/limestone.md) (112.666666666667 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 8 [Gravel](../materials/gravel.md) (60.6666666666667 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 8 [Tin ore](../resources/tin_ore.md) (121.333333333333 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 8 [Silica sand](../resources/silica_sand.md) (52.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 8 [Fireclay](../resources/fireclay.md) (69.3333333333333 N·m, 7.5 runs a minute at 60 rpm)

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

[Steel machine frame](../materials/steel_frame.md), [Drill head](../materials/drill_head.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Precision gear](../materials/precision_gear.md), [Industrial bearing](../materials/industrial_bearing.md), [Sensor controller](../electronics/sensor_controller.md), [Current sensor](../electronics/current_sensor.md), [Speed sensor](../electronics/speed_sensor.md)

[All mining](README.md)
