# BP-131 Stock book

Counts what lies in the racks place by place and compares it with what the book says. The racks are right, the book is corrected, and the difference is written down.

| | |
|---|---|
| Identifier | `BP-131` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Stacker crane](../../items/electronics/stacker_crane.md), [Storage rack](../../items/logistics/storage_rack.md), [Memory module](../../items/materials/plc_memory.md), [Control station](../../items/electronics/control_station.md) |

## What it is good for

- Once a night, or after somebody took things by hand

## Limits

It reads places, it moves nothing. While it counts it keeps the old sum. A place holds one kind only.

## The plan

With its usual settings:

```
unit BOOK plc 1
node CRANE 8
item IRON iron_plate
key COUNT "Count now"
keep num STOCK
num SUM
num PLACE
num MISSING
num COUNTS
bit BUSY
BUSY set if rise(COUNT) & valid(CRANE)
PLACE = 1 if rise(COUNT) & valid(CRANE)
SUM = 0 if rise(COUNT) & valid(CRANE)
CRANE.N_LOOK = PLACE
SETTLED on 600ms if BUSY & CRANE.N_LOOK == PLACE & !SETTLED
SUM = SUM + CRANE.N_COUNT if SETTLED & CRANE.N_ITEM == IRON
LAST_ONE = PLACE >= CRANE.N_PLACES
bit LAST_ONE
MISSING = STOCK - SUM if SETTLED & LAST_ONE
STOCK = SUM if SETTLED & LAST_ONE
COUNTS = COUNTS + 1 if SETTLED & LAST_ONE
BUSY reset if SETTLED & LAST_ONE | !valid(CRANE)
PLACE = PLACE + 1 if SETTLED & !LAST_ONE
show STOCK "Iron plates in the racks"
show MISSING "Fewer than the book said"
lamp BUSY "Counts"
alarm DIFFERS if MISSING != 0 & COUNTS > 1 "The book and the racks did not agree"
unit CRANE crane 8 6

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Counts**
  `CRANE.2=iron_plate*30 CRANE.5=iron_plate*12 CRANE.3=copper_plate*9 wait=2 COUNT^ wait=12 BUSY?0 STOCK?42`
- **Somebody took some**
  `CRANE.2=iron_plate*30 wait=2 COUNT^ wait=12 STOCK?30 CRANE.2=0 COUNT^ wait=12 STOCK?0 MISSING?30 DIFFERS?1`
- **The crane is silent**
  `CRANE.2=iron_plate*30 wait=2 COUNT^ wait=12 CRANE.net=0 wait=3 COUNT^ wait=5 STOCK?30 BUSY?0`

[All plans](README.md)
