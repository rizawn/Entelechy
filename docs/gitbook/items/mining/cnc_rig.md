# CNC mining rig

Drives a rock crown that you make yourself on a CNC lathe. The crown wears by what it brings up; without one the rig stands still.

| | |
|---|---|
| Identifier | `cnc_rig` |
| Era | Era VII, Precision Engineering |
| Category | Processing |
| Required research | Stage 60, Tools that follow a drawing |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine bed](../materials/machine_bed.md), 2 [Feed axis](../materials/feed_axis.md), 1 [Main spindle](../materials/main_spindle.md), 2 [Servo drive](../materials/servo_drive.md), 6 [Precision gear](../materials/precision_gear.md), 6 [Steel machine frame](../materials/steel_frame.md), 1 [Electronics enclosure](../materials/electronics_enclosure.md) → 1 [CNC mining rig](../mining/cnc_rig.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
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
| Rated power | 9000.0 W |

### Recipes

- from the patch → 32 [Coal](../resources/coal.md) (278.666666666667 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 32 [Iron ore](../resources/iron_ore.md) (380.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 32 [Copper ore](../resources/copper_ore.md) (354.666666666667 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 32 [Clay](../resources/clay.md) (177.333333333333 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 32 [Sand](../resources/sand.md) (152.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 32 [Limestone](../resources/limestone.md) (329.333333333333 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 32 [Gravel](../materials/gravel.md) (177.333333333333 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 32 [Tin ore](../resources/tin_ore.md) (354.666666666667 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 32 [Silica sand](../resources/silica_sand.md) (152.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 32 [Fireclay](../resources/fireclay.md) (202.666666666667 N·m, 5.0 runs a minute at 60 rpm)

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

[Machine bed](../materials/machine_bed.md), [Feed axis](../materials/feed_axis.md), [Main spindle](../materials/main_spindle.md), [Servo drive](../materials/servo_drive.md), [Precision gear](../materials/precision_gear.md), [Steel machine frame](../materials/steel_frame.md), [Electronics enclosure](../materials/electronics_enclosure.md)

[All mining](README.md)
