# BP-199 CNC workholding routine

No cut before the clamp says it holds, and no moment longer than it does.

| | |
|---|---|
| Identifier | `BP-199` |
| Kind | Machine tools: Job of a machine tool |
| Required research | Stage 60, Tools that follow a drawing |
| Works with | [CNC mill](../../items/manufacturing/cnc_mill.md), [Hydraulic clamp](../../items/power/hydraulic_clamp.md), [Directional valve](../../items/power/oil_valve.md), [Hydraulic unit](../../items/power/hydraulic_unit.md) |

## What it is good for

- Machine tools with a clamp of their own circuit

## Limits

The clamp says tight only when it has met something and presses. After four seconds without it, or when it lets go in the cut, the machine stops and the piece is lost.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pressure, bar | 120 | 60 to 180 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit M mill
block steel 84 64 17
make plate steel width=80 height=60 thickness=15 holes=0
tool 1 end_mill
clamp
T1
face 2
outline 80 60 15
release
unit H oil 50
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P TANK 120 bar
valve V P TANK A B spring
cylinder JAW A B 50 28 100 mm
wall JAW 60 mm
wire M.CLAMP H.V.A
wire H.JAW.TIGHT M.CLAMPED

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It clamps, cuts and lets go**
  `STOCK=steel_stock*20 H.PUMP=1 wait=1 M.START^ wait=200 OUT?1 M.GOOD?1 H.JAW.TIGHT?0`
- **No oil: no cut**
  `STOCK=steel_stock*20 H.PUMP=0 wait=1 M.START^ wait=8 M.ALARM?2 M.SPIN?0`
- **The oil fails in the cut**
  `STOCK=steel_stock*20 H.PUMP=1 wait=1 M.START^ wait=8 M.SPIN?1 H.PUMP=0 H.RV.SET=5 wait=2 M.ALARM?2 M.SPIN?0 OUT?0`

[All plans](README.md)
