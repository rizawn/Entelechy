# BP-143 Two vehicles, one charger

Gives the charger to the vehicle that needs it most, one at a time, and none while the works has no current to spare.

| | |
|---|---|
| Identifier | `BP-143` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Vehicle charger](../../items/electronics/agv_charger.md), [Vehicle control](../../items/electronics/agv_control.md), [Current sensor](../../items/electronics/current_sensor.md) |

## What it is good for

- More vehicles than chargers

## Limits

The one that charges keeps the place until it is filled. An empty battery is a fault: it has to be carried.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Battery that asks for the charger | 400 | 200 to 700 |
| Battery that is enough | 700 | 500 to 980 |

## The plan

With its usual settings:

```
unit CARE plc 1
node AGV 9
switch SPARE "There is current to spare"
num OWNER
num GO1
num GO2
num NO1
num NO2
num CMD1
num CMD2
WAITED on 700ms if !WAITED
bit R1
bit R2
R1 = valid(AGV) & AGV.N_DONE1 == NO1 & CMD1 == NO1 & WAITED
R2 = valid(AGV) & AGV.N_DONE2 == NO2 & CMD2 == NO2 & WAITED
OWNER = 0 if OWNER == 1 & AGV.N_BATT1 >= 700 & AGV.N_AT1 == 1
OWNER = 0 if OWNER == 2 & AGV.N_BATT2 >= 700 & AGV.N_AT2 == 2
OWNER = 1 if OWNER == 0 & R1 & SPARE & AGV.N_BATT1 < 400 & AGV.N_BATT1 <= AGV.N_BATT2 & AGV.N_AT2 == 2
OWNER = 2 if OWNER == 0 & R2 & SPARE & AGV.N_BATT2 < 400 & AGV.N_AT1 == 1
GO1 = 0
GO1 = 3 if R1 & OWNER == 1 & AGV.N_AT1 == 1 & AGV.N_BATT1 < 700
GO1 = 1 if R1 & AGV.N_AT1 == 3 & AGV.N_BATT1 >= 700
GO2 = 0
GO2 = 3 if R2 & OWNER == 2 & AGV.N_AT2 == 2 & AGV.N_BATT2 < 700
GO2 = 2 if R2 & AGV.N_AT2 == 3 & AGV.N_BATT2 >= 700
num T1
num T2
T1 = GO1 if GO1 > 0
T2 = GO2 if GO2 > 0
NO1 = AGV.N_DONE1 + 1 if GO1 > 0
NO2 = AGV.N_DONE2 + 1 if GO2 > 0
SOON1 on 600ms if CMD1 != NO1
SOON2 on 600ms if CMD2 != NO2
CMD1 = NO1 if SOON1
CMD2 = NO2 if SOON2
AGV.N_GO1 = T1
AGV.N_GO2 = T2
AGV.N_CMD1 = CMD1
AGV.N_CMD2 = CMD2
show OWNER "Who has the charger"
alarm FLAT if AGV.N_FAULT1 == 3 | AGV.N_FAULT2 == 3 "A battery is empty"
unit AGV fleet 9 2 1-3:5 2-3:5 3=CHARGE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The emptier one first**
  `AGV.batt1=20% AGV.batt2=10% wait=1 SPARE=1 wait=10 OWNER?2 AGV.N_AT2?3 AGV.N_AT1?1`
- **Then the other**
  `AGV.batt1=20% AGV.batt2=10% wait=1 SPARE=1 wait=10 AGV.batt2=99% wait=20 OWNER?1 AGV.N_AT2?2 AGV.N_AT1?3`
- **No current to spare**
  `AGV.batt1=20% AGV.batt2=10% wait=10 OWNER?0 AGV.N_AT2?2`

[All plans](README.md)
