# BP-125 Production on a screen

Counts what a line really made, says how much it makes in a minute, and why it stands.

| | |
|---|---|
| Identifier | `BP-125` |
| Kind | Networks and control rooms: Program of a controller |
| Required research | Stage 52, One cable for all |
| Works with | [Control station](../../items/electronics/control_station.md), [Item reader](../../items/electronics/item_reader.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Every line somebody waits for

## Limits

The rate is that of the last full minute, in ten slices. Before the first minute is over it is too small and WARM says so.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces a minute it should make | 6 | 1 to 600 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
node LINE 2
keep num TOTAL
num WAS
num IN_SLICE
num RATE
num STATE
list SLICES 10
bit KNOWN
num BEATS
IN_SLICE = IN_SLICE + max(LINE.N_MADE - WAS, 0) if KNOWN & valid(LINE)
TOTAL = TOTAL + max(LINE.N_MADE - WAS, 0) if KNOWN & valid(LINE)
WAS = LINE.N_MADE if valid(LINE)
KNOWN set if valid(LINE)
SLICE on 6s if !SLICE
SLICES shift IN_SLICE if SLICE
IN_SLICE = 0 if SLICE
BEATS = min(BEATS + 1, 10) if SLICE
RATE = sum(SLICES)
bit WARM
WARM = BEATS >= 10
STATE = 1
STATE = 2 if !LINE.INPUT
STATE = 3 if !LINE.SPACE
STATE = 4 if LINE.BROKEN
STATE = 9 if !valid(LINE)
page "Production"
show TOTAL "Made" in "pieces"
show RATE "In the last minute" in "pieces"
show LINE.N_STOCK "In stock" in "pieces"
show STATE "1 runs, 2 no material, 3 full, 4 broken, 9 unknown"
alarm SLOW if WARM & RATE < 6 & STATE == 1 "The line is slower than it should be"
alarm BLOCKED if STATE == 3 "The line is full: nobody takes its pieces"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **What was made**
  `LINE.INPUT=1 LINE.SPACE=1 TOTAL?0 LINE.N_MADE=4 TOTAL?4 wait=7 RATE?4 LINE.N_MADE=10 wait=7 RATE?10 TOTAL?10`
- **A minute later**
  `LINE.INPUT=1 LINE.SPACE=1 LINE.N_MADE=9 wait=70 RATE?0 TOTAL?9 SLOW?1`
- **Why it stands**
  `LINE.INPUT=1 LINE.SPACE=0 STATE?3 BLOCKED?1 LINE.SPACE=1 LINE.INPUT=0 STATE?2 LINE=~ STATE?9`
- **Begins to count again**
  `LINE.N_MADE=50 TOTAL?50 LINE=~ LINE.N_MADE=60 TOTAL?50 LINE=1 TOTAL?60 LINE.N_MADE=0 TOTAL?60 LINE.N_MADE=3 TOTAL?63`

[All plans](README.md)
