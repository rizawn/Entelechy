# Smart drill

Looks along its belt into the crate at the end. Open it to say when it shall rest; it goes on by itself when half of that is gone.

| | |
|---|---|
| Identifier | `smart_drill` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Processing |
| Required research | Stage 41, Industrial control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 3 [Steel machine frame](../materials/steel_frame.md), 3 [Drill head](../materials/drill_head.md), 1 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 1 [Motor drive](../electronics/motor_drive.md), 1 [Electronics enclosure](../materials/electronics_enclosure.md), 1 [Machine interface](../electronics/machine_interface.md), 2 [Heat sink](../materials/heat_sink.md), 4 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Smart drill](../mining/smart_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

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
| Rated power | 3500.0 W |

### Recipes

- from the patch → 12 [Coal](../resources/coal.md) (110.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 12 [Iron ore](../resources/iron_ore.md) (150.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 12 [Copper ore](../resources/copper_ore.md) (140.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 12 [Clay](../resources/clay.md) (70.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 12 [Sand](../resources/sand.md) (60.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 12 [Limestone](../resources/limestone.md) (130.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 12 [Gravel](../materials/gravel.md) (70.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 12 [Tin ore](../resources/tin_ore.md) (140.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 12 [Silica sand](../resources/silica_sand.md) (60.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 12 [Fireclay](../resources/fireclay.md) (80.0 N·m, 5.0 runs a minute at 60 rpm)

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

[Steel machine frame](../materials/steel_frame.md), [Drill head](../materials/drill_head.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Motor drive](../electronics/motor_drive.md), [Electronics enclosure](../materials/electronics_enclosure.md), [Machine interface](../electronics/machine_interface.md), [Heat sink](../materials/heat_sink.md), [Industrial bearing](../materials/industrial_bearing.md)

[All mining](README.md)
