# Reinforced steam drill

The first that goes below the surface: it reaches the intermediate layer. Steam alone, but much of it.

| | |
|---|---|
| Identifier | `reinforced_drill` |
| Era | Era 1.5, Steambridge |
| Category | Processing |
| Required research | Stage 20, Mining and transport |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 2 [Drill head](../materials/drill_head.md), 1 [Cylinder casting](../materials/cylinder_casting.md), 1 [Industrial piston](../materials/industrial_piston.md), 2 [Industrial bearing](../materials/industrial_bearing.md), 1 [Steel shaft](../power/steel_shaft.md), 1 [Valve body](../materials/valve_body.md) → 1 [Reinforced steam drill](../mining/reinforced_drill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | steam at the front, right, back, left |
| Output ports | goods at the front |
| Energy | steam, 900 W while it works |
| Buffer | 20 pieces of each material from belts and arms; 12 kJ of steam |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- from the patch → 4 [Coal](../resources/coal.md) (8 turns a run, steam 900 W)
- from the patch → 4 [Iron ore](../resources/iron_ore.md) (8 turns a run, steam 900 W)
- from the patch → 4 [Copper ore](../resources/copper_ore.md) (8 turns a run, steam 900 W)
- from the patch → 4 [Clay](../resources/clay.md) (8 turns a run, steam 900 W)
- from the patch → 4 [Sand](../resources/sand.md) (8 turns a run, steam 900 W)
- from the patch → 4 [Limestone](../resources/limestone.md) (8 turns a run, steam 900 W)
- from the patch → 4 [Gravel](../materials/gravel.md) (8 turns a run, steam 900 W)
- from the patch → 4 [Tin ore](../resources/tin_ore.md) (8 turns a run, steam 900 W)
- from the patch → 4 [Silica sand](../resources/silica_sand.md) (8 turns a run, steam 900 W)
- from the patch → 4 [Fireclay](../resources/fireclay.md) (8 turns a run, steam 900 W)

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

[Steel machine frame](../materials/steel_frame.md), [Drill head](../materials/drill_head.md), [Cylinder casting](../materials/cylinder_casting.md), [Industrial piston](../materials/industrial_piston.md), [Industrial bearing](../materials/industrial_bearing.md), [Steel shaft](../power/steel_shaft.md), [Valve body](../materials/valve_body.md)

[All mining](README.md)
