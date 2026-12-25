# BP-155 Hydraulic cylinder

What a cylinder can push and how fast it goes, for your bore, rod and stroke.

| | |
|---|---|
| Identifier | `BP-155` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Directional valve](../../items/power/oil_valve.md), [Hydraulic unit](../../items/power/hydraulic_unit.md), [Relief manifold](../../items/power/relief_manifold.md), [Hydraulic lift](../../items/power/hydraulic_lift.md) |

## What it is good for

- Choosing a cylinder before it is built

## Limits

Force is pressure times area; the rod takes some of the area away on the way back, so it pulls less and goes faster. At its ends it stops, and the pressure climbs to the relief valve.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Bore, mm | 63 | 25 to 160 |
| Rod, mm | 36 | 12 to 110 |
| Stroke, mm | 400 | 50 to 2000 |
| Load, kN | 20 | 0 to 200 |
| Pressure, bar | 150 | 40 to 190 |

The rod has to be thinner than eight tenths of the bore.

This load is too heavy for this bore and pressure.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 200
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P TANK 150 bar
valve V P TANK A B shut
cylinder CYL A B 63 36 400 mm
load CYL 20 kN

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It goes out to its end**
  `H.PUMP=1 H.V.A=1 wait=7 H.CYL.END?1 H.CYL.MM?400~1 H.CYL.STUCK?0`
- **And back**
  `H.PUMP=1 H.V.A=1 wait=1 H.V.A=0 H.V.B=1 wait=7 H.CYL.HOME?1`
- **Too heavy: nothing moves, nothing is gained**
  `H.CYL.LOAD=97 H.PUMP=1 H.V.A=1 wait=3 H.CYL.MM?<1 H.KJ_OUT?<0.1`
- **It gives no more than it was given**
  `H.PUMP=1 H.V.A=1 wait=5 H.BALANCE?<0.01`

[All plans](README.md)
