# BP-195 CNC pocket job

A pocket in the middle of a plate, as deep as you want but not through.

| | |
|---|---|
| Identifier | `BP-195` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [CNC mill](../../items/manufacturing/cnc_mill.md), [End mill set](../../items/tools/end_mill.md), [Press die](../../items/materials/press_die.md) |

## What it is good for

- Dies
- Seats for bearings and boards

## Limits

The tool has to get in: at least 4 mm wide and at most four times as deep as wide. A millimetre stays as its bottom.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Plate width, mm | 100 | 40 to 300 |
| Plate height, mm | 80 | 40 to 300 |
| Thickness, mm | 30 | 6 to 60 |
| Wall, mm | 15 | 3 to 60 |
| Depth, mm | 15 | 1 to 50 |

It would go through the bottom.

No room for the tool.

No room for the tool.

Too deep for so narrow a pocket.

Too deep for so narrow a pocket.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit M mill
block steel 104 84 32
make plate steel width=100 height=80 thickness=30 holes=0
with pocket 15 15 70 50 15
tool 1 end_mill
clamp
T1
face 2
outline 100 80 30
pocket 15 15 70 50 15
release

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The pocket is there**
  `STOCK=steel_stock*99 M.START^ wait=1900 OUT?1 M.GOOD?1`
- **Saved in the middle and gone on**
  `STOCK=steel_stock*99 M.START^ wait=6 save wait=1900 OUT?1 M.GOOD?1`
- **Chips cost work**
  `STOCK=steel_stock*99 M.START^ wait=1900 M.KJ?>50`

[All plans](README.md)
