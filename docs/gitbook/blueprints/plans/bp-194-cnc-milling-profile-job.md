# BP-194 CNC milling profile job

Cuts the outline of a part out of a block: corners or round.

| | |
|---|---|
| Identifier | `BP-194` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [CNC mill](../../items/manufacturing/cnc_mill.md), [End mill set](../../items/tools/end_mill.md), [Steel stock](../../items/materials/steel_stock.md), [Polymer stock](../../items/materials/polymer_stock.md) |

## What it is good for

- Discs for gears
- Plates of any size

## Limits

The outline has to lie inside the block. What is around it becomes chips; steel chips can be melted down again.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Size, mm | 90 | 20 to 200 |
| Thickness, mm | 12 | 4 to 50 |
| Material | Steel | Steel, Bronze, Polymer |
| Bore, mm | 20 | 8 to 60 |

The bore leaves no ring.

The drill does not go that deep.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit M mill
bar steel 94 14
make spacer steel diameter=90 bore=20 length=12
tool 1 end_mill
tool 2 twist_drill
clamp
T1
face 2
outline round 90 12
T2
hole 45 45 20 12
release

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Round, and with its bore**
  `STOCK=steel_stock*50+bronze_stock*50+polymer_stock*50 M.START^ wait=900 OUT?1 M.GOOD?1`
- **Two in a row**
  `STOCK=steel_stock*50+bronze_stock*50+polymer_stock*50 M.START=1 wait=2000 OUT?>1`
- **No room for it**
  `OUT=copper_plate*40 STOCK=steel_stock*50+bronze_stock*50+polymer_stock*50 M.START^ wait=900 M.ALARM?7 OUT=0 M.RESET=1 M.ALARM?0 wait=1 OUT?1`

[All plans](README.md)
