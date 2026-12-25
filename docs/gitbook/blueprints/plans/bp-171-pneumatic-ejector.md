# BP-171 Pneumatic ejector

Shoves a finished piece out of the way, and waits when there is no room for it.

| | |
|---|---|
| Identifier | `BP-171` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Air pusher](../../items/power/air_pusher.md), [Air valve](../../items/power/air_valve.md), [Item reader](../../items/electronics/item_reader.md) |

## What it is good for

- Behind a press or a packing machine

## Limits

When the place behind it is full the rod stops with the piece before it, and after a while it says so. Nothing is pushed into nothing, and the piece is not lost.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor C AIR P 250 l/min 7 bar 2.2 kW
vessel T P 50 l
valve V P AIR A B spring
cylinder ROD A B 40 16 300 mm
push E ROD TABLE BOX
unit PLC plc
in LIES 1.1
in OUT_ 1.2
in HOME 1.3
in JAM 1.4
switch ON "On"
out AIR_ON 2.1
out PUSH 2.2
AIR_ON = ON
READY on 0.3s if LIES & HOME
PUSH = ON & (READY | PUSH) & !OUT_
LATE on 3s if JAM
alarm FULL if LATE "There is no room for the piece"
wire A.E.PART PLC.LIES
wire A.ROD.END PLC.OUT_
wire A.ROD.HOME PLC.HOME
wire A.E.JAM PLC.JAM
wire PLC.AIR_ON A.C
wire PLC.PUSH A.V.A

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Out with them**
  `TABLE=copper_plate*4 ON=1 A.T.BAR=6 wait=20 BOX?copper_plate*4 TABLE?0`
- **No room**
  `BOX.room=2 TABLE=copper_plate*4 ON=1 A.T.BAR=6 wait=20 BOX?2 TABLE?1 A.E.PART?1 FULL?1`
- **Room again**
  `BOX.room=2 TABLE=copper_plate*4 ON=1 A.T.BAR=6 wait=20 BOX=0 wait=5 BOX?>0 FULL?0 wait=10 BOX?2 TABLE?0`
- **No air**
  `TABLE=copper_plate*4 wait=20 BOX?0`

[All plans](README.md)
