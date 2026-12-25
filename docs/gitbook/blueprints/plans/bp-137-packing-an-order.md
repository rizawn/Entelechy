# BP-137 Packing an order

Collects different things for one order at one table, and says it is whole only when all of it lies there.

| | |
|---|---|
| Identifier | `BP-137` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Stacker crane](../../items/electronics/stacker_crane.md), [Storage rack](../../items/logistics/storage_rack.md), [Crane rail](../../items/logistics/crane_rail.md) |

## What it is good for

- Building sites that want bars and plates together

## Limits

Two kinds here. If one is missing the order stays open and SHORT names it; what already lies at the table stays there.

## The plan

With its usual settings:

```
unit CLERK plc 1
node CRANE 8
item IRON iron_plate
item COPPER copper_plate
set N_IRON 0..40 = 10 "Iron plates"
set N_COPPER 0..40 = 10 "Copper plates"
key START "Pack it"
keep list WANT 2
keep list KINDS 2
keep num ROW
keep num JOB
num STEP
num TELL
num FROM
num WAS
num TOLD
bit WHOLE
KINDS[1] = IRON
KINDS[2] = COPPER
WANT[1] = N_IRON if rise(START) & ROW == 0
WANT[2] = N_COPPER if rise(START) & ROW == 0
ROW = 1 if rise(START) & ROW == 0
WHOLE = ROW > 2
WAITED on 700ms if STEP == WAS & !WAITED
WAS = STEP
CRANE.N_OF = KIND
num KIND
KIND = KINDS[ROW] if ROW >= 1 & ROW <= 2
FROM = CRANE.N_WHERE if WAS == 1
CRANE.N_FROM = FROM
CRANE.N_TO = 1
num MANY
MANY = max(min(WANT[ROW], 40), 1) if ROW >= 1 & ROW <= 2
CRANE.N_MANY = MANY
CRANE.N_JOB = TELL
STEP = 1 if WAS == 0 & WAITED & ROW >= 1 & ROW <= 2
STEP = 2 if WAS == 1 & WAITED & FROM > 0 & valid(CRANE)
JOB = CRANE.N_DONE + 1 if WAS == 2 & WAITED & valid(CRANE)
TELL = JOB if WAS == 2 & WAITED & valid(CRANE)
STEP = 3 if WAS == 2 & WAITED & valid(CRANE)
bit OVER
OVER = WAS == 3 & valid(CRANE) & CRANE.N_DONE == JOB
WANT[ROW] = max(WANT[ROW] - CRANE.N_MOVED, 0) if OVER & ROW >= 1 & ROW <= 2
STEP = 0 if OVER
SKIP = ROW >= 1 & ROW <= 2 & STEP == 0
bit SKIP
num LEFT_
LEFT_ = 1
LEFT_ = WANT[ROW] if ROW >= 1 & ROW <= 2
ROW = ROW + 1 if SKIP & LEFT_ == 0
STEP = 0 if LEFT_ == 0
lamp WHOLE "The order is whole"
show ROW "At line"
MISSING on 4s if WAS == 1 & FROM == 0
alarm SHORT if MISSING "One thing of the order is not in the racks"
key TAKEN "It was taken away"
ROW = 0 if TAKEN & WHOLE
unit TABLE store 80
unit CRANE crane 8 9 1=TABLE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Whole**
  `CRANE.4=copper_plate*30 CRANE.7=iron_plate*30 wait=1 START^ wait=60 WHOLE?1 TABLE?iron_plate*10,copper_plate*10 TAKEN^ ROW?0`
- **One is missing**
  `CRANE.7=iron_plate*30 wait=1 START^ wait=50 WHOLE?0 SHORT?1 TABLE?iron_plate*10 CRANE.4=copper_plate*30 wait=30 WHOLE?1`

[All plans](README.md)
