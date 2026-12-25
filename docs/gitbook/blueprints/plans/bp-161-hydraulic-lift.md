# BP-161 Hydraulic lift

Carries goods up, waits there until they are off, and comes down slowly.

| | |
|---|---|
| Identifier | `BP-161` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Hydraulic lift](../../items/power/hydraulic_lift.md), [Directional valve](../../items/power/oil_valve.md), [Flow regulator](../../items/power/flow_regulator.md), [Hydraulic unit](../../items/power/hydraulic_unit.md) |

## What it is good for

- From a belt on the ground to one on a platform
- Loading a wagon

## Limits

The shut valve holds it, not the pump: it stays up without current. Down it goes by its weight through a flow regulator, never faster than that. A load it cannot lift stays at the bottom and is reported.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Its own weight, kN | 3 | 1 to 15 |
| Down with, l/min | 6 | 4 to 15 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 50
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P TANK 140 bar
valve V P TANK A0 B0 shut
flow DOWN A A0 6 l/min
cylinder CYL A TANK 50 28 800 mm
load CYL 3 kN
lift L CYL LOW HIGH 20
unit PLC plc
in BOTTOM 1.1
in TOP 1.2
in LOADED 1.3
key GO "Up"
out PUMP 2.1
out UP 2.2
out DOWN 2.3
sequence MOVE if GO & BOTTOM & LOADED reset if ACK
step RISE do PUMP, UP then EMPTY when TOP fail after 15s
step EMPTY then SINK when !LOADED
step SINK do DOWN then end when BOTTOM fail after 60s
alarm HEAVY if MOVE.fault "It does not get up or down"
wire H.CYL.HOME PLC.BOTTOM
wire H.CYL.END PLC.TOP
wire H.L.PART PLC.LOADED
wire PLC.PUMP H.PUMP
wire PLC.UP H.V.A
wire PLC.DOWN H.V.B

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Up, off and down**
  `LOW=steel_plate*5 wait=2 GO^ wait=12 HIGH?steel_plate*5 LOW?0 wait=30 H.CYL.HOME?1`
- **It waits until it is empty**
  `LOW=steel_plate*5 HIGH.room=3 wait=2 GO^ wait=20 HIGH?3 H.CYL.END?1 HIGH.room=40 wait=30 HIGH?5 H.CYL.HOME?1`
- **The current fails on the way**
  `LOW=steel_plate wait=2 GO^ wait=2 PLC.power=0 wait=1 H.CYL.MMS?0~1 H.CYL.MM?>50`
- **Too heavy**
  `H.CYL.LOAD=40 LOW=steel_plate wait=2 GO^ wait=18 H.CYL.HOME?1 HEAVY?1 HIGH?0`
- **Slowly down**
  `LOW=steel_plate wait=2 GO^ wait=9 H.CYL.MMS?<0 H.CYL.MMS?>-60`

[All plans](README.md)
