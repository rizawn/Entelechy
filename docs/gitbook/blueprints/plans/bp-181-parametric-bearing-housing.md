# BP-181 Parametric bearing housing

Holds a shaft and is bolted to something: bore, holes and what it may carry.

| | |
|---|---|
| Identifier | `BP-181` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [Industrial bearing](../../items/materials/industrial_bearing.md), [CNC mill](../../items/manufacturing/cnc_mill.md) |

## What it is good for

- Both ends of a shaft

## Limits

Class 1 carries 2 kN, class 2 carries 8 kN, class 3 carries 25 kN. The bolts need room beside the bearing.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Bore, mm | 25 | 10 to 100 |
| Between its bolts, mm | 100 | 50 to 380 |
| Load class | 1 | 1 to 3 |

The bolts would sit in the bearing.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
bearing HOUSING steel bore=25 mount=100 hole=9 class=1
shaft SHAFT steel diameter=25 length=300
plate BASE steel width=140 height=100 thickness=12 holes=4 hole=9 edge=20
bolt SCREW steel thread=8 length=40
join HOUSING SHAFT
join HOUSING BASE
join SCREW HOUSING

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Shaft, plate and bolts fit**
  `OK?1`
- **It carries what its class says**
  `HOUSING.N=1900 HOUSING.SAFE?>1`
- **Too heavy for any class**
  `HOUSING.N=26000 HOUSING.SAFE?<1`
- **Another shaft**
  `SHAFT.DIAMETER=27 OK?0`
- **Holes that do not meet the plate**
  `HOUSING.MOUNT=106 OK?0`
- **Bolts too close to the bearing**
  `HOUSING.MOUNT=45 HOUSING.OK?0`

[All plans](README.md)
