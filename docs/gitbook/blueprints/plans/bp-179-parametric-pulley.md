# BP-179 Parametric pulley

Two pulleys for one belt: the ratio is that of their diameters.

| | |
|---|---|
| Identifier | `BP-179` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [Polymer stock](../../items/materials/polymer_stock.md), [CNC lathe](../../items/manufacturing/cnc_lathe.md) |

## What it is good for

- Quiet drives over some distance

## Limits

The groove has to be as wide as the belt, and the pulley at least five times as thick as the belt is wide, or the belt breaks from bending. Both turn the same way.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Small, mm | 80 | 50 to 300 |
| Large, mm | 160 | 50 to 600 |
| Bore, mm | 20 | 6 to 60 |
| Belt | 13 mm | 10 mm, 13 mm, 17 mm, 22 mm |

The bore leaves nothing below the groove.

So wide a belt needs at least 110 mm.

So wide a belt needs at least 85 mm.

So wide a belt needs at least 65 mm.

The large one is too small for so wide a belt.

The large one is too small for so wide a belt.

The large one is too small for so wide a belt.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
pulley P steel diameter=80 bore=20 profile=13
pulley Q steel diameter=160 bore=20 profile=13
belt B polymer length=720 profile=13
join P B
join B Q
turn P Q

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The belt fits both**
  `OK?1`
- **The ratio of the diameters**
  `P.RPM=1600 Q.RPM?800~1`
- **A groove for another belt**
  `Q.PROFILE=12 OK?0`
- **Too small for its belt**
  `P.PROFILE=22 P.DIAMETER=60 P.OK?0`

[All plans](README.md)
