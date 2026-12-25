# BP-117 Orders in turn

Two who talk a lot, one who can only do so much. Takes from both in turn, keeps four of each, and counts what it had to leave out.

| | |
|---|---|
| Identifier | `BP-117` |
| Kind | Networks and control rooms: Controllers on one cable |
| Required research | Stage 52, One cable for all |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Data cable](../../items/electronics/data_cable.md) |

## What it is good for

- Before a machine that takes one order at a time

## Limits

An order has a number of its own and one that is not 0. What came while its queue was full is counted and gone; the sender sees it by N_LAST.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds for one order | 1 | 1 to 4 |

## The plan

With its usual settings:

```
unit LIMIT plc 1
node A 2
node B 3
list QA 4
list QB 4
num N_LAST
num SEEN_A
num SEEN_B
num DROPPED
num N_SENT
bit TURN
bit NEW_A
bit NEW_B
bit GO_A
bit GO_B
NEW_A = valid(A) & A.N_NO != SEEN_A
NEW_B = valid(B) & B.N_NO != SEEN_B
DROPPED = DROPPED + max(A.N_NO - SEEN_A - 1, 0) if NEW_A
DROPPED = DROPPED + max(B.N_NO - SEEN_B - 1, 0) if NEW_B
DROPPED = DROPPED + 1 if NEW_A & count(QA, 0) == 0
DROPPED = DROPPED + 1 if NEW_B & count(QB, 0) == 0
QA add A.N_WHAT if NEW_A & count(QA, 0) > 0
QB add B.N_WHAT if NEW_B & count(QB, 0) > 0
SEEN_A = A.N_NO if NEW_A
SEEN_B = B.N_NO if NEW_B
TICK on 1s if !TICK
GO_A = TICK & QA[1] != 0 & (!TURN | QB[1] == 0)
GO_B = TICK & QB[1] != 0 & !GO_A
N_LAST = QA[1] if GO_A
N_LAST = QB[1] if GO_B
QA drop if GO_A
QB drop if GO_B
N_SENT = N_SENT + 1 if GO_A | GO_B
TURN set if GO_A
TURN reset if GO_B
show N_SENT "Handed on"
show DROPPED "Left out"
unit A plc 2
key SEND "One more"
num N_NO
num N_WHAT
N_WHAT = 100 + N_NO + 1 if rise(SEND)
N_NO = N_NO + 1 if rise(SEND)
unit B plc 3
key SEND "One more"
num N_NO
num N_WHAT
N_WHAT = 200 + N_NO + 1 if rise(SEND)
N_NO = N_NO + 1 if rise(SEND)

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **One by one**
  `wait=1 A.SEND^ wait=1 A.SEND^ wait=1 wait=1 wait=2 N_SENT?2 N_LAST?102 DROPPED?0`
- **Both get their turn**
  `wait=1 A.SEND^ wait=0.5 B.SEND^ wait=0.5 A.SEND^ wait=0.5 B.SEND^ wait=1 wait=1 wait=1 wait=1 wait=2 N_SENT?4 N_LAST?202 DROPPED?0`
- **Nothing is lost in silence**
  `wait=1 A.SEND^12 wait=1 DROPPED?>0 wait=20 QA.1?0`

[All plans](README.md)
