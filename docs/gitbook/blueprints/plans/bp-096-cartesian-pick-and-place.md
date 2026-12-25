# BP-096 Cartesian pick and place

Carries a lot of pieces from one place to another, one by one.

| | |
|---|---|
| Identifier | `BP-096` |
| Kind | Robots: Program of a robot |
| Required research | Stage 48, Motion |
| Works with | [Cartesian robot](../../items/electronics/cartesian_robot.md), [Electric gripper](../../items/tools/electric_gripper.md), [Storage crate](../../items/logistics/crate.md) |

## What it is good for

- The first program for the first robot
- Emptying a tray onto a belt

## Limits

10 kg and 2.6 m ahead, 1.6 m to each side, only from above. Without room at the tray it waits with the piece in its hand. When LEFT is 0 it waits for a new number.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces in a lot | 5 | 1 to 200 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
arm cartesian
use electric_gripper
place FEEDER any 2 -1
place TRAY any 2 1
input RUN 1
output BUSY 1
num LEFT = 5
home
NEXT:
wait RUN & LEFT > 0
on BUSY
pick FEEDER any
put TRAY
off BUSY
set LEFT = LEFT - 1
go NEXT
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Carries the lot and stops**
  `TRAY.room=200 FEEDER.room=300 FEEDER=copper_plate*8 RUN=1 wait=80 TRAY?5 FEEDER?3 LEFT?0 BUSY?0`
- **Waits without RUN**
  `FEEDER=copper_plate*3 wait=20 TRAY?0 FEEDER?3 BUSY?0`
- **Nothing is lost at a full tray**
  `TRAY.room=1 FEEDER=copper_plate*4 RUN=1 wait=40 TRAY?1 HELD?copper_plate FEEDER?2`

[All plans](README.md)
