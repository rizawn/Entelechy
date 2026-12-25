# BP-104 Robot collision-zone interlock

A controller lets only one of two arms into the room they share, and by turns.

| | |
|---|---|
| Identifier | `BP-104` |
| Kind | Robots: Cell of robots and controllers |
| Required research | Stage 48, Motion |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Input module](../../items/electronics/plc_inputs.md), [Output module](../../items/electronics/plc_outputs.md), [Cartesian robot](../../items/electronics/cartesian_robot.md) |

## What it is good for

- Two robots over one belt
- Robots of two halls that cannot see each other's zones

## Limits

The controller only gives leave; the arm waits for it. If the controller stops, both signals are low and no arm goes in again.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Tenths of a second between two arms | 5 | 1 to 10 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit LINE plc
in WANT1 1.1
in WANT2 1.2
in INSIDE1 1.3
in INSIDE2 1.4
out MAY1 2.1
out MAY2 2.2
bit LAST2
bit FREE
FREE = !INSIDE1 & !INSIDE2 & !MAY1 & !MAY2
CLEAR on 500ms if FREE
MAY1 set if CLEAR & WANT1 & (LAST2 | !WANT2)
MAY2 set if CLEAR & WANT2 & !MAY1
LAST2 set if INSIDE2
LAST2 reset if INSIDE1
MAY1 reset if fall(INSIDE1) | !WANT1 & !INSIDE1
MAY2 reset if fall(INSIDE2) | !WANT2 & !INSIDE2
unit ONE robot
arm cartesian
use electric_gripper
place MINE any 1 1
place MIDDLE any 2 0
input MAY 1
output WANT 1
output INSIDE 2
home
NEXT:
pick MINE any
on WANT
wait MAY
on INSIDE
put MIDDLE
home
off INSIDE
off WANT
wait !MAY
go NEXT
unit TWO robot
arm cartesian
use electric_gripper
place OTHERS any 1 1
place MIDDLE any 2 0
input MAY 1
output WANT 1
output INSIDE 2
home
NEXT:
pick OTHERS any
on WANT
wait MAY
on INSIDE
put MIDDLE
home
off INSIDE
off WANT
wait !MAY
go NEXT
wire ONE.WANT LINE.WANT1
wire ONE.INSIDE LINE.INSIDE1
wire TWO.WANT LINE.WANT2
wire TWO.INSIDE LINE.INSIDE2
wire LINE.MAY1 ONE.MAY
wire LINE.MAY2 TWO.MAY
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Both get their turn**
  `MINE=copper_plate*3 OTHERS=iron_plate*3 wait=140 MIDDLE?copper_plate*3+iron_plate*3`
- **Never both inside**
  `MINE=copper_plate*3 OTHERS=iron_plate*3 wait=2 ONE.INSIDE?1 TWO.INSIDE?0 LINE.MAY2?0 wait=5 TWO.INSIDE?1 ONE.INSIDE?0 LINE.MAY1?0`

[All plans](README.md)
