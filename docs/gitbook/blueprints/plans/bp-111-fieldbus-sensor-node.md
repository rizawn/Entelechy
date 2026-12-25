# BP-111 Fieldbus sensor node

Reads a tank at the other end of a data cable, and knows a reading from a silence.

| | |
|---|---|
| Identifier | `BP-111` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Fieldbus node](../../items/electronics/bus_node.md), [Data cable](../../items/electronics/data_cable.md), [Level sensor](../../items/electronics/level_sensor.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- A sensor too far away for a signal wire
- The first node of a new line

## Limits

The last good reading stays when the node or its wire is gone, and GOOD says so. A reading is about half a second old, more on a full cable.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Level that is too low | 200 | 50 to 650 |

## The plan

With its usual settings:

```
unit HEAD plc 1
node IO 7
num LEVEL
bit GOOD
GOOD = valid(IO) & IO.OK1
LEVEL = IO.N_IN1 if GOOD
SILENT on 3s if !GOOD
show LEVEL "Tank"
lamp GOOD "The reading is fresh"
alarm NO_READING if SILENT "No reading from the tank"
alarm LOW if GOOD & LEVEL < 200 "The tank is nearly empty"
unit IO bus 7

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A reading**
  `IO.IN1=70% wait=2 LEVEL?700 GOOD?1 LOW?0 IO.IN1=4% wait=1 LEVEL?40 LOW?1`
- **A cut wire is no empty tank**
  `IO.IN1=70% wait=2 IO.IN1=~ wait=5 GOOD?0 LEVEL?700 LOW?0 NO_READING?1`
- **The node is gone**
  `IO.IN1=70% wait=2 IO.net=0 wait=6 GOOD?0 LEVEL?700 NO_READING?1 IO.net=1 wait=2 GOOD?1 NO_READING?0`

[All plans](README.md)
