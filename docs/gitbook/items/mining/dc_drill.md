# Direct current drill

Two wires instead of a boiler. With less than 120 V it turns slower and brings up less.

| | |
|---|---|
| Identifier | `dc_drill` |
| Era | Era 1.5, Steambridge |
| Category | Processing |
| Required research | Stage 22, Direct current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 2 [Drill head](../materials/drill_head.md), 2 [Direct current motor](../electrical/dc_motor.md), 3 [Machined gear](../materials/steel_gear.md), 2 [Industrial bearing](../materials/industrial_bearing.md), 1 [Terminal strip](../electrical/terminal_strip.md) → 1 [Direct current drill](../mining/dc_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | +, - |
| Current | direct |
| Rated voltage | 120.0 V |
| Rated power | 1200.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 86 % |

### Recipes

- from the patch → 8 [Coal](../resources/coal.md) (40.3333333333333 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 8 [Iron ore](../resources/iron_ore.md) (55.0 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 8 [Copper ore](../resources/copper_ore.md) (51.3333333333333 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 8 [Clay](../resources/clay.md) (25.6666666666667 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 8 [Sand](../resources/sand.md) (22.0 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 8 [Limestone](../resources/limestone.md) (47.6666666666667 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 8 [Gravel](../materials/gravel.md) (25.6666666666667 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 8 [Tin ore](../resources/tin_ore.md) (51.3333333333333 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 8 [Silica sand](../resources/silica_sand.md) (22.0 N·m, 3.0 runs a minute at 60 rpm)
- from the patch → 8 [Fireclay](../resources/fireclay.md) (29.3333333333333 N·m, 3.0 runs a minute at 60 rpm)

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

[Steel machine frame](../materials/steel_frame.md), [Drill head](../materials/drill_head.md), [Direct current motor](../electrical/dc_motor.md), [Machined gear](../materials/steel_gear.md), [Industrial bearing](../materials/industrial_bearing.md), [Terminal strip](../electrical/terminal_strip.md)

[All mining](README.md)
