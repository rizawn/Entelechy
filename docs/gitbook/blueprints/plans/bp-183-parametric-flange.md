# BP-183 Parametric flange

Two discs that are bolted together: the circle of their holes is what has to agree.

| | |
|---|---|
| Identifier | `BP-183` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [Pipe flange](../../items/materials/pipe_flange.md), [CNC lathe](../../items/manufacturing/cnc_lathe.md) |

## What it is good for

- Motor to gearbox
- Pipes and machines that must come apart again

## Limits

Same circle, same number, same size of holes: then they meet, whatever else differs. It carries by the friction the bolts make.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Diameter, mm | 160 | 80 to 400 |
| Circle of holes, mm | 120 | 50 to 370 |
| Holes | 6 | 3 to 16 |
| Bore, mm | 50 | 10 to 300 |

The holes run out of the edge.

The holes run into the bore.

So many holes do not fit on the circle.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
flange ONE steel diameter=160 bore=50 circle=120 holes=6 hole=11 thickness=14
flange TWO steel diameter=160 bore=50 circle=120 holes=6 hole=11 thickness=14
bolt SCREW steel thread=10 length=45
join ONE TWO
join SCREW ONE
join SCREW TWO

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **They meet**
  `OK?1 ONE.MOST?>0`
- **Another circle**
  `TWO.CIRCLE=118 OK?0`
- **One hole more**
  `TWO.HOLES=7 OK?0`
- **Holes over the edge**
  `ONE.CIRCLE=160 ONE.OK?0`
- **Holes into the bore**
  `ONE.BORE=120 ONE.OK?0`

[All plans](README.md)
