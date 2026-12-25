# BP-242 Automated warehouse module

What falls in at the entrance is put away by itself, what is ordered comes to the exit, and nothing is promised twice.

| | |
|---|---|
| Identifier | `BP-242` |
| Kind | Whole works: Whole works |
| Required research | Stage 54, The warehouse |
| Works with | [Stacker crane](../../items/electronics/stacker_crane.md), [Crane rail](../../items/logistics/crane_rail.md), [Storage rack](../../items/logistics/storage_rack.md), [Controller processor](../../items/electronics/plc_cpu.md), [Memory module](../../items/materials/plc_memory.md) |

## What it is good for

- Between the works that make plates and those that use them

## Limits

Two kinds can be ordered here, the racks take any. An order is taken only when all of it is there; one at a time. Orders go before putting away. The racks hold thirty shelves of a hundred.

## Building it

10 by 7 cells, 35 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 7 concrete foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Stacker crane](../../items/electronics/stacker_crane.md) | 1 |
| [Crane rail](../../items/logistics/crane_rail.md) | 6 |
| [Storage crate](../../items/logistics/crate.md) | 4 |
| [Storage rack](../../items/logistics/storage_rack.md) | 10 |
| [Feeder hopper](../../items/logistics/hopper.md) | 2 |
| [Controller supply](../../items/electronics/plc_supply.md) | 1 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Memory module](../../items/materials/plc_memory.md) | 1 |
| [Data cable](../../items/electronics/data_cable.md) | 5 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 11 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 5 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill concrete_foundation 1 3 7 3
put stacker_crane CRANE 1 3 east node=8
fill crane_rail 2 3 7 3 east
put crate ENTRANCE 2 2
put crate EXIT 2 4
put storage_rack RACK1 3 2
fill storage_rack 4 2 7 2
put storage_rack RACK2 3 4
fill storage_rack 4 4 7 4
put crate INCOMING 2 0
put hopper - 2 1 south
put hopper - 2 5 south
put crate OUTGOING 2 6
put plc_supply SUPPLY 4 6 north
put plc_cpu CLERK 5 6 north node=1
fit CLERK plc_memory
put hmi_panel PANEL 6 6 north
program CLERK
node CRANE 8
item IRON iron_plate
item COPPER copper_plate
set KIND 1..2 = 1 "1 iron plates, 2 copper plates"
set AMOUNT 1..200 = 20 "How many"
key ORDER "Order them"
keep num OPEN
keep num WHAT
keep num JOB
keep num STORED
keep num SENT
keep num STEP
keep num WAS
keep num MODE
keep num ITEM
num PLACE
keep num FROM
keep num TO
keep num MANY
keep num TELL
bit NEW
bit SHORT
bit OVER
bit KNOWN
NEW set if rise(ORDER) & OPEN == 0
WHAT = IRON if rise(ORDER) & OPEN == 0 & KIND == 1
WHAT = COPPER if rise(ORDER) & OPEN == 0 & KIND == 2
SHORT reset if rise(ORDER)
WAITED on 1500ms if STEP == WAS & !WAITED
WAS = STEP
num LOOK
num OF_KIND
LOOK = 1
LOOK = CRANE.N_WHERE if WAS == 1
OF_KIND = WHAT
OF_KIND = ITEM if WAS == 1
CRANE.N_LOOK = LOOK
CRANE.N_OF = OF_KIND
ASKED on 1500ms if NEW & WAS == 0
KNOWN = ASKED & valid(CRANE)
OPEN = AMOUNT if KNOWN & CRANE.N_HAS >= AMOUNT
SHORT set if KNOWN & CRANE.N_HAS < AMOUNT
NEW reset if KNOWN
STEP = 2 if WAS == 0 & WAITED & valid(CRANE) & !NEW & OPEN > 0 & CRANE.N_WHERE > 0
MODE = 2 if WAS == 0 & STEP == 2
FROM = CRANE.N_WHERE if WAS == 0 & STEP == 2
TO = 4 if WAS == 0 & STEP == 2
MANY = min(OPEN, 40) if WAS == 0 & STEP == 2
STEP = 1 if WAS == 0 & WAITED & valid(CRANE) & !NEW & OPEN == 0 & CRANE.N_COUNT > 0
ITEM = CRANE.N_ITEM if WAS == 0 & STEP == 1
PLACE = CRANE.N_FREE
PLACE = CRANE.N_WHERE if CRANE.N_WHERE > 0 & CRANE.N_ROOM > 0
MODE = 1 if WAS == 1
FROM = 1 if WAS == 1
TO = PLACE if WAS == 1
MANY = 40 if WAS == 1
STEP = 2 if WAS == 1 & WAITED & valid(CRANE) & PLACE > 0
STEP = 0 if WAS == 1 & WAITED & PLACE == 0
JOB = CRANE.N_DONE + 1 if WAS == 2 & WAITED & valid(CRANE)
TELL = JOB if WAS == 2 & WAITED & valid(CRANE)
STEP = 3 if WAS == 2 & WAITED & valid(CRANE)
OVER = WAS == 3 & valid(CRANE) & CRANE.N_DONE == JOB
OPEN = max(OPEN - CRANE.N_MOVED, 0) if OVER & MODE == 2
SENT = SENT + CRANE.N_MOVED if OVER & MODE == 2
STORED = STORED + CRANE.N_MOVED if OVER & MODE == 1
STEP = 0 if OVER
CRANE.N_FROM = FROM
CRANE.N_TO = TO
CRANE.N_MANY = MANY
CRANE.N_JOB = TELL
show OPEN "Still to fetch"
show STORED "Put away"
show SENT "Sent out"
alarm TOO_FEW if SHORT "There are not so many in the racks"
STANDS on 10s if WAS == 1 & PLACE == 0
alarm FULL if STANDS "The racks have no place for it"
alarm BLIND if !valid(CRANE) "The crane does not answer"
done
cable data_cable CLERK CRANE
put busbar BUS 9 4
put lighting_transformer SMALL 9 6
cable reinforced_cable BUS "L1-L2" CRANE "supply L N"
cable reinforced_cable BUS "L2-L3" SMALL "400 V"
cable insulated_cable SMALL "230 V" SUPPLY "supply L N"
trial
site POWER BP-224 0 8
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Put away, ordered, sent**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 INCOMING=iron_plate*50+copper_plate*30 wait=150 INCOMING?0 ENTRANCE?0 CLERK.STORED?80 CLERK.AMOUNT=45 CLERK.ORDER^ wait=120 OUTGOING?iron_plate*45 CLERK.OPEN?0 CLERK.KIND=2 CLERK.AMOUNT=10 CLERK.ORDER^ wait=60 OUTGOING?copper_plate*10 OUTGOING?iron_plate*45`
- **More than there is: nothing is sent**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 RACK1=iron_plate*20 CLERK.AMOUNT=40 CLERK.ORDER^ wait=30 CLERK.SHORT?1 OUTGOING?0 RACK1?iron_plate*20 CLERK.AMOUNT=20 CLERK.ORDER^ wait=60 OUTGOING?iron_plate*20 CLERK.SHORT?0`
- **The current goes while it carries**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 RACK2=iron_plate*60 CLERK.AMOUNT=60 CLERK.ORDER^ wait=9 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=150 OUTGOING?iron_plate*60 RACK2?0 EXIT?0`

[All plans](README.md)
