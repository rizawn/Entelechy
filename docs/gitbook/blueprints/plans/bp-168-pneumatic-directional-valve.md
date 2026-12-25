# BP-168 Pneumatic directional valve

Feeds one side and lets the other out into the open; with a shut middle the rod stays, softly.

| | |
|---|---|
| Identifier | `BP-168` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Air valve](../../items/power/air_valve.md), [Air tank](../../items/power/air_tank.md), [Silencer](../../items/materials/silencer.md) |

## What it is good for

- Every air cylinder

## Limits

What is let out is gone: each stroke costs its cylinder full of pressed air. In the shut middle a rod stays, but a load still moves it, for air gives way.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
vessel T P 100 l
compressor C AIR P 250 l/min 7 bar 2.2 kW
valve V P AIR A B shut
cylinder CYL A B 40 16 300 mm

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Out and back**
  `A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=1 A.CYL.END?1 A.V.A=0 A.V.B=1 wait=1 A.CYL.HOME?1`
- **The other side is let out**
  `A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=2 A.B?<0.1 A.A?>5`
- **Without a coil it stays**
  `A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=1 A.V.A=0 wait=5 A.CYL.END?1 A.A?>4`
- **Every stroke costs air**
  `A.C=1 A.T.BAR=7 wait=2 A.C=0 A.V.A=1 wait=1 A.V.A=0 A.V.B=1 wait=1 A.V.B=0 A.V.A=1 wait=1 A.V.A=0 A.V.B=1 wait=1 A.P?<6.9`

[All plans](README.md)
