# BP-142 Battery first

Sends a vehicle to its charger in time and lets it go again only when it is well filled. Work waits.

| | |
|---|---|
| Identifier | `BP-142` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Vehicle control](../../items/electronics/agv_control.md), [Vehicle charger](../../items/electronics/agv_charger.md), [Guided vehicle](../../items/materials/guided_vehicle.md) |

## What it is good for

- Every vehicle that works all night

## Limits

LOW must leave enough to reach the charger: the plan cannot measure that way, you can.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Battery that sends it to the charger | 300 | 150 to 600 |
| Battery that lets it go | 800 | 700 to 980 |

## The plan

With its usual settings:

```
unit CARE plc 1
node AGV 9
switch WORK "There is work"
bit CHARGES
num GO
num NO
num CMD
num TRIPS
bit REST
WAITED on 700ms if !WAITED
REST = valid(AGV) & AGV.N_DONE1 == NO & CMD == NO & WAITED
CHARGES set if valid(AGV) & AGV.N_BATT1 < 300
CHARGES reset if valid(AGV) & AGV.N_BATT1 >= 800
GO = 0
GO = 2 if REST & WORK & !CHARGES & AGV.N_AT1 == 1
GO = 1 if REST & AGV.N_AT1 == 2
GO = 0 if REST & AGV.N_AT1 == 2 & !CHARGES & !WORK
TRIPS = TRIPS + 1 if GO == 2
num TARGET
TARGET = GO if GO > 0
NO = AGV.N_DONE1 + 1 if GO > 0
SOON on 600ms if CMD != NO
CMD = NO if SOON
AGV.N_GO1 = TARGET
AGV.N_CMD1 = CMD
lamp CHARGES "It charges, work waits"
show AGV.N_BATT1 "Battery"
show TRIPS "Trips"
alarm FLAT if AGV.N_FAULT1 == 3 "It ran flat on the way"
unit AGV fleet 9 1 1-2:5 1=CHARGE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Work**
  `AGV.batt1=90% wait=1 WORK=1 wait=30 TRIPS?>1 CHARGES?0`
- **To the charger**
  `AGV.batt1=10% wait=1 WORK=1 wait=5 CHARGES?1 TRIPS?0 AGV.N_AT1?1 wait=60 CHARGES?1 AGV.batt1=99% wait=10 CHARGES?0 TRIPS?>0`
- **It really charges**
  `AGV.batt1=10% wait=60 AGV.N_BATT1?>400`

[All plans](README.md)
