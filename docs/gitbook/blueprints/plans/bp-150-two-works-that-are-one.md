# BP-150 Two works that are one

A mine sends ore by train, a crane puts it away, a press takes it from the racks, and one room sees all of it. Cut the cable and each side goes on by itself as far as it safely can.

| | |
|---|---|
| Identifier | `BP-150` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Control station](../../items/electronics/control_station.md), [Freight port](../../items/electronics/freight_port.md), [Stacker crane](../../items/electronics/stacker_crane.md), [Storage rack](../../items/logistics/storage_rack.md), [Fieldbus node](../../items/electronics/bus_node.md), [Controller processor](../../items/electronics/plc_cpu.md), [Data hub](../../items/electronics/data_hub.md) |

## What it is good for

- The largest plan of this shelf: read BP-134, BP-146 and BP-114 first

## Limits

The press may run on what lies at its door even when the room is dead. No program moves anything that is not there.

## The plan

With its usual settings:

```
unit ROOM plc 1
node YARD 2
num ONLINE
num STOCK
STOCK = YARD.N_STOCK if valid(YARD)
ONLINE = 0
ONLINE = 1 if valid(YARD)
set LEAST 0..80 = 40 "Ore that should lie at the press"
YARD.N_LEAST = LEAST
page "Two works"
show STOCK "Ore in the racks"
show YARD.N_AT_PRESS "Ore at the press"
alarm YARD_GONE if !valid(YARD) "The yard does not answer"
alarm SHORT if ONLINE == 1 & STOCK == 0 "No ore in the racks"
unit YARD plc 2
node CRANE 8
node PORT 10
item ORE iron_ore
num N_LEAST = 20
num N_STOCK
num N_AT_PRESS
num STEP
num WAS
num LOOK
num FROM
num TO
num TELL
keep num JOB
num AT_GATE
bit OVER
PORT.N_MODE = 1
PORT.HOLD = valid(PORT) & PORT.N_CARGO > 0
PORT.GO = valid(PORT) & PORT.TRAIN & PORT.N_CARGO == 0
WAITED on 700ms if STEP == WAS & !WAITED
WAS = STEP
CRANE.N_OF = ORE
CRANE.N_LOOK = LOOK
LOOK = 1 if WAS == 0
LOOK = 2 if WAS == 1
AT_GATE = CRANE.N_COUNT if WAS == 0 & WAITED & valid(CRANE)
N_AT_PRESS = CRANE.N_COUNT if WAS == 1 & WAITED & valid(CRANE)
N_STOCK = CRANE.N_HAS if valid(CRANE)
STEP = 1 if WAS == 0 & WAITED & valid(CRANE)
STEP = 2 if WAS == 1 & WAITED & valid(CRANE)
FROM = 0 if WAS == 1
TO = 0 if WAS == 1
FROM = 1 if WAS == 2 & AT_GATE > 0
TO = CRANE.N_FREE if WAS == 2 & AT_GATE > 0
TO = CRANE.N_WHERE if WAS == 2 & AT_GATE > 0 & CRANE.N_WHERE > 0
TO = 2 if WAS == 2 & N_AT_PRESS < N_LEAST & (AT_GATE > 0 | CRANE.N_WHERE > 0)
FROM = CRANE.N_WHERE if WAS == 2 & N_AT_PRESS < N_LEAST & AT_GATE == 0
STEP = 3 if WAS == 2 & WAITED & FROM > 0 & TO > 0
STEP = 0 if WAS == 2 & WAITED & (FROM == 0 | TO == 0)
CRANE.N_FROM = FROM
CRANE.N_TO = TO
CRANE.N_MANY = 20
CRANE.N_JOB = TELL
JOB = CRANE.N_DONE + 1 if WAS == 3 & WAITED & valid(CRANE)
TELL = JOB if WAS == 3 & WAITED & valid(CRANE)
STEP = 4 if WAS == 3 & WAITED & valid(CRANE)
OVER = WAS == 4 & valid(CRANE) & CRANE.N_DONE == JOB
STEP = 0 if OVER
alarm CRANE_GONE if !valid(CRANE) "The crane does not answer"
alarm TRAIN_WAITS if PORT.TRAIN & PORT.N_FREE == 0 "A train waits for room"
unit GATE store 40
unit PRESS store 80
unit PORT port 10 GATE
unit CRANE crane 8 8 1=GATE 2=PRESS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **From the train to the press**
  `PORT.wagon=iron_ore*60 wait=2 PORT.TRAIN=1 wait=110 PORT.TRAIN?0 PORT.wagon?0 GATE?0 PRESS?>30`
- **The room is dead, the works goes on**
  `PORT.wagon=iron_ore*40 wait=3 ROOM.net=0 PORT.TRAIN=1 wait=90 GATE?0 PRESS?>19`
- **The crane is silent, nothing is lost**
  `PORT.wagon=iron_ore*20 wait=2 PORT.TRAIN=1 wait=5 CRANE.net=0 wait=15 YARD.CRANE_GONE?1 CRANE.net=1 wait=40 PRESS?iron_ore*20`
- **Room sees it**
  `CRANE.5=iron_ore*50 PRESS=iron_ore*80 wait=12 STOCK?50 YARD.net=0 wait=4 YARD_GONE?1 STOCK?50`

[All plans](README.md)
