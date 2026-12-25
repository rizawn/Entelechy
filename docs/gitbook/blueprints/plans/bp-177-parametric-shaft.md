# BP-177 Parametric shaft

A shaft of your length and thickness, and the greatest torque it bears.

| | |
|---|---|
| Identifier | `BP-177` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [CNC lathe](../../items/manufacturing/cnc_lathe.md) |

## What it is good for

- Between a motor and what it drives

## Limits

What it bears grows with the third power of its thickness: twice as thick bears eight times as much. Longer than sixty times its thickness it would whip.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Diameter, mm | 25 | 6 to 100 |
| Length, mm | 400 | 20 to 2000 |
| Material | Steel | Steel, Bronze, Polymer |

So thin and long it would whip.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
shaft SHAFT steel diameter=25 length=400
gear G steel teeth=60 module=6 width=40 bore=25
join G SHAFT
turn SHAFT G

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It fits the gear on it**
  `OK?1 SHAFT.PIECES?>0`
- **Below what it bears**
  `SHAFT.RPM=100 SHAFT.NM=7 SAFE?>1`
- **Twisted off**
  `SHAFT.NM=200000 SAFE?<1`
- **Thicker than the bore**
  `SHAFT.DIAMETER=26 OK?0`
- **Thin as a wire**
  `SHAFT.LENGTH=2000 SHAFT.DIAMETER=20 SHAFT.OK?0`

[All plans](README.md)
