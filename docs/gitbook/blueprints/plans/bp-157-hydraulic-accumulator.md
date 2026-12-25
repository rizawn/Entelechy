# BP-157 Hydraulic accumulator

A small pump fills it slowly, a big cylinder empties it in a second.

| | |
|---|---|
| Identifier | `BP-157` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Oil accumulator](../../items/power/oil_accumulator.md), [Hydraulic unit](../../items/power/hydraulic_unit.md), [Relief manifold](../../items/power/relief_manifold.md) |

## What it is good for

- A press that works for one second in ten
- A clamp that has to hold when the current is gone

## Limits

It gives back only what was put in, and only down to the pressure of its gas; below that it is empty. A check valve keeps it from running back through the pump.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Gas, litres | 10 | 2 to 50 |
| Gas pressure, bar | 60 | 20 to 100 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 100
pump PUMP TANK P0 6 l/min 200 bar 2.2 kW
relief RV P0 TANK 160 bar
check CV P0 P 40 l/min
store ACC P 10 l 60 bar
valve V P TANK A B shut
cylinder CYL A B 50 28 400 mm
load CYL 6 kN

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It fills up to the relief valve**
  `H.PUMP=1 wait=90 H.P?>150 H.ACC.L?>3 H.ACC.L?<10`
- **It works without the pump**
  `H.PUMP=1 wait=90 H.PUMP=0 H.V.A=1 wait=2 H.CYL.END?1 H.P?>60`
- **It is not endless**
  `H.PUMP=0 H.V.A=1 wait=5 H.CYL.MM?<5 H.ACC.L?0~0.01`
- **It gives no more than it took**
  `H.PUMP=1 wait=90 H.ACC.KJ?>1 H.BALANCE?<0.01`

[All plans](README.md)
