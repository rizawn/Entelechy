# BP-220 Steel production workshop

Ore, limestone and coke in, steel plate out: crushed, smelted, refined and rolled in one row.

| | |
|---|---|
| Identifier | `BP-220` |
| Kind | Whole works: Whole works |
| Required research | Stage 16, Iron and steel |
| Works with | [Crusher](../../items/manufacturing/crusher.md), [Blast furnace](../../items/thermal/blast_furnace.md), [Steel furnace](../../items/thermal/steel_furnace.md), [Rolling mill](../../items/manufacturing/rolling_mill.md) |

## What it is good for

- Plate for tubes, casings and gears
- Set the mill to rods or girders with the same row

## Limits

The right end of its shaft wants a kilowatt. Coke goes into the box BURDEN, coal or coke for the steel into the box IRON. Slag gathers beside the iron, take it out.

## Building it

22 by 8 cells, 173 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 10 heavy machine foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Foundation](../../items/construction/foundation.md) | 116 |
| [Storage crate](../../items/logistics/crate.md) | 6 |
| [Feeder hopper](../../items/logistics/hopper.md) | 7 |
| [Crusher](../../items/manufacturing/crusher.md) | 2 |
| [Blast furnace](../../items/thermal/blast_furnace.md) | 1 |
| [Steel furnace](../../items/thermal/steel_furnace.md) | 1 |
| [Rolling mill](../../items/manufacturing/rolling_mill.md) | 1 |
| [Shaft junction](../../items/power/junction.md) | 3 |
| [Shaft](../../items/power/shaft.md) | 17 |
| [Belt pulley](../../items/power/pulley.md) | 2 |
| [Splitter](../../items/logistics/splitter.md) | 1 |
| [Gravity chute](../../items/logistics/chute.md) | 6 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill heavy_foundation 8 2 9 3
fill heavy_foundation 12 2 13 3
fill heavy_foundation 16 2 16 3
fill foundation 0 0 16 1
fill foundation 0 2 7 7
fill foundation 10 2 11 7
fill foundation 14 2 15 3
fill foundation 17 2 21 3
fill foundation 8 4 9 7
put crate ORE 2 2
put hopper - 3 2 east
put crusher CRUSHER 4 2 south recipe=crushed_iron_ore
put hopper - 5 2 east
put crate BURDEN 6 2
put hopper - 7 2 east
put blast_furnace BLAST 9 2 east recipe=smelt_crushed
put crate IRON 10 2
put hopper - 11 2 east
put steel_furnace STEEL 13 2 east recipe=steel_ingot
put crate INGOTS 14 2
put hopper - 15 2 east
put rolling_mill MILL 16 2 south recipe=steel_plate
put hopper - 17 2 east
put crate PLATES 18 2
put junction FIRST 4 1
fill shaft 2 1 3 1 east
put pulley BELT1 1 1 east
fill shaft 5 1 15 1 east
put junction LAST 16 1
put pulley BELT2 1 6 east
belt BELT1 BELT2
fill shaft 2 6 5 6 east
put junction - 6 6
put crate LIMESTONE 4 5
put hopper - 5 5 east
put crusher CRUSHER2 6 5 north recipe=crushed_limestone
put splitter - 6 4 north
put chute - 6 3 north
fill chute 7 4 9 4 east
put chute - 10 4 north
put chute - 10 3 north
trial
fill heavy_foundation 17 0 21 1
put industrial_engine ENGINE 17 1 west set=3
put industrial_boiler BOILER 20 1 west

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **From ore to plate**
  `ORE=iron_ore*24 LIMESTONE=limestone*8 BURDEN=coke*60 IRON=coal*20 BOILER=coal*20 BOILER.water=120 wait=800 PLATES?>steel_plate*7 INGOTS?>slag*1`
- **The coke runs out**
  `ORE=iron_ore*24 LIMESTONE=limestone*8 IRON=coal*20 BOILER=coal*20 BOILER.water=120 wait=200 PLATES?0 BURDEN=coke*60 wait=500 PLATES?>steel_plate*2`
- **Saved**
  `ORE=iron_ore*24 LIMESTONE=limestone*8 BURDEN=coke*60 IRON=coal*20 BOILER=coal*20 BOILER.water=120 wait=300 save wait=500 PLATES?>steel_plate*7`

[All plans](README.md)
