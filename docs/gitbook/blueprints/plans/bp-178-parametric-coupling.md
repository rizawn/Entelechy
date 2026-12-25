# BP-178 Parametric coupling

Joins two shafts, also of different thickness, up to the torque it is rated for.

| | |
|---|---|
| Identifier | `BP-178` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [CNC lathe](../../items/manufacturing/cnc_lathe.md) |

## What it is good for

- Motor to gearbox

## Limits

It is never stronger than a shaft of its smaller bore. Its rating is a promise: above it the coupling is what gives way, so choose it a little below what must not break.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| First bore, mm | 24 | 6 to 100 |
| Second bore, mm | 20 | 6 to 100 |
| Rated, N*m | 60 | 1 to 2000 |

The first bore does not bear that.

The second bore does not bear that.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
shaft A steel diameter=24 length=200
shaft B steel diameter=20 length=200
coupling JOINT steel bore=24 other=20 rating=60
join A JOINT
join JOINT B
turn A B

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Both shafts fit**
  `OK?1`
- **What goes in comes out**
  `A.RPM=1450 A.NM=60 B.RPM?1450 B.NM?60 SAFE?1~0.01`
- **More than it is rated for**
  `A.NM=120 SAFE?<1`
- **A shaft of another size**
  `B.DIAMETER=21 OK?0`
- **A rating its bore cannot bear**
  `JOINT.RATING=5000 JOINT.BORE=20 JOINT.OK?0`

[All plans](README.md)
