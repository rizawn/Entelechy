# CNC mill

Cuts plates, pockets, holes and gears out of a block. What it cuts comes out as steel scrap. It starts by itself, or on a signal at START when that is wired.

| | |
|---|---|
| Identifier | `cnc_mill` |
| Era | Era VII, Precision Engineering |
| Category | Processing |
| Required research | Stage 60, Tools that follow a drawing |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine bed](../materials/machine_bed.md), 1 [Main spindle](../materials/main_spindle.md), 3 [Feed axis](../materials/feed_axis.md), 2 [Clamp arm](../materials/clamp_arm.md), 1 [Tool magazine](../materials/tool_magazine.md), 4 [Servo drive](../materials/servo_drive.md), 1 [Processor board](../materials/core_board.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [CNC mill](../manufacturing/cnc_mill.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 1 [Machine bed](../materials/machine_bed.md), 1 [Main spindle](../materials/main_spindle.md), 3 [Feed axis](../materials/feed_axis.md), 2 [Clamp arm](../materials/clamp_arm.md), 1 [Tool magazine](../materials/tool_magazine.md), 4 [Servo drive](../materials/servo_drive.md), 1 [Processor board](../materials/core_board.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [CNC mill](../manufacturing/cnc_mill.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Machine bed](../materials/machine_bed.md), 1 [Main spindle](../materials/main_spindle.md), 3 [Feed axis](../materials/feed_axis.md), 2 [Clamp arm](../materials/clamp_arm.md), 1 [Tool magazine](../materials/tool_magazine.md), 4 [Servo drive](../materials/servo_drive.md), 1 [Processor board](../materials/core_board.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [CNC mill](../manufacturing/cnc_mill.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 2 cells (one cell is a metre) |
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
| Posts | L, N, +, -, START, STOP, CLAMPED, RESET, READY, RUN, DONE, ALARM |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 7500.0 W |

### Recipes

- 2 [Steel stock](../materials/steel_stock.md) → 1 [Pipe flange](../materials/pipe_flange.md)
- 1 [Steel stock](../materials/steel_stock.md) → 1 [Precision gear](../materials/precision_gear.md)
- 4 [Steel stock](../materials/steel_stock.md) → 1 [Machine plate](../materials/machine_plate.md)
- 5 [Steel stock](../materials/steel_stock.md) → 1 [Press die](../materials/press_die.md)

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

[Machine bed](../materials/machine_bed.md), [Main spindle](../materials/main_spindle.md), [Feed axis](../materials/feed_axis.md), [Clamp arm](../materials/clamp_arm.md), [Tool magazine](../materials/tool_magazine.md), [Servo drive](../materials/servo_drive.md), [Processor board](../materials/core_board.md), [Switch box](../materials/electrical_enclosure.md)

[All manufacturing](README.md)
