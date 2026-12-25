# BP-190 Parametric gearbox

Two pairs of gears on three shafts in one housing: the ratio is the product of both.

| | |
|---|---|
| Identifier | `BP-190` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [Industrial bearing](../../items/materials/industrial_bearing.md), [CNC mill](../../items/manufacturing/cnc_mill.md), [CNC lathe](../../items/manufacturing/cnc_lathe.md) |

## What it is good for

- Slow and strong from a fast motor

## Limits

Each pair loses two in a hundred. The last shaft carries the most torque and has to be the thickest. After two pairs it turns the same way as the motor.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| First gear, teeth | 16 | 12 to 40 |
| Second gear, teeth | 48 | 12 to 100 |
| Third gear, teeth | 20 | 12 to 40 |
| Fourth gear, teeth | 48 | 12 to 80 |
| Module, mm | 2 | 1 to 3 |
| Torque of the motor, N*m | 10 | 1 to 40 |

The first gear is too small for its shaft.

The third gear is too small for its shaft.

The second gear is too small for its shaft.

Too much for the middle shaft.

The fourth gear is too small for its shaft.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
shaft IN steel diameter=15 length=120
shaft MID steel diameter=20 length=120
shaft OUT steel diameter=30 length=160
gear A steel teeth=16 module=2 width=30 bore=15
gear B steel teeth=48 module=2 width=30 bore=20
gear C steel teeth=20 module=2 width=40 bore=20
gear D steel teeth=48 module=2 width=40 bore=30
bearing BI steel bore=15 mount=80
bearing BM steel bore=20 mount=80
bearing BO steel bore=30 mount=80
housing CASE steel length=400 width=160 height=262
join IN A
join A B
join B MID
join MID C
join C D
join D OUT
join BI IN
join BM MID
join BO OUT
join BI CASE
join BM CASE
join BO CASE
join B CASE
join D CASE
turn IN OUT

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Everything fits into its case**
  `OK?1`
- **The ratio of both pairs**
  `IN.RPM=2304 OUT.RPM?320~0.5`
- **Four in a hundred are lost**
  `IN.RPM=1000 IN.NM=10 EFF?>95 EFF?<97`
- **It bears your motor**
  `IN.RPM=1000 IN.NM=10 SAFE?>1`
- **Teeth break**
  `IN.NM=4000 SAFE?<1`
- **A wrong wheel does not mesh**
  `D.MODULE=3 OK?0`
- **A shaft of another size**
  `OUT.DIAMETER=28 OK?0`
- **A wheel higher than its case**
  `CASE.HEIGHT=60 OK?0`

[All plans](README.md)
