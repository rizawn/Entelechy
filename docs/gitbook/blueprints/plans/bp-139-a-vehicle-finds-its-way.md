# BP-139 A vehicle finds its way

Drives a vehicle from stop to stop to wherever it is wanted, with a table of ways, and goes round when a lane is shut.

| | |
|---|---|
| Identifier | `BP-139` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Vehicle control](../../items/electronics/agv_control.md), [Vehicle lane](../../items/logistics/agv_lane.md), [Vehicle stop](../../items/logistics/agv_stop.md), [Guided vehicle](../../items/materials/guided_vehicle.md) |

## What it is good for

- Under every other plan with vehicles in it

## Limits

The table is for a ring of four stops: 1 to 2 to 3 to 4 and back to 1. For other lanes write another table.

## The plan

With its usual settings:

```
unit ROUTE plc 1
node AGV 9
set TARGET 1..4 = 1 "Where to"
num STEP
num GO
num NO
num CMD
num FAILS
bit OVER
bit THERE
bit OTHER_WAY
WAITED on 700ms if !WAITED
OVER = valid(AGV) & AGV.N_DONE1 == NO & CMD == NO & WAITED
THERE = valid(AGV) & AGV.N_AT1 == TARGET
OTHER_WAY = !OTHER_WAY if OVER & STEP == 1 & AGV.N_FAULT1 == 1
FAILS = FAILS + 1 if OVER & STEP == 1 & AGV.N_FAULT1 == 1
FAILS = 0 if THERE
STEP = 0 if OVER
GO = AGV.N_AT1 mod 4 + 1 if STEP == 0 & WAITED & !THERE & !OTHER_WAY & AGV.N_AT1 > 0
GO = (AGV.N_AT1 + 2) mod 4 + 1 if STEP == 0 & WAITED & !THERE & OTHER_WAY & AGV.N_AT1 > 0
NO = AGV.N_DONE1 + 1 if STEP == 0 & WAITED & !THERE & AGV.N_AT1 > 0 & FAILS < 6
STEP = 1 if STEP == 0 & NO != CMD
SOON on 600ms if CMD != NO
CMD = NO if SOON
AGV.N_GO1 = GO
AGV.N_DO1 = 0
AGV.N_CMD1 = CMD
lamp THERE "It is there"
show AGV.N_AT1 "At stop"
alarm NO_WAY if FAILS >= 6 "No way leads there"
alarm FLAT if AGV.N_FAULT1 == 3 "Its battery is empty"
unit AGV fleet 9 1 1-2 2-3 3-4 4-1

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Round to the third**
  `wait=1 TARGET=3 wait=20 THERE?1 AGV.N_AT1?3`
- **A lane is shut**
  `wait=1 AGV.block=2-3 TARGET=3 wait=45 THERE?1 AGV.N_AT1?3`
- **Silence is not arrival**
  `wait=1 AGV.net=0 wait=3 TARGET=3 wait=15 THERE?0 AGV.net=1 wait=25 THERE?1`

[All plans](README.md)
