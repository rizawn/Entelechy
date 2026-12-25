# BP-141 At the dock

A vehicle unloads only when it really stands at the dock and the gate there is open; the gate closes only when it has left.

| | |
|---|---|
| Identifier | `BP-141` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Vehicle control](../../items/electronics/agv_control.md), [Vehicle stop](../../items/logistics/agv_stop.md), [Fieldbus node](../../items/electronics/bus_node.md), [Position sensor](../../items/electronics/position_sensor.md) |

## What it is good for

- Doors, lifts, tables that move

## Limits

The gate says by a sensor that it is open. No answer means no unloading.

## The plan

With its usual settings:

```
unit DOCK plc 1
node AGV 9
node GATE 7
key DELIVER "Deliver"
num STEP
num WAS
num NO
num CMD
num GO
num DO
bit OVER
WAITED on 700ms if STEP == WAS & !WAITED
WAS = STEP
OVER = valid(AGV) & AGV.N_DONE1 == NO & CMD == NO & WAITED
STEP = 1 if WAS == 0 & rise(DELIVER) & valid(AGV)
STEP = 3 if WAS == 2 & OVER & AGV.N_AT1 == 2
STEP = 4 if WAS == 3 & WAITED & valid(GATE) & GATE.IN1
STEP = 6 if WAS == 5 & OVER & AGV.N_LOAD1 == 0
STEP = 0 if WAS == 7 & OVER & AGV.N_AT1 == 1
GO = 2 if STEP == 1 | STEP == 4
GO = 1 if STEP == 6
DO = 0 if STEP == 1 | STEP == 6
DO = 2 if STEP == 4
NO = AGV.N_DONE1 + 1 if STEP == 1 | STEP == 4 | STEP == 6
STEP = STEP + 1 if STEP == 1 | STEP == 4 | STEP == 6
SOON on 600ms if CMD != NO
CMD = NO if SOON
AGV.N_GO1 = GO
AGV.N_DO1 = DO
AGV.N_CMD1 = CMD
GATE.OUT1 = STEP >= 3
show STEP "0 rests, 2 on its way, 3 waits for the gate, 5 unloads, 7 goes back"
SLOW on 10s if STEP == 3
alarm GATE_STUCK if SLOW "The gate does not open"
unit PLACE store 60
unit GATE bus 7
unit AGV fleet 9 1 1-2:6 2=PLACE

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Through the gate**
  `AGV.deck1=iron_plate*10 wait=1 DELIVER^ wait=12 STEP?3 GATE.OUT1?1 PLACE?0 GATE.IN1=1 wait=25 PLACE?iron_plate*10 STEP?0 wait=1 GATE.OUT1?0`
- **The gate is stuck**
  `AGV.deck1=iron_plate*10 wait=1 DELIVER^ wait=25 PLACE?0 GATE_STUCK?1 AGV.deck1?iron_plate*10`
- **The gate is silent**
  `AGV.deck1=iron_plate*10 GATE.IN1=1 wait=1 GATE.net=0 DELIVER^ wait=20 PLACE?0 STEP?3`

[All plans](README.md)
