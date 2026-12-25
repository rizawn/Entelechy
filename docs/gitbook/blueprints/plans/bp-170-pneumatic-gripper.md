# BP-170 Pneumatic gripper

Picks one piece at a time, and knows at every moment whose it is, also when the air fails.

| | |
|---|---|
| Identifier | `BP-170` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Air pick unit](../../items/power/air_gripper.md), [Air valve](../../items/power/air_valve.md), [Pressure transmitter](../../items/power/pressure_transmitter.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- From a belt into a fixture

## Limits

The jaws hold as long as their line has pressure. A check valve and a small vessel keep them shut for a while when the supply fails; the program then brings the piece back to where it came from instead of letting it fall.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor C AIR P 250 l/min 7 bar 2.2 kW
vessel T P 50 l
gauge G P
check CV P PG 200 l/min
vessel KEEP PG 5 l
valve V P AIR A B spring
valve3 J PG AIR GRIP
cylinder ARM A B 32 12 900 mm
spring ARM 0.1 N/mm
jaws HAND GRIP ARM FROM TO 4 bar
unit PLC plc
in BAR 1.1 analog
in BACK 1.2
in THERE 1.3
in HOLDS 1.4
switch ON "On"
out AIR_ON 2.1
out GO 2.2
out SHUT 2.3
bit CARRY
AIR_ON = ON
ENOUGH on 1s if BAR > 55%
CARRY set if ON & BACK & HOLDS & ENOUGH
CARRY reset if REST | !ENOUGH
bit OPEN
OPEN set if THERE & CARRY
OPEN reset if BACK
REST on 0.5s if OPEN & !HOLDS
SHUT = ON & (BACK & ENOUGH | HOLDS) & !OPEN
GO = CARRY
alarm NO_AIR if ON & !ENOUGH & BAR < 40% "There is not enough air"
wire A.G PLC.BAR
wire A.ARM.HOME PLC.BACK
wire A.ARM.END PLC.THERE
wire A.HAND.HELD PLC.HOLDS
wire PLC.AIR_ON A.C
wire PLC.GO A.V.A
wire PLC.SHUT A.J.A

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Three pieces**
  `FROM=copper_plate*3 ON=1 A.T.BAR=6 wait=30 TO?copper_plate*3 FROM?0 A.FELL?0`
- **Without air nothing is held**
  `FROM=copper_plate*3 wait=5 FROM?3 A.HAND.HELD?0`
- **The air fails with a piece in the jaws**
  `FROM=copper_plate ON=1 A.T.BAR=6 A.KEEP.BAR=6 wait=0.8 A.HAND.HELD?1 A.T.BAR=0 wait=5 TO?0 A.FELL?0 A.HAND.HELD?1 A.ARM.HOME?1`
- **Their own line loses its air on the way: the piece falls and is counted**
  `FROM=copper_plate ON=1 A.T.BAR=6 A.KEEP.BAR=6 wait=1 A.KEEP.BAR=0 wait=1 A.FELL?1 TO?0 FROM?0`

[All plans](README.md)
