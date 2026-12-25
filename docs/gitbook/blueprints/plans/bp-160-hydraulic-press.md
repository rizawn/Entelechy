# BP-160 Hydraulic press

Down with both keys held, through the piece, up again: a press that makes nothing when it is too weak.

| | |
|---|---|
| Identifier | `BP-160` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Hydraulic press](../../items/manufacturing/hydraulic_press.md), [Directional valve](../../items/power/oil_valve.md), [Relief manifold](../../items/power/relief_manifold.md), [Hydraulic unit](../../items/power/hydraulic_unit.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Panels, shells, bearings on their shafts

## Limits

It needs both keys within half a second, and goes up when one is let go. The piece is made only when the ram has gone all the way; when the pressure is too low it stops on the piece, says so and goes up, and the piece stays as it was.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pressure, bar | 160 | 100 to 190 |
| Longest stroke, seconds | 20 | 15 to 90 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit H oil 60
pump PUMP TANK P 20 l/min 200 bar 7.5 kW
relief RV P TANK 160 bar
valve V P TANK A B idle
cylinder RAM A B 125 70 400 mm
wall RAM 330 mm
press TABLE RAM IN OUT pressed_panel
unit PLC plc
in LEFT 1.1
in RIGHT 1.2
in TOP 1.3
in MADE 1.4
in PIECE 1.5
out DOWN 2.1
out UP 2.2
out PUMP 2.3
bit WEAK
num MADE_N
PUMP = GO | UP
ONE pulse 0.5s if LEFT & !RIGHT
TWO pulse 0.5s if RIGHT & !LEFT
bit GO
GO set if rise(LEFT & RIGHT) & (ONE | TWO | rise(LEFT) & rise(RIGHT)) & TOP & PIECE & !WEAK
GO reset if !LEFT | !RIGHT | DONE | SLOW
bit DONE
DONE set if MADE
DONE reset if TOP & !LEFT & !RIGHT
SLOW on 20s if DOWN
WEAK set if SLOW
WEAK reset if ACK
DOWN = GO & !DONE
UP = !DOWN & !TOP
MADE_N = MADE_N + 1 if rise(MADE)
alarm TOO_WEAK if WEAK "It does not get through the piece"
show MADE_N "Pieces"
wire H.RAM.HOME PLC.TOP
wire H.TABLE.DONE PLC.MADE
wire H.TABLE.PART PLC.PIECE
wire PLC.DOWN H.V.A
wire PLC.UP H.V.B
wire PLC.PUMP H.PUMP

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A panel**
  `IN=steel_sheet*2 wait=1 LEFT=1 RIGHT=1 wait=20 LEFT=0 RIGHT=0 wait=16 OUT?pressed_panel*1 IN?0 H.TABLE.PART?1 H.RAM.HOME?1`
- **One hand is not enough**
  `IN=steel_sheet wait=1 LEFT=1 wait=1 RIGHT=1 wait=3 H.RAM.MM?<2 OUT?0`
- **A hand let go**
  `IN=steel_sheet wait=1 LEFT=1 RIGHT=1 wait=2 LEFT=0 wait=6 H.RAM.HOME?1 OUT?0`
- **Too weak: nothing is made**
  `H.RV.SET=20 IN=steel_sheet wait=1 LEFT=1 RIGHT=1 wait=35 OUT?0 WEAK?1 TOO_WEAK?1`
- **Nothing under it**
  `wait=1 LEFT=1 RIGHT=1 wait=3 H.RAM.MM?<2`

[All plans](README.md)
