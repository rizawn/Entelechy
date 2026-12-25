# Extraction station

A works for itself, with four heads. Ask it for a number of pieces, by hand or over the data cable, and it brings up just that, as far as ground, current and room allow.

| | |
|---|---|
| Identifier | `extraction_station` |
| Era | Era VII, Precision Engineering |
| Category | Processing |
| Required research | Stage 63, The precision factory |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Multi-head drill](../mining/multi_drill.md), 4 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 12 [Machine plate](../materials/machine_plate.md), 1 [Controller processor](../electronics/plc_cpu.md), 1 [Network board](../materials/network_board.md), 1 [Large display](../materials/large_display.md), 4 [Servo drive](../materials/servo_drive.md), 8 [Steel machine frame](../materials/steel_frame.md) → 1 [Extraction station](../mining/extraction_station.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 3 by 3 cells (one cell is a metre) |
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
| Rated power | 12000.0 W |

### Recipes

- from the patch → 32 [Coal](../resources/coal.md) (440.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 32 [Iron ore](../resources/iron_ore.md) (600.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 32 [Copper ore](../resources/copper_ore.md) (560.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 32 [Clay](../resources/clay.md) (280.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 32 [Sand](../resources/sand.md) (240.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 32 [Limestone](../resources/limestone.md) (520.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 32 [Gravel](../materials/gravel.md) (280.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 32 [Tin ore](../resources/tin_ore.md) (560.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 32 [Silica sand](../resources/silica_sand.md) (240.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 32 [Fireclay](../resources/fireclay.md) (320.0 N·m, 7.5 runs a minute at 60 rpm)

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

[Multi-head drill](../mining/multi_drill.md), [Hydraulic cylinder](../materials/hydraulic_cylinder.md), [Machine plate](../materials/machine_plate.md), [Controller processor](../electronics/plc_cpu.md), [Network board](../materials/network_board.md), [Large display](../materials/large_display.md), [Servo drive](../materials/servo_drive.md), [Steel machine frame](../materials/steel_frame.md)

[All mining](README.md)
