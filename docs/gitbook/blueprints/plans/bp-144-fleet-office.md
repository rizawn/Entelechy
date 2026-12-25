# BP-144 Fleet office

Two vehicles and a list of places that want something. Each place gets one vehicle, a free one with enough battery, and none gets two.

| | |
|---|---|
| Identifier | `BP-144` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Vehicle control](../../items/electronics/agv_control.md), [Guided vehicle](../../items/materials/guided_vehicle.md), [Control station](../../items/electronics/control_station.md) |

## What it is good for

- Workshops that call for material

## Limits

It hands out the work; the way is for BP-139. Each vehicle has its own lanes here, so none stands in another's way.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Battery that is enough for a trip | 200 | 100 to 400 |

## The plan

With its usual settings:

```
unit OFFICE plc 1
node AGV 9
key CALL_A "Bring some to A"
key CALL_B "Bring some to B"
keep list CALLS 6
num V1
num V2
num NO1
num NO2
num CMD1
num CMD2
num SERVED
bit F1
bit F2
WAITED on 700ms if !WAITED
CALLS add 1 if rise(CALL_A)
CALLS add 2 if rise(CALL_B)
bit R1
bit R2
R1 = valid(AGV) & AGV.N_DONE1 == NO1 & CMD1 == NO1 & WAITED
R2 = valid(AGV) & AGV.N_DONE2 == NO2 & CMD2 == NO2 & WAITED
SERVED = SERVED + 1 if R1 & V1 > 0
SERVED = SERVED + 1 if R2 & V2 > 0
V1 = 0 if R1
V2 = 0 if R2
F1 = R1 & CALLS[1] > 0 & AGV.N_BATT1 >= 200
V1 = CALLS[1] if F1
NO1 = AGV.N_DONE1 + 1 if F1
CALLS drop if F1
F2 = R2 & CALLS[1] > 0 & AGV.N_BATT2 >= 200
V2 = CALLS[1] if F2
NO2 = AGV.N_DONE2 + 1 if F2
CALLS drop if F2
num G1
num G2
G1 = 3 if F1 & V1 == 1
G1 = 4 if F1 & V1 == 2
G2 = 5 if F2 & V2 == 1
G2 = 6 if F2 & V2 == 2
SOON1 on 600ms if CMD1 != NO1
SOON2 on 600ms if CMD2 != NO2
CMD1 = NO1 if SOON1
CMD2 = NO2 if SOON2
AGV.N_GO1 = G1
AGV.N_GO2 = G2
AGV.N_DO1 = 2
AGV.N_DO2 = 2
AGV.N_CMD1 = CMD1
AGV.N_CMD2 = CMD2
show SERVED "Calls answered"
show V1 "First vehicle: 1 to A, 2 to B"
show V2 "Second vehicle"
alarm NOBODY if CALLS[6] > 0 "Too many calls wait"
unit A store 60
unit B store 60
unit AGV fleet 9 2 1-3:6 1-4:6 3-4:6 2-5:6 2-6:6 5-6:6 3=A 5=A 4=B 6=B

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Two calls, two vehicles**
  `AGV.deck1=iron_plate*10 AGV.deck2=iron_plate*10 wait=1 CALL_A^ CALL_B^ wait=25 A?iron_plate*10 B?iron_plate*10 SERVED?2`
- **One call, one vehicle**
  `AGV.deck1=iron_plate*10 AGV.deck2=iron_plate*10 wait=1 CALL_B^ wait=25 B?iron_plate*10 SERVED?1 AGV.N_AT2?2`
- **A weak battery stays**
  `AGV.batt1=5% AGV.deck1=iron_plate*10 AGV.deck2=iron_plate*10 wait=1 CALL_A^ wait=25 A?iron_plate*10 AGV.N_AT1?1`

[All plans](README.md)
