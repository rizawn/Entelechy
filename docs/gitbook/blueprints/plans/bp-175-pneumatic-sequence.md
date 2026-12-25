# BP-175 Pneumatic sequence

Clamp, press, press back, open: each step waits until the one before has really happened.

| | |
|---|---|
| Identifier | `BP-175` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Air clamp](../../items/power/air_clamp.md), [Air pusher](../../items/power/air_pusher.md), [Air valve](../../items/power/air_valve.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Any row of movements with air

## Limits

It goes by switches at the ends, not by time. When the pressure falls the row stands where it is, with the clamp shut, and goes on when the pressure is back; when a step takes too long it stops and says which.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Longest step, seconds | 8 | 2 to 60 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor C AIR P 250 l/min 7 bar 2.2 kW
vessel T P 50 l
gauge G P
check CV P PC 300 l/min
vessel KEEP PC 5 l
valve V1 PC AIR A1 B1 spring
valve V2 P AIR A2 B2 shut
cylinder CLAMP A1 B1 63 20 60 mm
wall CLAMP 40 mm
cylinder RAM A2 B2 50 20 200 mm
unit PLC plc
in BAR 1.1 analog
in TIGHT 1.2
in OPEN 1.3
in OUT_ 1.4
in HOME 1.5
key GO "Go"
switch ON "On"
out AIR_ON 2.1
out CLOSE 2.2
out PUSH 2.3
out PULL 2.4
bit WANT_OUT
bit WANT_BACK
num DONE
AIR_ON = ON
sequence ROW if GO & BAR > 45% & HOME & OPEN reset if ACK
step GRIP do CLOSE then PRESS when TIGHT fail after 8s
step PRESS do CLOSE, WANT_OUT then RAISE when OUT_ fail after 8s
step RAISE do CLOSE, WANT_BACK then LET when HOME fail after 8s
step LET then end when OPEN fail after 8s
PUSH = WANT_OUT & BAR > 40%
PULL = WANT_BACK & BAR > 40%
DONE = DONE + 1 if fall(CLOSE) & !ROW.fault
show DONE "Rounds"
alarm STANDS if ROW.fault "A step took too long"
alarm WEAK if ON & BAR < 40% "The pressure is too low"
wire A.G PLC.BAR
wire A.CLAMP.TIGHT PLC.TIGHT
wire A.CLAMP.HOME PLC.OPEN
wire A.RAM.END PLC.OUT_
wire A.RAM.HOME PLC.HOME
wire PLC.AIR_ON A.C
wire PLC.CLOSE A.V1.A
wire PLC.PUSH A.V2.A
wire PLC.PULL A.V2.B

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **One round**
  `ON=1 A.T.BAR=6 wait=2 GO^ wait=8 DONE?1 A.RAM.HOME?1 A.CLAMP.HOME?1`
- **Not without pressure**
  `wait=2 GO^ wait=3 DONE?0 A.CLAMP.MM?<2`
- **The ram is stuck**
  `ON=1 A.T.BAR=6 wait=2 A.RAM.LOAD=5 GO^ wait=12 STANDS?1 DONE?0`
- **Three rounds**
  `ON=1 A.T.BAR=6 wait=2 GO^ wait=8 GO^ wait=8 GO^ wait=8 DONE?3`
- **It is saved in the middle**
  `ON=1 A.T.BAR=6 wait=2 GO^ wait=0.5 save wait=1 A.BALANCE?<1`

[All plans](README.md)
