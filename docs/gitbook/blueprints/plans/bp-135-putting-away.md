# BP-135 Putting away

What comes to the entrance is carried to its place in the racks: beside its own kind, or where it is empty. What finds no place stays at the entrance.

| | |
|---|---|
| Identifier | `BP-135` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Stacker crane](../../items/electronics/stacker_crane.md), [Storage rack](../../items/logistics/storage_rack.md), [Crane rail](../../items/logistics/crane_rail.md) |

## What it is good for

- The other half of BP-134

## Limits

The crane takes the first kind that lies at the entrance. If the racks are full it does not start, so nothing is carried about for nothing.

## The plan

With its usual settings:

```
unit CLERK plc 1
node CRANE 8
keep num JOB
bit SENT
num STEP
num KIND
num THERE
num PLACE
keep num STORED
WAITED on 700ms if STEP == WAS & !WAITED
SURE on 1500ms if STEP == 2 & WAS == 2
STEP = 1 if STEP == 0 & valid(CRANE)
CRANE.N_LOOK = LOOK
num LOOK
LOOK = 1 if STEP <= 1
LOOK = CRANE.N_WHERE if STEP == 2
KIND = CRANE.N_ITEM if STEP == 1 & WAITED
THERE = CRANE.N_COUNT if STEP == 1 & WAITED
CRANE.N_OF = KIND
PLACE = 0 if STEP == 2 & WAS == 1
PLACE = CRANE.N_FREE if STEP == 2
PLACE = CRANE.N_WHERE if STEP == 2 & CRANE.N_WHERE > 0 & CRANE.N_LOOK == CRANE.N_WHERE & CRANE.N_ROOM > 0
CRANE.N_FROM = 1
CRANE.N_TO = PLACE
CRANE.N_MANY = 40
num TELL
OVER = STEP == 4 & valid(CRANE) & CRANE.N_DONE == JOB
bit OVER
STORED = STORED + CRANE.N_MOVED if OVER
STEP = 0 if OVER
STEP = 0 if STEP == 1 & WAITED & THERE == 0
num WAS
WAS = STEP
STEP = 2 if WAS == 1 & WAITED & THERE > 0 & KIND != 0
STEP = 3 if WAS == 2 & SURE & PLACE > 0
STEP = 0 if WAS == 2 & SURE & PLACE == 0
JOB = CRANE.N_DONE + 1 if WAS == 3 & WAITED & valid(CRANE)
TELL = JOB if WAS == 3 & WAITED & valid(CRANE)
STEP = 4 if WAS == 3 & WAITED & valid(CRANE)
CRANE.N_JOB = TELL
show STORED "Put away"
NO_PLACE on 5s if THERE > 0 & PLACE == 0
alarm FULL if NO_PLACE "The racks have no place for it"
unit ENTRANCE store 60
unit CRANE crane 8 6 1=ENTRANCE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **To an empty place**
  `ENTRANCE=iron_plate*30 wait=30 ENTRANCE?0 CRANE.2?iron_plate*30 STORED?30`
- **Beside its kind**
  `CRANE.5=iron_plate*10 ENTRANCE=iron_plate*30 wait=30 CRANE.5?iron_plate*40 CRANE.2?0`
- **Two kinds**
  `ENTRANCE=iron_plate*20 wait=20 ENTRANCE=copper_plate*20 wait=25 CRANE.2?iron_plate*20 CRANE.3?copper_plate*20`
- **No place**
  `CRANE.2=stone*5 CRANE.3=stone*5 CRANE.4=stone*5 CRANE.5=stone*5 CRANE.6=stone*5 ENTRANCE=iron_plate*20 wait=15 ENTRANCE?iron_plate*20 FULL?1`

[All plans](README.md)
