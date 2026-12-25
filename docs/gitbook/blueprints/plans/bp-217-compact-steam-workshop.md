# BP-217 Compact steam workshop

One boiler, one engine and one shaft for a saw, a lathe and a hammer: the smallest works that stands anywhere.

| | |
|---|---|
| Identifier | `BP-217` |
| Kind | Whole works: Whole works |
| Required research | Stage 12, Phase E: Pilot current |
| Works with | [Small boiler](../../items/thermal/boiler.md), [Small steam engine](../../items/power/steam_engine.md), [Sawmill](../../items/manufacturing/sawmill.md), [Lathe](../../items/manufacturing/lathe.md), [Trip hammer](../../items/manufacturing/trip_hammer.md) |

## What it is good for

- Far from any river
- The first works with a fire of its own

## Limits

The engine gives 480 W, enough for these three and no more. Its tank lasts for hours, the coal in its box for a shift.

## Building it

12 by 5 cells, 25 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 6 |
| [Feeder hopper](../../items/logistics/hopper.md) | 7 |
| [Small boiler](../../items/thermal/boiler.md) | 1 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Fill funnel](../../items/fluids/fill_funnel.md) | 1 |
| [Small steam engine](../../items/power/steam_engine.md) | 1 |
| [Shaft junction](../../items/power/junction.md) | 2 |
| [Shaft](../../items/power/shaft.md) | 3 |
| [Sawmill](../../items/manufacturing/sawmill.md) | 1 |
| [Lathe](../../items/manufacturing/lathe.md) | 1 |
| [Trip hammer](../../items/manufacturing/trip_hammer.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put crate COAL 0 2
put hopper - 1 2 east
put boiler BOILER 2 2 east
put water_tank TANK 2 3
put fill_funnel FUNNEL 2 4
put steam_engine ENGINE 4 2 east
put junction LINE 5 2
put shaft - 6 2 east
fill shaft 7 2 8 2 east
put junction - 9 2
put crate WOOD 3 3
put hopper - 4 3 east
put sawmill SAW 5 3 south recipe=planks
put hopper - 6 3 east
put crate PLANKS 7 3
put hopper - 8 3 east
put lathe LATHE 9 3 south recipe=turn_blank
put hopper - 10 3 east
put crate BLANKS 11 3
put crate METAL 7 1
put hopper - 8 1 east
put trip_hammer HAMMER 9 1 north recipe=press_iron
put hopper - 10 1 east
put crate PLATES 11 1

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Everything at once**
  `TANK.water=150 COAL=coal*20 WOOD=wood*12 METAL=refined_iron*8 wait=400 PLATES?>iron_plate*5 BLANKS?>gear_blank*8 BOOK.fuel?>800 ENGINE.rpm?>40`
- **No fire, no work**
  `TANK.water=150 WOOD=wood*12 wait=60 PLANKS?0 COAL=coal*20 wait=200 BLANKS?>gear_blank*3`
- **The steam is shut off**
  `TANK.water=150 COAL=coal*20 WOOD=wood*12 wait=120 ENGINE.on=0 wait=200 SAW.rpm?0 ENGINE.on=1 wait=200 BLANKS?>gear_blank*5`
- **Saved**
  `TANK.water=150 COAL=coal*20 WOOD=wood*12 wait=120 save wait=200 BLANKS?>gear_blank*5`

[All plans](README.md)
