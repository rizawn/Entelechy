# BP-189 Parametric linear guide

Lets a carriage go in one line and stops it at both ends.

| | |
|---|---|
| Identifier | `BP-189` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Linear rail](../../items/materials/linear_rail.md), [Frame rail](../../items/materials/frame_rail.md) |

## What it is good for

- Axis of a machine
- Under a gripper

## Limits

It goes as far as the rail is longer than the carriage. Class 1 carries 2 kN, class 2 carries 8 kN, class 3 carries 25 kN.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Length, mm | 500 | 100 to 3000 |
| Load class | 1 | 1 to 3 |
| Carriage, mm | 60 | 20 to 300 |

The carriage has nowhere to go.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
guide RAIL steel length=500 class=1 carriage=60
frame BEAM steel span=500 profile=60 mounts=2 thread=8
join RAIL BEAM

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It lies on its beam**
  `OK?1`
- **Its way ends at both ends**
  `RAIL.TRAVEL?440`
- **It carries what its class says**
  `RAIL.N=1900 RAIL.SAFE?>1`
- **Too heavy**
  `RAIL.N=26000 RAIL.SAFE?<1`
- **Longer than its beam**
  `BEAM.SPAN=450 OK?0`
- **A carriage as long as the rail**
  `RAIL.CARRIAGE=500 RAIL.OK?0`

[All plans](README.md)
