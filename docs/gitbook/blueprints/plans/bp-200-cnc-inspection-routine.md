# BP-200 CNC inspection routine

Every part is felt: good ones go on, bad ones into a bin, and the lathe learns that its tool is worn.

| | |
|---|---|
| Identifier | `BP-200` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [Measuring station](../../items/power/measuring_station.md), [Measuring probe](../../items/materials/measuring_probe.md), [CNC lathe](../../items/manufacturing/cnc_lathe.md) |

## What it is good for

- Behind every machine tool

## Limits

A machine does not know that its part is wrong until something measures it. The probe in the machine stops the job at once; the station finds what the probe missed.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Tolerance, hundredths of a mm | 10 | 2 to 15 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit L lathe
bar steel 42 57
make shaft steel diameter=40 length=40
tol 0.10
to TRAY
tool 1 turning_tool
clamp
T1
face 1
turn 40 44
cut 40
release
unit G gauge
make shaft steel diameter=40 length=40
from TRAY
to GOOD
bad WASTE
check

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A good one**
  `STOCK=steel_stock*20 G.START=1 L.START^ wait=100 GOOD?1 WASTE?0 G.PASS?1`
- **A bad one**
  `STOCK=steel_stock*20 G.START=1 L.T1=900 L.START^ wait=100 GOOD?0 WASTE?1 G.REJECT?1`
- **Another kind of part**
  `TRAY=copper_plate G.START=1 wait=10 WASTE?copper_plate*1 GOOD?0`

[All plans](README.md)
