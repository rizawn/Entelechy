# BP-193 CNC drilling job

A plate with four holes that lie where the drawing says.

| | |
|---|---|
| Identifier | `BP-193` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [CNC mill](../../items/manufacturing/cnc_mill.md), [Twist drill set](../../items/tools/twist_drill.md), [End mill set](../../items/tools/end_mill.md), [Machine plate](../../items/materials/machine_plate.md) |

## What it is good for

- Everything that is bolted on

## Limits

A drill goes twelve times as deep as it is wide. A hole that would cut the edge or leave the plate is refused before the first chip falls.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Width, mm | 120 | 60 to 300 |
| Height, mm | 80 | 60 to 300 |
| Thickness, mm | 10 | 4 to 40 |
| Hole, mm | 9 | 5 to 20 |
| From the edge, mm | 15 | 15 to 25 |

Too close to the edge.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit M mill
block steel 124 84 12
make plate steel width=120 height=80 thickness=10 holes=4 hole=9 edge=15
tool 1 end_mill
tool 2 twist_drill
clamp
T1
face 2
outline 120 80 10
T2
hole 15 15 9 10
hole 105 15 9 10
hole 15 65 9 10
hole 105 65 9 10
release

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Four holes in their places**
  `STOCK=steel_stock*99 M.START^ wait=900 OUT?1 M.GOOD?1`
- **The drill is missing: it stops before the hole**
  `STOCK=steel_stock*99 M.T2=-1 M.START^ wait=900 M.ALARM?3 M.SPIN?0 OUT?0`
- **Held and let go on**
  `STOCK=steel_stock*99 M.START^ wait=5 M.STOP=1 wait=5 M.RUN?0 M.STOP=0 M.START^ wait=900 OUT?1`

[All plans](README.md)
