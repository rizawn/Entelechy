# BP-086 Assembly in two stages

The second stage only starts on what the first has finished, and the first stops when too much lies between.

| | |
|---|---|
| Identifier | `BP-086` |
| Kind | Modular controllers: Program of a controller |
| Required research | Stage 45, Modular controllers |
| Works with | [Machine interface](../../items/electronics/machine_interface.md), [Level sensor](../../items/electronics/level_sensor.md) |

## What it is good for

- Frames, then machines
- Boards, then controllers

## Limits

DONE1 and DONE2 are pulses of a machine interface. BETWEEN counts what lies between the two. Parts that lack only make a stage wait.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| At most so many between | 5 | 1 to 99 |
| Stage 2 takes so many of them | 1 | 1 to 20 |

Stage 2 could never start.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
in PARTS1 1.1
in PARTS2 1.2
in DONE1 1.3
in DONE2 1.4
in STOP 1.5
out STAGE1 2.1
out STAGE2 2.2
keep num BETWEEN
keep num FINISHED
BETWEEN = BETWEEN + 1 if rise(DONE1)
FINISHED = FINISHED + 1 if rise(DONE2)
BETWEEN = max(BETWEEN - 1, 0) if rise(DONE2)
STAGE1 = !STOP & PARTS1 & BETWEEN < 5
STAGE2 = !STOP & PARTS2 & BETWEEN >= 1
show BETWEEN "Between"
show FINISHED "Finished"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **First things first**
  `PARTS1=1 PARTS2=1 STAGE1?1 STAGE2?0 DONE1^1 STAGE2?1 DONE2^ BETWEEN?0 FINISHED?1 STAGE2?0`
- **Too much between**
  `PARTS1=1 PARTS2=0 DONE1^5 STAGE1?0 STAGE2?0`
- **Parts lack, stop, power cut**
  `PARTS1=0 PARTS2=1 DONE1^1 STAGE1?0 STAGE2?1 STOP=1 STAGE2?0 off=1 BETWEEN?1`

[All plans](README.md)
