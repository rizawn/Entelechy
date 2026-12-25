# Steam piston drill

A piston on a tripod hammers its bit into soft ore. Needs only a steam pipe, no shaft.

| | |
|---|---|
| Identifier | `steam_piston_drill` |
| Era | Era 1.5, Steambridge |
| Category | Processing |
| Required research | Stage 11, Phase D: Steam conversion |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Machine frame](../materials/frame.md), 2 [Blade](../materials/blade.md), 2 [Iron rod](../materials/iron_rod.md), 1 [Piston](../materials/piston_assembly.md), 1 [Cylinder](../materials/metal_cylinder.md), 1 [Heat-proof seal](../materials/metal_seal.md), 1 [Steam pipe](../thermal/steam_pipe.md) → 1 [Steam piston drill](../mining/steam_piston_drill.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | steam at the front, right, back, left |
| Output ports | goods at the front |
| Energy | steam, 400 W while it works |
| Buffer | 20 pieces of each material from belts and arms; 6 kJ of steam |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- from the patch → 4 [Coal](../resources/coal.md) (20 turns a run, steam 400 W)
- from the patch → 4 [Iron ore](../resources/iron_ore.md) (20 turns a run, steam 400 W)
- from the patch → 4 [Copper ore](../resources/copper_ore.md) (20 turns a run, steam 400 W)
- from the patch → 4 [Clay](../resources/clay.md) (20 turns a run, steam 400 W)
- from the patch → 4 [Sand](../resources/sand.md) (20 turns a run, steam 400 W)
- from the patch → 4 [Limestone](../resources/limestone.md) (20 turns a run, steam 400 W)
- from the patch → 4 [Gravel](../materials/gravel.md) (20 turns a run, steam 400 W)
- from the patch → 4 [Tin ore](../resources/tin_ore.md) (20 turns a run, steam 400 W)
- from the patch → 4 [Silica sand](../resources/silica_sand.md) (20 turns a run, steam 400 W)
- from the patch → 4 [Fireclay](../resources/fireclay.md) (20 turns a run, steam 400 W)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR FLUID: no steam. Connect it to a steam line
- USED UP: this patch has nothing left. Move the drill

## Main uses

- Placed in the world.

## Related

[Machine frame](../materials/frame.md), [Blade](../materials/blade.md), [Iron rod](../materials/iron_rod.md), [Piston](../materials/piston_assembly.md), [Cylinder](../materials/metal_cylinder.md), [Heat-proof seal](../materials/metal_seal.md), [Steam pipe](../thermal/steam_pipe.md)

[All mining](README.md)
