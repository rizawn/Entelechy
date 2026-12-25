# BP-186 Parametric plate

A plate with holes in even rows, none of them outside it.

| | |
|---|---|
| Identifier | `BP-186` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [Machine plate](../../items/materials/machine_plate.md), [CNC mill](../../items/manufacturing/cnc_mill.md) |

## What it is good for

- Base of a machine
- Lid of a housing

## Limits

Holes lie in the corners first and then along two sides, at the same distance from the edge.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Width, mm | 200 | 60 to 800 |
| Height, mm | 120 | 60 to 800 |
| Thickness, mm | 10 | 2 to 40 |
| Holes | 4 | 0 to 12 |
| Hole, mm | 9 | 5 to 22 |

So many holes do not fit into the width.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
plate PLATE steel width=200 height=120 thickness=10 holes=4 hole=9 edge=20

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Every hole is inside**
  `OK?1 PLATE.PIECES?>0`
- **Holes over the edge**
  `PLATE.HOLES=4 PLATE.EDGE=4 PLATE.HOLE=9 OK?0`
- **Holes beyond the middle**
  `PLATE.HOLES=4 PLATE.EDGE=300 PLATE.WIDTH=100 OK?0`
- **A hole takes something away**
  `PLATE.HOLES=4 PLATE.HOLE=20 PLATE.CHIPS?>0`

[All plans](README.md)
