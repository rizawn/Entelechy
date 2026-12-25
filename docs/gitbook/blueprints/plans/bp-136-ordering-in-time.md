# BP-136 Ordering in time

Orders more before the racks are empty, and knows what is on its way, so that it does not order the same thing over and over.

| | |
|---|---|
| Identifier | `BP-136` |
| Kind | Warehouse and vehicles: Program of a controller |
| Required research | Stage 54, The warehouse |
| Works with | [Control station](../../items/electronics/control_station.md), [Memory module](../../items/materials/plc_memory.md) |

## What it is good for

- Between the stock book and the line that makes the plates

## Limits

What does not come within its time is taken for lost: an alarm, and it may be ordered again.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Order when fewer are left | 40 | 5 to 400 |
| How many at once | 60 | 5 to 500 |
| Seconds until it is late | 120 | 10 to 3000 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
node STORE 2
node MAKER 3
keep num ON_WAY
keep num ORDERS
num WAS
bit KNOWN
num CAME
CAME = 0
CAME = max(STORE.N_COUNT - WAS, 0) if KNOWN & valid(STORE)
WAS = STORE.N_COUNT if valid(STORE)
KNOWN set if valid(STORE)
ON_WAY = max(ON_WAY - CAME, 0)
LOST on 120s if ON_WAY > 0 & CAME == 0
ON_WAY = 0 if LOST
bit ASK
ASK = valid(STORE) & STORE.N_COUNT + ON_WAY < 40
ORDERS = ORDERS + 1 if ASK
ON_WAY = ON_WAY + 60 if ASK
MAKER.N_ORDER = ORDERS
MAKER.N_LOT = 60
show STORE.N_COUNT "There"
show ON_WAY "On its way"
show ORDERS "Orders so far"
REMEMBER off 60s if LOST
alarm LATE if REMEMBER "An order did not come"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **One order, not two**
  `STORE.N_COUNT=40 wait=5 STORE.N_COUNT=1 wait=5 ORDERS?>0 ON_WAY?>4`
- **By the numbers**
  `STORE.N_COUNT=100 wait=1 ON_WAY?0 ORDERS?1 STORE.N_COUNT=30 wait=5 ORDERS?2 ON_WAY?60 wait=5 ORDERS?2`
- **It comes**
  `STORE.N_COUNT=1 wait=1 STORE.N_COUNT=700 wait=1 ON_WAY?0`
- **It does not come**
  `wait=1 STORE.N_COUNT=1 wait=120 wait=2 LATE?1 ON_WAY?60`

[All plans](README.md)
