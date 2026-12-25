# BP-108 Robot machine tending

Loads a machine through its door and empties it, never while it works.

| | |
|---|---|
| Identifier | `BP-108` |
| Kind | Robots: Cell of robots and controllers |
| Required research | Stage 48, Motion |
| Works with | [Six-axis robot](../../items/electronics/sixaxis_robot.md), [Heavy gripper](../../items/tools/heavy_gripper.md), [Machine interface](../../items/electronics/machine_interface.md), [Industrial press](../../items/manufacturing/industrial_press.md) |

## What it is good for

- A press that runs through the night
- Every machine with a door

## Limits

It asks the machine interface before each reach. While RUN is high the arm stays outside. When finished pieces cannot leave, the next ones do not go in.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces loaded at a time | 2 | 1 to 10 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit PRESS machine mounting_rail
unit ARM robot
arm sixaxis
use heavy_gripper
place RAW any 1 -1
place PRESS machine 2 0
place OUT any 1 1
point OUTSIDE 1 0 1.5
input RUNS 1
input HAS_WORK 2
output HOLD 1
num LOADS
home
NEXT:
wait !RUNS & !HAS_WORK
on HOLD
wait !RUNS
repeat 2
pick RAW steel_sheet for 5s else ENOUGH
put PRESS
end
set LOADS = LOADS + 1
ENOUGH:
move OUTSIDE
off HOLD
pause 1s
wait !HAS_WORK & !RUNS
on HOLD
pause 200ms
EMPTY:
pick PRESS mounting_rail x 4 for 500ms else CLEAN
put OUT
go EMPTY
CLEAN:
move OUTSIDE
off HOLD
go NEXT
wire PRESS.RUN ARM.RUNS
wire PRESS.INPUT ARM.HAS_WORK
wire ARM.HOLD PRESS.STOP
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Loads, waits, empties**
  `RAW=steel_sheet*2 OUT.room=400 wait=120 RAW?0 OUT?8 PRESS?0`
- **Keeps out while it works**
  `PRESS=steel_sheet*20 RAW=steel_sheet*9 wait=3 ARM.LOADS?0 RAW?9`

[All plans](README.md)
