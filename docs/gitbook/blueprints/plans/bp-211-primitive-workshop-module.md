# BP-211 Primitive workshop module

The first roof of a new world: a bench, a kiln, a furnace and a stone to grind on.

| | |
|---|---|
| Identifier | `BP-211` |
| Kind | Whole works: Whole works |
| Required research | Stage 9, Phase B: Controlled heat |
| Works with | [Workbench](../../items/manufacturing/workbench.md), [Charcoal kiln](../../items/thermal/charcoal_kiln.md), [Stone furnace](../../items/thermal/stone_furnace.md), [Grindstone](../../items/manufacturing/grinder.md), [Hand crank](../../items/power/crank.md) |

## What it is good for

- Where everything begins
- The first copper of a new place

## Limits

It wants your hands: wood, ore and stone into the crates, and somebody at the crank.

## Building it

8 by 3 cells, 13 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Workbench](../../items/manufacturing/workbench.md) | 1 |
| [Storage crate](../../items/logistics/crate.md) | 4 |
| [Feeder hopper](../../items/logistics/hopper.md) | 3 |
| [Charcoal kiln](../../items/thermal/charcoal_kiln.md) | 1 |
| [Stone furnace](../../items/thermal/stone_furnace.md) | 1 |
| [Crucible](../../items/tools/crucible.md) | 1 |
| [Hand crank](../../items/power/crank.md) | 1 |
| [Shaft](../../items/power/shaft.md) | 1 |
| [Grindstone](../../items/manufacturing/grinder.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put workbench BENCH 0 0 east
put crate WOOD 0 2
put hopper - 1 2 east
put charcoal_kiln KILN 2 2 east recipe=charcoal
put hopper - 3 2 east
put crate ORE 4 2
put hopper - 5 2 east
put stone_furnace FURNACE 6 2 east recipe=refined_copper
fit FURNACE crucible
put crate METAL 7 2
put crank C 2 0 east
put shaft - 3 0 east
put grinder STONE 4 0 east recipe=stone_block
put crate BLOCKS 5 0

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Wood, ore and stone become parts**
  `WOOD=wood*14 ORE=copper_ore*4 STONE=stone*6 C.turn=1 wait=240 METAL?>refined_copper*1 BLOCKS?>stone_block*1`
- **Without ore, and then with it**
  `WOOD=wood*14 wait=150 METAL?0 FURNACE?>charcoal*0 ORE=copper_ore*4 wait=150 METAL?>refined_copper*0`
- **Nobody turns**
  `STONE=stone*6 wait=30 BLOCKS?0 STONE.rpm?0`
- **Saved**
  `WOOD=wood*14 ORE=copper_ore*4 wait=60 save wait=150 METAL?>refined_copper*0`

[All plans](README.md)
