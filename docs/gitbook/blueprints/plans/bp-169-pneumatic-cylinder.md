# BP-169 Pneumatic cylinder

What an air cylinder can push, for your bore, stroke, pressure and load.

| | |
|---|---|
| Identifier | `BP-169` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Air valve](../../items/power/air_valve.md), [Air pusher](../../items/power/air_pusher.md), [Air service unit](../../items/power/air_service_unit.md) |

## What it is good for

- Choosing a cylinder

## Limits

Six bar on a bore of 40 mm push with 75 kg, no more. When the air is gone, a load pushes it back. It is quick and has no patience: for a slow and even way take oil or a screw.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Bore, mm | 40 | 10 to 160 |
| Stroke, mm | 300 | 20 to 1000 |
| Load, N | 200 | 0 to 5000 |
| Pressure, bar | 6 | 2 to 7 |

This load is too heavy for this bore and pressure.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor C AIR P 250 l/min 9 bar 2.2 kW
vessel T P 100 l
reducer R P Q 6 bar
valve V Q AIR A B vent
cylinder CYL A B 40 13 300 mm

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It goes out with its load**
  `A.CYL.LOAD=200e-3 A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=5 A.CYL.END?1`
- **It pushes at its end**
  `A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=7 A.CYL.KN?>4800e-4`
- **Too heavy**
  `A.CYL.LOAD=960e-3 A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=3 A.CYL.MM?<5`
- **The air is gone: the load comes back**
  `A.CYL.LOAD=380e-3 A.C=1 A.T.BAR=7 wait=2 A.V.A=1 wait=5 A.V.A=0 wait=7 A.CYL.MM?<5`

[All plans](README.md)
