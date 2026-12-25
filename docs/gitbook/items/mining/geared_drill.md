# Geared electric drill

A gearbox gives its bit the strength for hard ground. Direct current, 120 V.

| | |
|---|---|
| Identifier | `geared_drill` |
| Era | Era 1.5, Steambridge |
| Category | Processing |
| Required research | Stage 25, Electromechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 3 [Drill head](../materials/drill_head.md), 1 [Heavy direct current motor](../electrical/heavy_dc_motor.md), 1 [Industrial gearbox](../power/industrial_gearbox.md), 1 [Steel shaft](../power/steel_shaft.md), 2 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Geared electric drill](../mining/geared_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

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
| Posts | +, - |
| Current | direct |
| Rated voltage | 120.0 V |
| Rated power | 2000.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 88 % |

### Recipes

- from the patch → 12 [Coal](../resources/coal.md) (69.6666666666667 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 12 [Iron ore](../resources/iron_ore.md) (95.0 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 12 [Copper ore](../resources/copper_ore.md) (88.6666666666667 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 12 [Clay](../resources/clay.md) (44.3333333333333 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 12 [Sand](../resources/sand.md) (38.0 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 12 [Limestone](../resources/limestone.md) (82.3333333333333 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 12 [Gravel](../materials/gravel.md) (44.3333333333333 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 12 [Tin ore](../resources/tin_ore.md) (88.6666666666667 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 12 [Silica sand](../resources/silica_sand.md) (38.0 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 12 [Fireclay](../resources/fireclay.md) (50.6666666666667 N·m, 3.0 runs a minute at 60 rpm)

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

[Steel machine frame](../materials/steel_frame.md), [Drill head](../materials/drill_head.md), [Heavy direct current motor](../electrical/heavy_dc_motor.md), [Industrial gearbox](../power/industrial_gearbox.md), [Steel shaft](../power/steel_shaft.md), [Industrial bearing](../materials/industrial_bearing.md)

[All mining](README.md)
