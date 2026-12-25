# Steam assembler

Puts two materials together with steam: cable, coils, fasteners and more. Slow but steady.

| | |
|---|---|
| Identifier | `steam_assembler` |
| Era | Era 1.5, Steambridge |
| Category | Processing |
| Required research | Stage 13, Phase F: Sustained automation |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Machine frame](../materials/frame.md), 1 [Steam crank](../power/steam_crank.md), 1 [Iron gear](../materials/iron_gear.md), 2 [Iron plate](../materials/iron_plate.md), 1 [Bracket](../materials/bracket.md) → 1 [Steam assembler](../manufacturing/steam_assembler.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | steam at the front, left, back, right; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | steam, 400 W while it works |
| Buffer | 20 pieces of each material from belts and arms; 6 kJ of steam |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 2 [Copper wire](../materials/copper_wire.md), 1 [Rubber sheet](../materials/rubber_sheet.md) → 2 [Insulated cable](../materials/insulated_cable.md) (12 turns a run, steam 400 W)
- 4 [Copper wire](../materials/copper_wire.md), 1 [Rubber sheet](../materials/rubber_sheet.md) → 1 [Copper coil](../materials/coil.md) (12 turns a run, steam 400 W)
- 1 [Iron rod](../materials/iron_rod.md) → 1 [Fastener pack](../materials/iron_fastener_pack.md) (8 turns a run, steam 400 W)
- 2 [Timber](../materials/timber.md), 2 [Copper nails](../materials/nails.md) → 1 [Machine frame](../materials/frame.md) (12 turns a run, steam 400 W)
- 1 [Gear blank](../materials/gear_blank.md), 3 [Pegs](../materials/peg.md) → 1 [Wooden gear](../materials/gear_wood.md) (12 turns a run, steam 400 W)
- 4 [Planks](../materials/planks.md), 4 [Copper nails](../materials/nails.md) → 1 [Storage crate](../logistics/crate.md) (12 turns a run, steam 400 W)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR FLUID: no steam. Connect it to a steam line

## Main uses

- Placed in the world.

## Related

[Machine frame](../materials/frame.md), [Steam crank](../power/steam_crank.md), [Iron gear](../materials/iron_gear.md), [Iron plate](../materials/iron_plate.md), [Bracket](../materials/bracket.md)

[All manufacturing](README.md)
