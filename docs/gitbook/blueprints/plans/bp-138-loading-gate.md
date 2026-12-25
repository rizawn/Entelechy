# BP-138 Loading gate

A vehicle leaves the racks only with a full load and only when it is told that the other end has room.

| | |
|---|---|
| Identifier | `BP-138` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Stacker crane](../../items/electronics/stacker_crane.md), [Vehicle control](../../items/electronics/agv_control.md), [Vehicle stop](../../items/logistics/agv_stop.md) |

## What it is good for

- Between the warehouse and a building site

## Limits

One vehicle, one kind. It waits as long as it must; nothing is set down beside the way.

## The plan

With its usual settings:

```
unit GATE plc 1
node AGV 9
node SITE 5
set LOT 1..40 = 20 "Pieces in a load"
switch GOES "Deliver"
keep num TRIPS
num STEP
num WAS
num CMD
num NO
num GO
num DO
WAITED on 700ms if STEP == WAS & !WAITED
WAS = STEP
OVER = valid(AGV) & AGV.N_DONE1 == NO & WAITED
bit OVER
STEP = 1 if WAS == 0 & WAITED & GOES & valid(AGV)
STEP = 3 if WAS == 2 & OVER & AGV.N_LOAD1 >= LOT & valid(SITE) & SITE.N_FREE >= LOT
STEP = 1 if WAS == 2 & OVER & AGV.N_LOAD1 < LOT
STEP = 5 if WAS == 4 & OVER & AGV.N_LOAD1 == 0
STEP = 3 if WAS == 4 & OVER & AGV.N_LOAD1 > 0
TRIPS = TRIPS + 1 if WAS == 4 & STEP == 5
STEP = 0 if WAS == 6 & OVER
GO = 1 if STEP == 1 | STEP == 5
GO = 2 if STEP == 3
DO = 1 if STEP == 1
DO = 2 if STEP == 3
DO = 0 if STEP == 5
NO = AGV.N_DONE1 + 1 if STEP == 1 | STEP == 3 | STEP == 5
STEP = STEP + 1 if STEP == 1 | STEP == 3 | STEP == 5
AGV.N_GO1 = GO
AGV.N_DO1 = DO
AGV.N_MANY1 = LOT
SOON on 600ms if CMD != NO
CMD = NO if SOON
AGV.N_CMD1 = CMD
show TRIPS "Loads delivered"
alarm NO_ROOM if WAS == 2 & AGV.N_LOAD1 >= LOT & valid(SITE) & SITE.N_FREE < LOT "The other end has no room"
alarm STUCK if AGV.N_FAULT1 == 2 | AGV.N_FAULT1 == 3 "The vehicle does not get on"
unit RACKS store 200
unit YARD store 60
unit SITE plc 5
set N_FREE 0..200 = 40 "Room"
bit X
X = N_FREE > 0
unit AGV fleet 9 1 1-2:6 1=RACKS 2=YARD

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A full load**
  `RACKS=iron_plate*50 wait=1 GOES=1 wait=40 YARD?iron_plate*20 TRIPS?1`
- **No room**
  `RACKS=iron_plate*50 SITE.N_FREE=5 wait=1 GOES=1 wait=30 YARD?0 AGV.deck1?iron_plate*20 NO_ROOM?1 SITE.N_FREE=40 wait=30 YARD?iron_plate*20`
- **Not enough yet**
  `RACKS=iron_plate*8 wait=1 GOES=1 wait=30 YARD?0 AGV.deck1?iron_plate*8 RACKS=iron_plate*50 wait=30 YARD?iron_plate*20`

[All plans](README.md)
