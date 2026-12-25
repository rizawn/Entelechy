# BP-185 Parametric fastener

A bolt for a plate and a thread: which one goes through, which one holds, and how much.

| | |
|---|---|
| Identifier | `BP-185` |
| Kind | Parts by measure: Parts made to measure |
| Required research | Stage 59, Made to measure |
| Works with | [Steel stock](../../items/materials/steel_stock.md), [Steel bolts](../../items/materials/steel_bolt.md), [CNC lathe](../../items/manufacturing/cnc_lathe.md) |

## What it is good for

- Choosing bolts for a load

## Limits

It has to reach through the plate and as deep into the thread as it is thick. The hole is at most two millimetres wider than the bolt.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Thread | 10 mm | 4 mm, 5 mm, 6 mm, 8 mm, 10 mm, 12 mm, 16 mm, 20 mm |
| Length, mm | 50 | 30 to 200 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
bolt SCREW steel thread=10 length=50
plate TOP steel width=200 height=200 thickness=8 holes=4 hole=11 edge=40
join SCREW TOP

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It goes through and holds**
  `OK?1 SCREW.N=1000 SCREW.SAFE?>1`
- **Torn**
  `SCREW.N=200000 SCREW.SAFE?<1`
- **Too short**
  `TOP.THICKNESS=60 SCREW.LENGTH=60 OK?0`
- **A hole far too wide**
  `TOP.HOLE=30 OK?0`
- **No such thread**
  `SCREW.THREAD=7 SCREW.OK?0`

[All plans](README.md)
