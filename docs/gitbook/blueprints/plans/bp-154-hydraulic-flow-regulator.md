# BP-154 Hydraulic flow regulator

A rod that goes out at the same speed with and without a load.

| | |
|---|---|
| Identifier | `BP-154` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Flow regulator](../../items/power/flow_regulator.md), [Directional valve](../../items/power/oil_valve.md), [Hydraulic unit](../../items/power/hydraulic_unit.md) |

## What it is good for

- Feed of a tool
- A lift that shall not jump

## Limits

It can only hold back. What the pump gives too much goes over the relief valve. When the load needs more pressure than there is, the rod stands whatever is set here. Backwards it does not regulate.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Litres a minute | 4 | 2 to 15 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 50
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P TANK 140 bar
valve V P TANK A0 B shut
flow F A0 A 4 l/min
cylinder CYL A B 50 28 1000 mm

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Its speed is flow by area**
  `H.PUMP=1 H.V.A=1 wait=2 H.CYL.MMS?34~3`
- **The same with a load**
  `H.CYL.LOAD=15 H.PUMP=1 H.V.A=1 wait=2 H.CYL.MMS?34~3`
- **Too heavy**
  `H.CYL.LOAD=40 H.PUMP=1 H.V.A=1 wait=2 H.CYL.MM?<1 H.F.LPM?<0.2`
- **Freely back**
  `H.PUMP=1 H.V.A=1 wait=4 H.V.A=0 H.V.B=1 H.CYL.MMS?<-100`

[All plans](README.md)
