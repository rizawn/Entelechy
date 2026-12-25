# BP-192 CNC facing job

Takes the top of a block down to the thickness that is wanted, flat all over.

| | |
|---|---|
| Identifier | `BP-192` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [CNC mill](../../items/manufacturing/cnc_mill.md), [End mill set](../../items/tools/end_mill.md), [Steel stock](../../items/materials/steel_stock.md) |

## What it is good for

- The first cut of nearly every part

## Limits

At most 10 mm at once and never more than half of what is there. The outline has to be cut as well, for the block is larger than the part.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Width, mm | 80 | 20 to 300 |
| Height, mm | 60 | 20 to 300 |
| Thickness, mm | 15 | 6 to 50 |
| Taken off, mm | 3 | 1 to 5 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit M mill
block steel 84 64 18
make plate steel width=80 height=60 thickness=15 holes=0
tool 1 end_mill
clamp
T1
face 3
outline 80 60 15
release

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Flat and as thick as wanted**
  `STOCK=steel_stock*99 M.START^ wait=900 OUT?1 M.GOOD?1`
- **It says what it is doing**
  `STOCK=steel_stock*99 M.START^ wait=4 M.SPIN?1 M.TOOL?1 M.CLAMP?1 M.STEP?3`
- **The door is opened**
  `STOCK=steel_stock*99 M.START^ wait=4 M.GUARD=0 M.ALARM?8 M.SPIN?0`

[All plans](README.md)
