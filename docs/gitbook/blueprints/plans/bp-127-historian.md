# BP-127 Historian

Writes down a reading at a steady pace, keeps the last hundred and twenty, and tells least, most and middle of them.

| | |
|---|---|
| Identifier | `BP-127` |
| Kind | Networks and control rooms: Program of a controller |
| Required research | Stage 52, One cable for all |
| Works with | [Control station](../../items/electronics/control_station.md), [Memory module](../../items/materials/plc_memory.md) |

## What it is good for

- What was it like last night

## Limits

A hundred and twenty numbers and no more, so a save stays small. A moment without a reading is written as -1 and left out of the sums.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds between two entries | 10 | 1 to 600 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
node SITE 2
keep list PAST 120 = -1
keep num WRITTEN
num GOOD_ONES
num MIDDLE
num HIGHEST
num TOTAL
FIRST_TIME = WRITTEN == 0 & FIRST
bit FIRST_TIME
keep num FILL
PAST[FILL] = 0 - 1 if FILL >= 1 & FILL <= 120
FILL = 0 if FILL > 120
FILL = FILL + 1 if FILL > 0
FILL = 1 if FIRST_TIME & FILL == 0
TICK on 10s if !TICK
PAST shift SITE.N_VALUE if TICK & valid(SITE) & FILL == 0
PAST shift 0 - 1 if TICK & !valid(SITE) & FILL == 0
WRITTEN = WRITTEN + 1 if TICK & FILL == 0
GOOD_ONES = 120 - count(PAST, 0 - 1)
TOTAL = sum(PAST) + 120 - GOOD_ONES
MIDDLE = TOTAL / max(GOOD_ONES, 1)
HIGHEST = most(PAST)
page "History"
plot PAST "Newest first, -1 for no reading"
show MIDDLE "Middle" in "kPa"
show HIGHEST "Highest" in "kPa"
show GOOD_ONES "Entries that count"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Writes**
  `wait=15 SITE.N_VALUE=100 wait=10 wait=1 SITE.N_VALUE=300 wait=10 wait=1 HIGHEST?300 GOOD_ONES?>1`
- **No reading is no zero**
  `SITE.N_VALUE=200 wait=15 wait=10 wait=1 SITE=~ SITE.N_VALUE=0 wait=10 wait=1 PAST.1?-1 MIDDLE?>100`
- **Stays without current**
  `wait=15 SITE.N_VALUE=250 wait=10 wait=1 off=5 HIGHEST?250`

[All plans](README.md)
