# BP-107 Robot inspection cell

One arm looks, the other sorts: good to the left, everything else to the right.

| | |
|---|---|
| Identifier | `BP-107` |
| Kind | Robots: Cell of robots and controllers |
| Required research | Stage 48, Motion |
| Works with | [Inspection robot](../../items/electronics/inspection_robot.md), [Camera](../../items/tools/camera_tool.md), [SCARA robot](../../items/electronics/scara_robot.md), [Fixture table](../../items/logistics/fixture_table.md) |

## What it is good for

- Boards before they are built in
- Goods for a customer who counts

## Limits

The camera knows whether it is the right thing and, for a board, whether its design passed its tests. It does not measure.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit EYE robot
arm inspection
use camera_tool
place TABLE any 1 0
input LOOK 1
output SEEN 1
output FINE 2
home
NEXT:
wait LOOK
look TABLE microcontroller
if GOOD
on FINE
else
off FINE
end
on SEEN
wait !LOOK
off SEEN
go NEXT
unit HAND robot
arm scara
use electric_gripper
place SOURCE any 1 -1
place TABLE any 1 0
place PASS any 1 1
place REJECT any 0 2
point AWAY 0.4 -1 1.2
input SEEN 1
input FINE 2
output LOOK 1
num PASSED
num BAD
home
NEXT:
pick SOURCE any
put TABLE
move AWAY
on LOOK
wait SEEN for 30s
if FINE
pick TABLE any
put PASS
set PASSED = PASSED + 1
else
pick TABLE any
put REJECT
set BAD = BAD + 1
end
off LOOK
wait !SEEN
go NEXT
wire HAND.LOOK EYE.LOOK
wire EYE.SEEN HAND.SEEN
wire EYE.FINE HAND.FINE
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Sorts by what it sees**
  `SOURCE=microcontroller*2+ic_and HAND.BAD?0 wait=90 PASS?microcontroller*2 REJECT?ic_and HAND.PASSED?2 HAND.BAD?1 TABLE?0`

[All plans](README.md)
