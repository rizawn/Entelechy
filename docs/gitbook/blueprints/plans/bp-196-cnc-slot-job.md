# BP-196 CNC slot job

A slot along a plate, for a slide or a key.

| | |
|---|---|
| Identifier | `BP-196` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [CNC mill](../../items/manufacturing/cnc_mill.md), [End mill set](../../items/tools/end_mill.md) |

## What it is good for

- Guides
- Adjustable mounts

## Limits

The slot has to lie inside the part, and the tool is as wide as the slot: not below 4 mm.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Plate width, mm | 120 | 40 to 300 |
| Plate height, mm | 60 | 30 to 200 |
| Thickness, mm | 16 | 5 to 40 |
| Slot length, mm | 80 | 10 to 280 |
| Slot width, mm | 10 | 4 to 40 |
| Depth, mm | 8 | 1 to 30 |

It runs out of the part.

It runs out of the part.

It would go through.

Too deep for so narrow a tool.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit M mill
block steel 124 64 18
make plate steel width=120 height=60 thickness=16 holes=0
with slot 20 25 80 10 8
tool 1 end_mill
clamp
T1
face 2
outline 120 60 16
slot 20 25 80 10 8
release

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The slot is there**
  `STOCK=steel_stock*99 M.START^ wait=900 OUT?1 M.GOOD?1`
- **Without cutting fluid a tool lasts a third**
  `STOCK=steel_stock*99 M.COOL=0 M.START^ wait=900 M.T1?>3`
- **No tool**
  `STOCK=steel_stock*99 M.T1=-1 M.START^ wait=5 M.ALARM?3`

[All plans](README.md)
