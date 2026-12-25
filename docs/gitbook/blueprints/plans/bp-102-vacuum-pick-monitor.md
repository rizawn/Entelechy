# BP-102 Vacuum pick monitor

Knows whether it really holds what it should, tries again, and says so when it does not work.

| | |
|---|---|
| Identifier | `BP-102` |
| Kind | Robots: Program of a robot |
| Required research | Stage 48, Motion |
| Works with | [SCARA robot](../../items/electronics/scara_robot.md), [Vacuum gripper](../../items/tools/vacuum_gripper.md) |

## What it is good for

- Thin sheets that stick together
- Places where nobody watches

## Limits

A vacuum holds two seconds without current, then the piece falls and LOST tells it. What fell lies at the foot of the robot.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Tries before the alarm | 3 | 1 to 9 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
arm scara
use vacuum_gripper
place STACK any 1 -1
place OUT any 1 1
input RUN 1
output ALARM 1
output HAS_IT 2
num TRIES
num FELL
home
NEXT:
off HAS_IT
set TRIES = 0
wait RUN
AGAIN:
if TRIES >= 3
on ALARM
wait !RUN
off ALARM
go NEXT
end
set TRIES = TRIES + 1
pick STACK any for 3s else AGAIN
on HAS_IT
put OUT
go NEXT
RECOVER:
if LOST
set FELL = FELL + 1
end
home
if HOLDS
put OUT
end
go NEXT
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Carries while there is something**
  `STACK=steel_sheet*3 RUN=1 wait=34 OUT?3 ALARM?1`
- **Says when nothing comes**
  `RUN=1 wait=14 ALARM?1 RUN=0 wait=1 ALARM?0`
- **A lost piece is counted, not forgotten**
  `STACK=steel_sheet RUN=1 wait=2 HELD?steel_sheet power=0 wait=3 HELD?0 lost?1 power=1 reset^ wait=1 FELL?1 OUT?0`

[All plans](README.md)
