# BP-121 Collector of readings

One table for the whole works: each reading with its unit, how old it is, and whether it can be believed.

| | |
|---|---|
| Identifier | `BP-121` |
| Kind | Networks and control rooms: Program of a controller |
| Required research | Stage 52, One cable for all |
| Works with | [Control station](../../items/electronics/control_station.md), [Data cable](../../items/electronics/data_cable.md), [Fieldbus node](../../items/electronics/bus_node.md) |

## What it is good for

- The heart of a control room

## Limits

Four readings of four places here. A reading that is not fresh keeps its last value and counts its age in seconds.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds until a reading is old | 5 | 2 to 60 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
node TANK 2
node BOILER 3
node GRID 4
node MILL 5
list VALUES 4
list AGE 4
num OLD
num WORST
VALUES[1] = TANK.N_LEVEL if valid(TANK)
VALUES[2] = BOILER.N_PRESSURE if valid(BOILER)
VALUES[3] = GRID.N_WATTS if valid(GRID)
VALUES[4] = MILL.N_MADE if valid(MILL)
AGE[1] = AGE[1] + 1 if rise(SECOND) & !valid(TANK)
AGE[2] = AGE[2] + 1 if rise(SECOND) & !valid(BOILER)
AGE[3] = AGE[3] + 1 if rise(SECOND) & !valid(GRID)
AGE[4] = AGE[4] + 1 if rise(SECOND) & !valid(MILL)
AGE[1] = 0 if valid(TANK)
AGE[2] = 0 if valid(BOILER)
AGE[3] = 0 if valid(GRID)
AGE[4] = 0 if valid(MILL)
WORST = most(AGE)
OLD = 0
OLD = OLD + 1 if AGE[1] >= 5
OLD = OLD + 1 if AGE[2] >= 5
OLD = OLD + 1 if AGE[3] >= 5
OLD = OLD + 1 if AGE[4] >= 5
num LEVEL
num PRESSURE
num WATTS
num MADE
LEVEL = VALUES[1]
PRESSURE = VALUES[2]
WATTS = VALUES[3]
MADE = VALUES[4]
page "Readings"
show LEVEL "Tank" in "0/00"
show PRESSURE "Boiler" in "kPa"
show WATTS "Grid" in "W"
show MADE "Mill" in "pieces"
show OLD "Readings that are old"
alarm SOME_OLD if OLD > 0 "Not every reading is fresh"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **All fresh**
  `TANK.N_LEVEL=700 BOILER.N_PRESSURE=400 GRID.N_WATTS=2300 MILL.N_MADE=12 LEVEL?700 WATTS?2300 OLD?0`
- **One goes silent**
  `TANK.N_LEVEL=700 TANK=~ TANK.N_LEVEL=0 wait=5 wait=2 LEVEL?700 OLD?1 SOME_OLD?1 WORST?>4`
- **Back again**
  `TANK.N_LEVEL=700 TANK=~ wait=5 wait=2 TANK=1 OLD?0 WORST?0`

[All plans](README.md)
