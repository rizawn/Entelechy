# BP-128 Two lines compared

Lays two readings of the same unit over each other and tells how far they are apart, now and at worst.

| | |
|---|---|
| Identifier | `BP-128` |
| Kind | Networks and control rooms: Program of a controller |
| Required research | Stage 52, One cable for all |
| Works with | [Control station](../../items/electronics/control_station.md), [Fieldbus node](../../items/electronics/bus_node.md) |

## What it is good for

- Is it warmer in there than out here
- Two pumps that should do the same

## Limits

Two readings of different units have no common scale: the program is refused. Where one is missing nothing is compared, and the gap stays a gap.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Difference that is too large | 100 | 10 to 900 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
node ONE 2
node TWO 3
num A
num B
num APART
num WORST
num COMPARED
list PAST_A 60
list PAST_B 60
bit BOTH
key AGAIN "Begin again"
BOTH = valid(ONE) & valid(TWO) & ONE.OK1 & TWO.OK1
A = ONE.N_IN1 if valid(ONE) & ONE.OK1
B = TWO.N_IN1 if valid(TWO) & TWO.OK1
APART = abs(A - B) if BOTH
WORST = max(WORST, APART) if BOTH
WORST = 0 if AGAIN
PAST_A shift A if rise(SECOND) & BOTH
PAST_B shift B if rise(SECOND) & BOTH
PAST_A shift 0 - 1 if rise(SECOND) & !BOTH
PAST_B shift 0 - 1 if rise(SECOND) & !BOTH
COMPARED = COMPARED + 1 if rise(SECOND) & BOTH
show A "The one" in "degrees"
show B "The other" in "degrees"
show WORST "Apart at worst" in "degrees"
trend A, B "Both"
FAR on 5s if BOTH & APART > 100
alarm TOO_FAR if FAR "The two have drifted apart"

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Apart**
  `ONE.OK1=1 TWO.OK1=1 ONE.N_IN1=500 TWO.N_IN1=480 APART?20 AGAIN^ WORST?20 TOO_FAR?0`
- **Too far**
  `ONE.OK1=1 TWO.OK1=1 ONE.N_IN1=999 TWO.N_IN1=1 wait=6 TOO_FAR?1`
- **A gap**
  `ONE.OK1=1 TWO.OK1=1 ONE.N_IN1=500 TWO.N_IN1=480 AGAIN^ TWO=~ TWO.N_IN1=0 wait=3 APART?20 WORST?20 PAST_A.1?-1 PAST_B.1?-1`

[All plans](README.md)
