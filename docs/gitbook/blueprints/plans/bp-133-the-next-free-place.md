# BP-133 The next free place

Finds the place for what has come: beside its own kind where there is room, else the first empty one.

| | |
|---|---|
| Identifier | `BP-133` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Stacker crane](../../items/electronics/stacker_crane.md), [Storage rack](../../items/logistics/storage_rack.md) |

## What it is good for

- In front of every program that puts things away

## Limits

Empty means empty now. With two who ask at once use the promises of BP-132 as well.

## The plan

With its usual settings:

```
unit CLERK plc 1
node CRANE 8
item IRON iron_plate
num PLACE
num ROOM
bit FULL
CRANE.N_OF = IRON
CRANE.N_LOOK = CRANE.N_WHERE
ROOM = 0
ROOM = CRANE.N_ROOM if valid(CRANE) & CRANE.N_WHERE > 0 & CRANE.N_ITEM == IRON
PLACE = 0
PLACE = CRANE.N_FREE if valid(CRANE)
PLACE = CRANE.N_WHERE if ROOM > 0
FULL = valid(CRANE) & PLACE == 0
show PLACE "Put it at"
show CRANE.N_HAS "There already"
alarm NO_ROOM if FULL "No place is free"
alarm BLIND if !valid(CRANE) "The crane does not answer"
unit CRANE crane 8 3

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The first empty one**
  `CRANE.1=copper_plate*5 wait=2 PLACE?2`
- **Beside its kind**
  `CRANE.1=copper_plate*5 CRANE.3=iron_plate*5 wait=2 PLACE?3`
- **Its place is full**
  `CRANE.1=iron_plate*100 CRANE.2=copper_plate*5 wait=2 PLACE?3`
- **No room at all**
  `CRANE.1=copper_plate*5 CRANE.2=copper_plate*5 CRANE.3=copper_plate*5 wait=2 PLACE?0 FULL?1`
- **Silent**
  `CRANE.1=copper_plate*5 wait=2 CRANE.net=0 wait=3 PLACE?0 FULL?0 BLIND?1`

[All plans](README.md)
