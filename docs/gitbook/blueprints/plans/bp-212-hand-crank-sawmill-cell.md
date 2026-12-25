# BP-212 Hand-crank sawmill cell

One turns, one saws: planks before there is any other power.

| | |
|---|---|
| Identifier | `BP-212` |
| Kind | Whole works: Whole works |
| Required research | Stage 3, Mechanical transmission |
| Works with | [Hand crank](../../items/power/crank.md), [Shaft](../../items/power/shaft.md), [Sawmill](../../items/manufacturing/sawmill.md), [Storage crate](../../items/logistics/crate.md) |

## What it is good for

- The first machine of a new place

## Limits

It works only while somebody turns the crank.

## Building it

4 by 1 cells, 4 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Hand crank](../../items/power/crank.md) | 1 |
| [Shaft](../../items/power/shaft.md) | 1 |
| [Sawmill](../../items/manufacturing/sawmill.md) | 1 |
| [Storage crate](../../items/logistics/crate.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put crank C 0 0 east
put shaft - 1 0 east
put sawmill SAW 2 0 east recipe=planks
put crate OUT 3 0

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Planks while somebody turns**
  `SAW=wood*5 C.turn=1 wait=60 SAW.rpm?>5 OUT?>planks*3 C.turn=0 wait=20 SAW.rpm?0`
- **Saved in the middle**
  `SAW=wood*5 C.turn=1 wait=20 save wait=60 OUT?>planks*3`
- **Nobody turns**
  `SAW=wood*5 wait=30 OUT?0`

[All plans](README.md)
