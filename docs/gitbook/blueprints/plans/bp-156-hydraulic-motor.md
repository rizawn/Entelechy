# BP-156 Hydraulic motor

Turns oil into a slow and strong shaft that may stand still under load.

| | |
|---|---|
| Identifier | `BP-156` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Hydraulic motor](../../items/power/hydraulic_motor.md), [Directional valve](../../items/power/oil_valve.md), [Hydraulic unit](../../items/power/hydraulic_unit.md) |

## What it is good for

- A winch
- A mixer full of concrete
- Any shaft that has to start under load

## Limits

Speed is flow by the size of the motor, torque is pressure times its size. When the load is more than the pressure can turn it stands and takes no harm; the oil goes over the relief valve.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Size, cm3 a turn | 50 | 10 to 250 |
| Load, N*m | 40 | 1 to 400 |

This load is too much for this size.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 60
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P TANK 150 bar
valve V P TANK A B idle
motor M A B 50 cm3 40 N*m

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **It turns**
  `H.PUMP=1 H.V.A=1 wait=3 H.M.RPM?>300 H.M.RPM?<420`
- **The other way**
  `H.PUMP=1 H.V.B=1 wait=3 H.M.RPM?<-300`
- **Too heavy**
  `H.PUMP=1 H.V.A=1 H.M.LOAD=200 wait=3 H.M.RPM?0 H.M.STUCK?1 H.P?>150`
- **Less comes out than goes in**
  `H.PUMP=1 H.V.A=1 wait=5 H.KJ_OUT?>0.01 H.M.KW?<5`
- **At rest the pump idles**
  `H.PUMP=1 wait=2 H.M.RPM?0 H.P?<20 H.PUMP.KW?<1`

[All plans](README.md)
