# BP-147 One site asks another

A building site asks for material, the store sends it, the site counts what came. Asked, sent and come are three numbers, and none is made up.

| | |
|---|---|
| Identifier | `BP-147` |
| Kind | Warehouse and vehicles: Controllers on one cable |
| Required research | Stage 54, The warehouse |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Memory module](../../items/materials/plc_memory.md), [Data hub](../../items/electronics/data_hub.md), [Electric locomotive](../../items/railway/electric_locomotive.md) |

## What it is good for

- Two works with a railway between them

## Limits

The numbers travel by cable, the material by train: a request alone brings nothing. What was sent and never came is shown as missing.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces it asks for at once | 30 | 5 to 100 |
| Asks when fewer are left | 20 | 1 to 200 |

One lot has to be enough, or it asks again and again.

## The plan

With its usual settings:

```
unit SITE plc 1
node STORE 2
set HERE 0..500 = 100 "Pieces here"
keep num ASKED
keep num CAME
num WAS
bit KNOWN
num ON_WAY
num MISSING
CAME = CAME + max(HERE - WAS, 0) if KNOWN
WAS = HERE
KNOWN set if !KNOWN
ON_WAY = ASKED - CAME
ASKED = ASKED + 30 if HERE + ON_WAY < 20
STORE.N_ASKED = ASKED
STORE.N_CAME = CAME
MISSING = STORE.N_SENT - CAME if valid(STORE)
show ASKED "Asked for"
show CAME "Came"
show MISSING "On the way"
LONG on 300s if MISSING > 0
alarm LOST if LONG "Something was sent and does not come"
alarm ALONE if !valid(STORE) "The store does not answer"
unit STORE plc 2
num N_ASKED
num N_CAME
keep num N_SENT
set STOCK 0..1000 = 200 "Pieces in the store"
key LOADED "A lot was loaded"
num OPEN
OPEN = max(N_ASKED - N_SENT, 0)
N_SENT = N_SENT + min(OPEN, STOCK) if rise(LOADED)
show OPEN "To be sent"
alarm EMPTY if OPEN > STOCK "There is not enough in the store"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Asked once**
  `wait=1 HERE=0 wait=3 ASKED?30 STORE.OPEN?30 wait=5 ASKED?30`
- **Sent and come**
  `wait=1 HERE=0 wait=2 STORE.LOADED^ wait=2 MISSING?30 HERE=30 wait=2 CAME?30 MISSING?0`
- **Not enough**
  `wait=1 STORE.STOCK=2 HERE=0 wait=2 STORE.EMPTY?1 STORE.LOADED^ wait=2 MISSING?2`
- **Cut off**
  `wait=1 STORE.net=0 HERE=0 wait=4 ALONE?1 ASKED?30 STORE.OPEN?0 STORE.net=1 wait=2 STORE.OPEN?30`

[All plans](README.md)
