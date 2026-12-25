# BP-132 Nothing is promised twice

Two lines ask for plates. What one was promised the other does not get, and what nobody comes for is free again.

| | |
|---|---|
| Identifier | `BP-132` |
| Kind | Warehouse and vehicles: Program of a controller |
| Required research | Stage 54, The warehouse |
| Works with | [Memory module](../../items/materials/plc_memory.md), [Control station](../../items/electronics/control_station.md) |

## What it is good for

- A store that more than one line takes from

## Limits

It promises, it does not carry. Partly is not done: an order gets all of it or waits. The promise ends after its time.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds a promise lasts | 60 | 5 to 600 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
node STORE 2
node A 3
node B 4
keep num FOR_A
keep num FOR_B
num FREE
bit A_NEW
bit B_NEW
A_NEW = valid(A) & A.N_WANTS > 0 & FOR_A == 0
B_NEW = valid(B) & B.N_WANTS > 0 & FOR_B == 0
FREE = STORE.N_COUNT - FOR_A - FOR_B if valid(STORE)
FOR_A = A.N_WANTS if A_NEW & valid(STORE) & FREE >= A.N_WANTS
FREE = STORE.N_COUNT - FOR_A - FOR_B if valid(STORE)
FOR_B = B.N_WANTS if B_NEW & valid(STORE) & FREE >= B.N_WANTS
OVER_A on 60s if FOR_A > 0
OVER_B on 60s if FOR_B > 0
FOR_A = 0 if OVER_A | valid(A) & A.TOOK | valid(A) & A.N_WANTS == 0
FOR_B = 0 if OVER_B | valid(B) & B.TOOK | valid(B) & B.N_WANTS == 0
FREE = STORE.N_COUNT - FOR_A - FOR_B if valid(STORE)
A.N_GETS = FOR_A
B.N_GETS = FOR_B
show FREE "Free to promise"
show FOR_A "Promised to the first"
show FOR_B "Promised to the second"
alarm SHORT if A_NEW & FOR_A == 0 | B_NEW & FOR_B == 0 "Somebody waits for more"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The second waits**
  `STORE.N_COUNT=50 A.N_WANTS=30 FOR_A?30 FREE?20 B.N_WANTS=30 FOR_B?0 SHORT?1 FREE?20`
- **Both fit**
  `STORE.N_COUNT=70 A.N_WANTS=30 B.N_WANTS=30 FOR_A?30 FOR_B?30 FREE?10 SHORT?0`
- **Given up**
  `STORE.N_COUNT=50 A.N_WANTS=30 B.N_WANTS=30 FOR_B?0 A.N_WANTS=0 wait=1 FOR_A?0 FOR_B?30`
- **Nobody comes**
  `STORE.N_COUNT=30 A.N_WANTS=30 FOR_A?30 A=~ wait=61 FOR_A?0 FREE?30`
- **Kept without current**
  `STORE.N_COUNT=50 A.N_WANTS=30 FOR_A?30 off=3 FOR_A?30`

[All plans](README.md)
