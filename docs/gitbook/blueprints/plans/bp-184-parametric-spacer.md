# BP-184 Parametric spacer

A sleeve that keeps two things on a shaft apart.

| | |
|---|---|
| Identifier | `BP-184` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [Polymer stock](../../items/materials/polymer_stock.md), [CNC lathe](../../items/manufacturing/cnc_lathe.md) |

## What it is good for

- Between two bearings

## Limits

It may have a millimetre of play on its shaft, not more and never less than none. Most of the bar it is cut from becomes chips when its wall is thin.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Outside, mm | 40 | 10 to 200 |
| Bore, mm | 25 | 6 to 120 |
| Length, mm | 30 | 1 to 300 |
| Material | Steel | Steel, Bronze, Polymer |

Its wall is at least a millimetre.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
spacer SLEEVE steel diameter=40 bore=25 length=30
shaft SHAFT steel diameter=25 length=300
join SLEEVE SHAFT

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It slides on**
  `OK?1`
- **What it takes and what is left**
  `SLEEVE.STOCK?>0 SLEEVE.CHIPS?>0 SLEEVE.PIECES?>0`
- **A millimetre of play is allowed**
  `SLEEVE.BORE=26 SLEEVE.DIAMETER=45 OK?1`
- **Too wide**
  `SLEEVE.BORE=27 SLEEVE.DIAMETER=45 OK?0`
- **No wall left**
  `SLEEVE.BORE=40 SLEEVE.OK?0`

[All plans](README.md)
