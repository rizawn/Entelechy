# BP-148 Current for two sites

One line feeds two sites. When there is too little, the less important one lets go of its load by itself, and comes back slowly.

| | |
|---|---|
| Identifier | `BP-148` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Fieldbus node](../../items/electronics/bus_node.md), [Contactor](../../items/electrical/contactor.md), [Battery rack](../../items/electrical/battery_rack.md) |

## What it is good for

- Two works on one power house

## Limits

Each site opens its own contactor. A site that hears nothing keeps only what must run.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Reading of the line that is too low | 440 | 300 to 480 |
| Reading that is enough again | 470 | 460 to 600 |
| Seconds before a load comes back | 5 | 2 to 60 |

## The plan

With its usual settings:

```
unit GRID plc 1
node LINE 7
node MINE 2
node TOWN 3
num N_LEVEL
bit BAD
bit FINE
BAD = valid(LINE) & LINE.OK1 & LINE.N_IN1 < 440
FINE = valid(LINE) & LINE.OK1 & LINE.N_IN1 > 470
DOWN on 1s if BAD & !DOWN
UP on 5s if FINE & !UP
N_LEVEL = min(N_LEVEL + 1, 2) if DOWN
N_LEVEL = max(N_LEVEL - 1, 0) if UP
N_LEVEL = 2 if !valid(LINE)
MINE.N_CUT = N_LEVEL
TOWN.N_CUT = N_LEVEL
show N_LEVEL "Loads that are off"
alarm SHORT if N_LEVEL > 0 "There is not enough current"
unit LINE bus 7
unit MINE plc 2
node GRID 1
num N_CUT
out LOAD 1.1
out MUST 1.2
MUST = SECOND | !SECOND
LOAD = valid(GRID) & N_CUT < 1
lamp LOAD "The drills may run"
unit TOWN plc 3
node GRID 1
num N_CUT
out LOAD 1.1
out MUST 1.2
MUST = SECOND | !SECOND
LOAD = valid(GRID) & N_CUT < 2
lamp LOAD "The lights are on"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Enough**
  `LINE.IN1=48% wait=5 wait=5 wait=5 wait=3 MINE.LOAD?1 TOWN.LOAD?1`
- **Too little**
  `LINE.IN1=48% wait=5 wait=5 wait=5 wait=3 LINE.IN1=20% wait=1.5 MINE.LOAD?0 TOWN.LOAD?1 wait=3 TOWN.LOAD?0 MINE.MUST?1`
- **Cut off**
  `LINE.IN1=48% wait=5 wait=5 wait=5 wait=3 TOWN.net=0 wait=4 TOWN.LOAD?0 TOWN.MUST?1 MINE.LOAD?1`

[All plans](README.md)
