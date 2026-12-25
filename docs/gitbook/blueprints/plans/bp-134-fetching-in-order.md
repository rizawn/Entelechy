# BP-134 Fetching in order

Fetches ordered plates from the racks to the exit, as many trips as it takes, and never sends the crane where nothing lies.

| | |
|---|---|
| Identifier | `BP-134` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Stacker crane](../../items/electronics/stacker_crane.md), [Storage rack](../../items/logistics/storage_rack.md), [Crane rail](../../items/logistics/crane_rail.md) |

## What it is good for

- Racks that feed a line

## Limits

One kind here. An order that is larger than the stock brings what there is and then waits, and SHORT says so.

## The plan

With its usual settings:

```
unit CLERK plc 1
node CRANE 8
item IRON iron_plate
set AMOUNT 1..200 = 20 "Plates"
key ORDER "Fetch them"
keep num OPEN
keep num JOB
bit SENT
bit OVER
OPEN = OPEN + AMOUNT if rise(ORDER)
CRANE.N_OF = IRON
OVER = SENT & valid(CRANE) & CRANE.N_DONE == JOB
OPEN = max(OPEN - CRANE.N_MOVED, 0) if OVER
SENT reset if OVER
REST on 500ms if !SENT & valid(CRANE)
num NEXT
NEXT = 0
NEXT = CRANE.N_WHERE if REST & OPEN > 0
JOB = CRANE.N_DONE + 1 if NEXT > 0
CRANE.N_FROM = NEXT_KEEP
num NEXT_KEEP
NEXT_KEEP = NEXT if NEXT > 0
CRANE.N_TO = 1
num MANY
MANY = min(OPEN, 40) if NEXT > 0
CRANE.N_MANY = MANY
SENT set if NEXT > 0
READY on 600ms if SENT
num TELL
TELL = JOB if READY
CRANE.N_JOB = TELL
show OPEN "Still to fetch"
alarm SHORT if REST & OPEN > 0 & CRANE.N_WHERE == 0 "There is not enough in the racks"
alarm BROKEN if CRANE.FAULT "The crane reports a fault"
unit EXIT store 200
unit CRANE crane 8 12 1=EXIT

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Two trips**
  `CRANE.4=iron_plate*50 CRANE.5=copper_plate*50 wait=2 AMOUNT=60 ORDER^ wait=60 EXIT?iron_plate*50 OPEN?10 SHORT?1 CRANE.5?copper_plate*50`
- **Just enough**
  `CRANE.8=iron_plate*50 wait=2 AMOUNT=20 ORDER^ wait=40 EXIT?iron_plate*20 CRANE.8?iron_plate*30 OPEN?0 SHORT?0`
- **Cut off on the way**
  `CRANE.8=iron_plate*50 wait=2 AMOUNT=20 ORDER^ wait=4 CRANE.net=0 wait=20 CRANE.net=1 wait=20 EXIT?iron_plate*20 OPEN?0 CRANE.8?iron_plate*30`
- **Saved on the way**
  `CRANE.8=iron_plate*50 wait=2 AMOUNT=20 ORDER^ wait=6 save wait=30 EXIT?iron_plate*20 CRANE.8?iron_plate*30`

[All plans](README.md)
