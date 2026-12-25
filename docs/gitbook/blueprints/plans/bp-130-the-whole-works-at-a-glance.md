# BP-130 The whole works at a glance

Three places, one line each: runs, stands, broken, or nobody knows. A place that is silent is never shown as well.

| | |
|---|---|
| Identifier | `BP-130` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Control station](../../items/electronics/control_station.md), [Wall display](../../items/electronics/wall_display.md), [Controller processor](../../items/electronics/plc_cpu.md), [Data hub](../../items/electronics/data_hub.md) |

## What it is good for

- The large picture on the wall

## Limits

Each place says N_STATE by itself: 1 runs, 2 stands, 3 broken. More places are more lines of the same.

## The plan

With its usual settings:

```
unit ROOM plc 1
node MINE 2
node MILL 3
node POWER 4
list STATES 3
num S1
num S2
num S3
num RUNNING
num UNKNOWN
STATES[1] = MINE.N_STATE if valid(MINE)
STATES[2] = MILL.N_STATE if valid(MILL)
STATES[3] = POWER.N_STATE if valid(POWER)
STATES[1] = 9 if !valid(MINE)
STATES[2] = 9 if !valid(MILL)
STATES[3] = 9 if !valid(POWER)
S1 = STATES[1]
S2 = STATES[2]
S3 = STATES[3]
RUNNING = count(STATES, 1)
UNKNOWN = count(STATES, 9)
page "The works: 1 runs, 2 stands, 3 broken, 9 unknown"
show S1 "Mine"
show S2 "Mill"
show S3 "Power house"
show RUNNING "Places at work"
alarm OFFLINE if UNKNOWN > 0 "A place does not answer"
alarm BROKEN if count(STATES, 3) > 0 "A place reports a fault"
unit MINE plc 2
switch WORKS "Works"
switch BREAKS "Broken"
num N_STATE
N_STATE = 2
N_STATE = 1 if WORKS
N_STATE = 3 if BREAKS
unit MILL plc 3
switch WORKS "Works"
switch BREAKS "Broken"
num N_STATE
N_STATE = 2
N_STATE = 1 if WORKS
N_STATE = 3 if BREAKS
unit POWER plc 4
switch WORKS "Works"
switch BREAKS "Broken"
num N_STATE
N_STATE = 2
N_STATE = 1 if WORKS
N_STATE = 3 if BREAKS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **All at work**
  `MINE.WORKS=1 MILL.WORKS=1 POWER.WORKS=1 wait=2 RUNNING?3 UNKNOWN?0 OFFLINE?0`
- **One is broken**
  `MINE.WORKS=1 MILL.BREAKS=1 wait=2 S2?3 BROKEN?1 RUNNING?1`
- **Silent is not well**
  `MINE.WORKS=1 MILL.WORKS=1 wait=2 MINE.net=0 wait=3 S1?9 OFFLINE?1 RUNNING?1 MINE.net=1 wait=2 S1?1 OFFLINE?0`

[All plans](README.md)
