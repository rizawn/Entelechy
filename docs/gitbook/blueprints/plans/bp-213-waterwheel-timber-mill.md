# BP-213 Waterwheel timber mill

The river saws planks on one side and timber on the other, day and night.

| | |
|---|---|
| Identifier | `BP-213` |
| Kind | Whole works: Whole works |
| Required research | Stage 6, Industrial automation |
| Works with | [Waterwheel](../../items/power/waterwheel.md), [Reduction gears](../../items/power/gears_large.md), [Sawmill](../../items/manufacturing/sawmill.md), [Feeder hopper](../../items/logistics/hopper.md) |

## What it is good for

- Wood for everything that is built later

## Limits

It has to stand at the bank of a river that runs from left to right in front of it, on level ground. A lake turns no wheel.

## Building it

5 by 3 cells, 11 pieces, on the bank of a river.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Waterwheel](../../items/power/waterwheel.md) | 1 |
| [Reduction gears](../../items/power/gears_large.md) | 1 |
| [Shaft junction](../../items/power/junction.md) | 1 |
| [Storage crate](../../items/logistics/crate.md) | 4 |
| [Feeder hopper](../../items/logistics/hopper.md) | 2 |
| [Sawmill](../../items/manufacturing/sawmill.md) | 2 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
ground river
put waterwheel WHEEL 2 0 south
put gears_large - 2 1 north
put junction - 2 2
put crate LOGS 3 0
put hopper - 3 1 south
put sawmill SAW 3 2 east recipe=planks
put crate PLANKS 4 2
put crate WOOD 1 0
put hopper - 1 1 south
put sawmill BEAM 1 2 west recipe=timber
put crate TIMBER 0 2

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Two saws by one river**
  `LOGS=wood*20 WOOD=wood*20 wait=180 SAW.rpm?>10 PLANKS?>planks*6 TIMBER?>timber*3 TIMBER?>bark*3`
- **No wood, and then some**
  `wait=30 PLANKS?0 SAW.rpm?>10 LOGS=wood*5 wait=90 PLANKS?>planks*3`
- **Saved**
  `LOGS=wood*20 wait=60 save wait=120 PLANKS?>planks*6`

[All plans](README.md)
