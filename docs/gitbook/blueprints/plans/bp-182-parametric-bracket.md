# BP-182 Parametric bracket

An angle with holes: how wide, how thick, how many bolts, and what it carries.

| | |
|---|---|
| Identifier | `BP-182` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [CNC mill](../../items/manufacturing/cnc_mill.md), [Polymer printer](../../items/manufacturing/polymer_printer.md) |

## What it is good for

- Holding a sensor
- A shelf for a motor

## Limits

Twice as thick carries four times as much. A hole needs three quarters of its width to the edge and half its width to the next one.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Width, mm | 80 | 40 to 300 |
| Height, mm | 60 | 40 to 300 |
| Thickness, mm | 6 | 2 to 20 |
| Holes | 4 | 1 to 8 |
| Material | Steel | Steel, Bronze, Polymer |

So many holes need at least 71 mm.

So many holes need at least 96 mm.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
bracket ANGLE steel width=80 height=60 thickness=6 holes=4 hole=9 edge=12
bolt SCREW steel thread=8 length=18
join SCREW ANGLE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It can be made and bolted on**
  `OK?1 ANGLE.PIECES?>0`
- **A light load**
  `ANGLE.N=5 ANGLE.SAFE?>1`
- **Bent**
  `ANGLE.N=60000 ANGLE.SAFE?<1`
- **A hole over the edge**
  `ANGLE.EDGE=5 ANGLE.OK?0`
- **Holes into each other**
  `ANGLE.HOLES=8 ANGLE.WIDTH=60 ANGLE.OK?0`
- **Bolts too short**
  `SCREW.LENGTH=8 OK?0`

[All plans](README.md)
