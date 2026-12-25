# BP-153 Hydraulic directional valve

Out, in, or stay where you are: two coils decide where the oil goes.

| | |
|---|---|
| Identifier | `BP-153` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Directional valve](../../items/power/oil_valve.md), [Relief manifold](../../items/power/relief_manifold.md), [Hydraulic unit](../../items/power/hydraulic_unit.md) |

## What it is good for

- Every cylinder that has to come back

## Limits

With both coils on it does the same as with none. In the middle this one shuts all four lines, so the cylinder stays, and the pump goes over the relief valve.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 50
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P TANK 140 bar
valve V P TANK A B shut
cylinder CYL A B 50 28 400 mm
load CYL 5 kN

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Out**
  `H.PUMP=1 H.V.A=1 wait=1 H.CYL.MMS?>100 wait=4 H.CYL.END?1`
- **Back, and faster**
  `H.PUMP=1 H.V.A=1 wait=5 H.V.A=0 H.V.B=1 H.CYL.MMS?<-150 wait=4 H.CYL.HOME?1`
- **It stays**
  `H.PUMP=1 H.V.A=1 wait=1 H.V.A=0 wait=0.5 H.CYL.MMS?0~0.5 wait=5 H.CYL.MM?>100 H.CYL.MM?<350`
- **Both coils are none**
  `H.PUMP=1 H.V.A=1 H.V.B=1 wait=2 H.CYL.MM?<50`
- **No litre is lost**
  `H.PUMP=1 H.V.A=1 wait=3 H.V.A=0 H.V.B=1 wait=3 H.BALANCE?<0.01`

[All plans](README.md)
