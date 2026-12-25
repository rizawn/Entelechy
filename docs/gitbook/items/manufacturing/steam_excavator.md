# Steam excavator

Takes the ground behind it down to its own level, 9 by 9 cells, and never deeper. Earth goes on in front; what finds no room is tipped away.

| | |
|---|---|
| Identifier | `steam_excavator` |
| Era | Era 1.5, Steambridge |
| Category | Processing |
| Required research | Stage 20, Mining and transport |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 1 [Industrial piston](../materials/industrial_piston.md), 1 [Cylinder casting](../materials/cylinder_casting.md), 6 [Steel plate](../materials/steel_plate.md), 2 [Machined gear](../materials/steel_gear.md), 2 [Steam pipe](../thermal/steam_pipe.md) → 1 [Steam excavator](../manufacturing/steam_excavator.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | steam at the front, right, left, back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | steam, 700 W while it works |
| Buffer | 20 pieces of each material from belts and arms; 9 kJ of steam |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- from the patch → 4 [Soil](../resources/soil.md) (4 turns a run, steam 700 W)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR FLUID: no steam. Connect it to a steam line

## Main uses

- Placed in the world.

## Related

[Steel machine frame](../materials/steel_frame.md), [Industrial piston](../materials/industrial_piston.md), [Cylinder casting](../materials/cylinder_casting.md), [Steel plate](../materials/steel_plate.md), [Machined gear](../materials/steel_gear.md), [Steam pipe](../thermal/steam_pipe.md)

[All manufacturing](README.md)
