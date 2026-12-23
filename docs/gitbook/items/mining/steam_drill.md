# Steam drill

Drills an open patch with steam alone, no shaft needed. Shows what the patch still holds.

| | |
|---|---|
| Identifier | `steam_drill` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 20, Mining and transport |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine frame](../materials/frame.md), 1 [Drill head](../materials/drill_head.md), 1 [Cylinder casting](../materials/cylinder_casting.md), 1 [Industrial piston](../materials/industrial_piston.md), 1 [Valve body](../materials/valve_body.md) → 1 [Steam drill](../mining/steam_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | steam at the front, right, back, left |
| Output ports | goods at the front |
| Energy | steam, 600 W while it works |
| Buffer | 20 pieces of each material from belts and arms; 8 kJ of steam |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- from the patch → 1 [Ore](../resources/ore.md) (12 turns a run, steam 600 W)
- from the patch → 1 [Stone](../resources/stone.md) (8 turns a run, steam 600 W)
- from the patch → 2 [Coal](../resources/coal.md) (20 turns a run, steam 600 W)
- from the patch → 2 [Iron ore](../resources/iron_ore.md) (28 turns a run, steam 600 W)
- from the patch → 2 [Copper ore](../resources/copper_ore.md) (28 turns a run, steam 600 W)
- from the patch → 2 [Clay](../resources/clay.md) (16 turns a run, steam 600 W)
- from the patch → 2 [Sand](../resources/sand.md) (16 turns a run, steam 600 W)
- from the patch → 2 [Limestone](../resources/limestone.md) (24 turns a run, steam 600 W)
- from the patch → 2 [Gravel](../materials/gravel.md) (16 turns a run, steam 600 W)
- from the patch → 2 [Tin ore](../resources/tin_ore.md) (28 turns a run, steam 600 W)
- from the patch → 2 [Silica sand](../resources/silica_sand.md) (16 turns a run, steam 600 W)
- from the patch → 2 [Fireclay](../resources/fireclay.md) (16 turns a run, steam 600 W)

### What its panel says, and what to do

- RUNNING
- WAITING: a material is missing, it says which
- STOPPED: output full. Collect it or lead it away
- BLOCKED: what stands ahead cannot take more
- NO STEAM: connect it to a steam line
- USED UP: this patch has nothing left. Move the drill

## Main uses

- Placed in the world.

## Related

[Machine frame](../materials/frame.md), [Drill head](../materials/drill_head.md), [Cylinder casting](../materials/cylinder_casting.md), [Industrial piston](../materials/industrial_piston.md), [Valve body](../materials/valve_body.md)

[All mining](README.md)
