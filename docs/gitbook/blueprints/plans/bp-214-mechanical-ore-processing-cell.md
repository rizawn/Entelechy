# BP-214 Mechanical ore processing cell

Ore in at one end, copper plate out at the other: crushed, sifted and hammered along one shaft.

| | |
|---|---|
| Identifier | `BP-214` |
| Kind | Whole works: Whole works |
| Required research | Stage 6, Industrial automation |
| Works with | [Crusher](../../items/manufacturing/crusher.md), [Conveyor](../../items/logistics/conveyor.md), [Sifter](../../items/manufacturing/sifter.md), [Trip hammer](../../items/manufacturing/trip_hammer.md) |

## What it is good for

- Behind a mine whose copper is still mixed with stone

## Limits

The right end of its shaft wants 250 W and more: a waterwheel or a steam engine. Gravel gathers in the middle crates, take it out now and then.

## Building it

12 by 5 cells, 27 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 4 |
| [Feeder hopper](../../items/logistics/hopper.md) | 4 |
| [Crusher](../../items/manufacturing/crusher.md) | 1 |
| [Conveyor](../../items/logistics/conveyor.md) | 3 |
| [Sifter](../../items/manufacturing/sifter.md) | 1 |
| [Trip hammer](../../items/manufacturing/trip_hammer.md) | 1 |
| [Shaft junction](../../items/power/junction.md) | 4 |
| [Shaft](../../items/power/shaft.md) | 9 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put crate ORE 0 2
put hopper - 1 2 east
put crusher CRUSHER 2 2 south recipe=crushed_ore
put conveyor B1 2 3 east
put conveyor B2 3 3 east
put conveyor B3 4 3 east
put crate MIDDLE 5 3
put hopper - 6 3 east
put sifter SIFTER 7 3 south recipe=copper_grit
put hopper - 8 3 east
put crate GRIT 9 3
put hopper - 10 3 east
put trip_hammer HAMMER 11 3 south recipe=copper_plate
put crate PLATES 11 4
put junction J1 2 1
put junction - 3 1
put shaft - 3 2 south
fill shaft 4 1 6 1 east
put junction - 7 1
put shaft - 7 2 south
fill shaft 8 1 10 1 east
put junction LAST 11 1
put shaft - 11 2 south
trial
put steam_engine ENGINE 12 1 west
put boiler BOILER 14 1 west

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **From ore to plate**
  `BOILER=coal*4 BOILER.water=20 ORE=ore*20 wait=300 PLATES?>copper_plate*2 MIDDLE?crushed_ore*0 GRIT?>gravel*7`
- **The shaft stops and turns again**
  `BOILER=coal*4 BOILER.water=20 ORE=ore*20 wait=120 ENGINE.on=0 wait=20 CRUSHER.rpm?0 ENGINE.on=1 wait=240 PLATES?>copper_plate*2`
- **Saved**
  `BOILER=coal*4 BOILER.water=20 ORE=ore*20 wait=90 save wait=210 PLATES?>copper_plate*2`

[All plans](README.md)
