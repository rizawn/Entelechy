# BP-140 Only one in the crossing

Two vehicles, one narrow lane both ways. Who has it goes through; the other waits outside, and the lane is given back when it is empty.

| | |
|---|---|
| Identifier | `BP-140` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Vehicle control](../../items/electronics/agv_control.md), [Vehicle stop](../../items/logistics/agv_stop.md), [Guided vehicle](../../items/materials/guided_vehicle.md) |

## What it is good for

- Narrow lanes
- Crossings

## Limits

The lane is given to one vehicle and held until that one reports from the far side. A vehicle that goes flat inside keeps it: that is an alarm, not a reason to send the other.

## The plan

With its usual settings:

```
unit GUARD plc 1
node AGV 9
key SWAP "Change sides"
num OWNER
num NO1
num NO2
num CMD1
num CMD2
num DONE_
bit WANT1
bit WANT2
WANT1 set if rise(SWAP)
WANT2 set if rise(SWAP)
WAITED on 700ms if !WAITED
OWNER = 1 if OWNER == 0 & WANT1 & valid(AGV) & AGV.N_AT1 == 1
NO1 = AGV.N_DONE1 + 1 if OWNER == 1 & WANT1 & NO1 == CMD1 & WAITED
WANT1 reset if OWNER == 1 & NO1 != CMD1
OUT1 = OWNER == 1 & valid(AGV) & AGV.N_DONE1 == NO1 & CMD1 == NO1 & !WANT1 & AGV.N_AT1 == 3
bit OUT1
OWNER = 0 if OUT1
OWNER = 2 if OWNER == 0 & WANT2 & !WANT1 & valid(AGV) & AGV.N_AT1 != 2 & AGV.N_AT1 != 0
NO2 = AGV.N_DONE2 + 1 if OWNER == 2 & WANT2 & NO2 == CMD2 & WAITED
WANT2 reset if OWNER == 2 & NO2 != CMD2
OUT2 = OWNER == 2 & valid(AGV) & AGV.N_DONE2 == NO2 & CMD2 == NO2 & !WANT2 & AGV.N_AT2 == 1
bit OUT2
OWNER = 0 if OUT2
DONE_ = DONE_ + 1 if OUT1 | OUT2
SOON1 on 600ms if CMD1 != NO1
SOON2 on 600ms if CMD2 != NO2
CMD1 = NO1 if SOON1
CMD2 = NO2 if SOON2
AGV.N_GO1 = 3
AGV.N_GO2 = 1
AGV.N_CMD1 = CMD1
AGV.N_CMD2 = CMD2
show OWNER "Who has the lane"
show DONE_ "Times through"
LONG on 60s if OWNER != 0
alarm HELD if LONG | AGV.N_FAULT1 == 3 | AGV.N_FAULT2 == 3 "The lane does not get free"
unit AGV fleet 9 2 1-2:8 1-3:8

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **One after the other**
  `wait=1 SWAP^ wait=4 OWNER?1 CMD2?0 wait=8 DONE_?1 OWNER?2 AGV.N_AT1?3 AGV.N_FAULT2?0`
- **Flat inside**
  `wait=1 AGV.batt1=0.05% SWAP^ wait=30 HELD?1 OWNER?1 CMD2?0`

[All plans](README.md)
