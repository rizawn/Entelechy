# Electric mining drill

Two heads on a line shaft, down to the intermediate layer. Its front cell has to stand on the ore. Goes where no steam pipe would reach.

| | |
|---|---|
| Identifier | `electric_drill` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Industrial drill](../mining/industrial_drill.md), 1 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric mining drill](../manufacturing/electric_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | goods at the front |
| Energy | current, see below |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | U, V, W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Rated power | 2400.0 W |
| Rated speed | 240.0 rpm |
| Efficiency | 87 % |

### Recipes

- from the patch → 2 [Ore](../resources/ore.md) (60.0 N·m, 5.0 runs a minute at 60 rpm)
- from the patch → 2 [Stone](../resources/stone.md) (52.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Coal](../resources/coal.md) (44.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Iron ore](../resources/iron_ore.md) (60.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Copper ore](../resources/copper_ore.md) (56.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Clay](../resources/clay.md) (28.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Sand](../resources/sand.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Limestone](../resources/limestone.md) (52.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Gravel](../materials/gravel.md) (28.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Tin ore](../resources/tin_ore.md) (56.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Silica sand](../resources/silica_sand.md) (24.0 N·m, 7.5 runs a minute at 60 rpm)
- from the patch → 4 [Fireclay](../resources/fireclay.md) (32.0 N·m, 7.5 runs a minute at 60 rpm)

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

[Industrial drill](../mining/industrial_drill.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
