# BP-173 Pneumatic assembly fixture

Holds the parts, lets a machine put them together, and opens when it is done.

| | |
|---|---|
| Identifier | `BP-173` |
| Kind | Hydraulics and air: Circuit of oil or air |
| Required research | Stage 57, Oil under pressure |
| Works with | [Air clamp](../../items/power/air_clamp.md), [Air valve](../../items/power/air_valve.md), [Assembly station](../../items/manufacturing/assembly_station.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Boards in their housings
- Anything that must not move while it is worked on

## Limits

The machine gets leave only while the clamp is tight, and loses it at once when the air fails. The clamp opens after the last piece.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit A air
compressor C AIR P 250 l/min 7 bar 2.2 kW
vessel T P 50 l
valve V P AIR A B spring
cylinder ARM A B 63 20 60 mm
wall ARM 40 mm
unit JOB machine machine_plate
unit PLC plc
in TIGHT 1.1
in THERE 1.2
in RUNS 1.3
switch ON "On"
out AIR_ON 2.1
out CLOSE 2.2
out WORK 2.3
AIR_ON = ON
REST on 1s if !RUNS & !THERE
CLOSE = ON & !REST
WORK = ON & TIGHT
LATE on 60s if CLOSE & !TIGHT
alarm NO_GRIP if LATE "The clamp does not get tight: is there air?"
wire A.ARM.TIGHT PLC.TIGHT
wire JOB.INPUT PLC.THERE
wire JOB.RUN PLC.RUNS
wire PLC.AIR_ON A.C
wire PLC.CLOSE A.V.A
wire PLC.WORK JOB.ENABLE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Held and done**
  `JOB=steel_plate*2 ON=1 A.T.BAR=6 wait=60 JOB.out?machine_plate*2 wait=3 A.ARM.HOME?1`
- **Not before it is tight**
  `JOB=steel_plate*2 ON=1 wait=1 JOB.out?0 PLC.WORK?0`
- **No air, no work**
  `JOB=steel_plate*2 A.C.SPEED=0 ON=1 wait=62 JOB.out?0 NO_GRIP?1`

[All plans](README.md)
