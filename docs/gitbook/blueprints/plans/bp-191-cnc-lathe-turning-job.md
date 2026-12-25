# BP-191 CNC lathe turning job

A round part of your diameter and length out of a bar.

| | |
|---|---|
| Identifier | `BP-191` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [CNC lathe](../../items/manufacturing/cnc_lathe.md), [Turning tool](../../items/tools/turning_tool.md), [Steel stock](../../items/materials/steel_stock.md) |

## What it is good for

- Shafts and pins

## Limits

The jaws hold the last 12 mm of the bar, so it has to be that much longer. Material is taken from the stock before the first cut; a job that is broken off leaves a misfit part and no material back.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Diameter, mm | 30 | 8 to 100 |
| Length, mm | 100 | 20 to 500 |

So thin and long it would bend under the tool.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit L lathe
bar steel 32 117
make shaft steel diameter=30 length=100
tol 0.10
tool 1 turning_tool
clamp
T1
face 1
turn 30 104
cut 100
release

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A part comes out and stock is used**
  `STOCK=steel_stock*40 L.START^ wait=200 OUT?1 STOCK?<40 L.GOOD?1 L.ALARM?0`
- **No material**
  `STOCK=0 L.START^ wait=5 L.ALARM?1 OUT?0`
- **A blunt tool: the part is wrong**
  `STOCK=steel_stock*40 L.T1=800 L.START^ wait=200 OUT?misfit_part*1 L.BAD?1`
- **The tool breaks**
  `STOCK=steel_stock*40 L.T1=999.9 L.START^ wait=100 L.ALARM?4 OUT?0 L.RESET=1 BIN?misfit_part*1`
- **The current goes in the cut**
  `STOCK=steel_stock*40 L.START^ wait=5 L.POWER=0 wait=1 L.POWER=1 L.ALARM?6 L.RESET=1 BIN?misfit_part*1 OUT?0`

[All plans](README.md)
