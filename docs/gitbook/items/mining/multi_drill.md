# Multi-head drill

Three heads side by side. A head that stands beside the ore, or for which there is no current, brings up nothing.

| | |
|---|---|
| Identifier | `multi_drill` |
| Era | Era VI, Automation |
| Category | Processing |
| Required research | Stage 50, Arms for every task |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Steel machine frame](../materials/steel_frame.md), 9 [Drill head](../materials/drill_head.md), 1 [Great three-phase motor](../electrical/great_motor.md), 3 [Reduction gear](../materials/reduction_gear.md), 3 [Steel shaft](../power/steel_shaft.md), 1 [Input board](../materials/input_board.md), 1 [Output board](../materials/output_board.md), 8 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Multi-head drill](../mining/multi_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 3 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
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
| Rated power | 6000.0 W |

### Recipes

- from the patch → 16 [Coal](../resources/coal.md) (220.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 16 [Iron ore](../resources/iron_ore.md) (300.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 16 [Copper ore](../resources/copper_ore.md) (280.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 16 [Clay](../resources/clay.md) (140.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 16 [Sand](../resources/sand.md) (120.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 16 [Limestone](../resources/limestone.md) (260.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 16 [Gravel](../materials/gravel.md) (140.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 16 [Tin ore](../resources/tin_ore.md) (280.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 16 [Silica sand](../resources/silica_sand.md) (120.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 16 [Fireclay](../resources/fireclay.md) (160.0 N·m, 7.5 runs a minute at 60 rpm)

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

- Goes into: [Extraction station](../mining/extraction_station.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Drill head](../materials/drill_head.md), [Great three-phase motor](../electrical/great_motor.md), [Reduction gear](../materials/reduction_gear.md), [Steel shaft](../power/steel_shaft.md), [Input board](../materials/input_board.md), [Output board](../materials/output_board.md), [Industrial bearing](../materials/industrial_bearing.md), [Extraction station](../mining/extraction_station.md)

[All mining](README.md)
