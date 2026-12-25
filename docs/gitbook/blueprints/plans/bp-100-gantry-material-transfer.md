# BP-100 Gantry material transfer

Lifts heavy things over a road and only when the road is free.

| | |
|---|---|
| Identifier | `BP-100` |
| Kind | Robots: Program of a robot |
| Required research | Stage 48, Motion |
| Works with | [Gantry robot](../../items/electronics/gantry_robot.md), [Heavy gripper](../../items/tools/heavy_gripper.md), [Zone marker](../../items/electronics/zone_marker.md) |

## What it is good for

- Machine casings between two halls
- Everything too heavy for an arm

## Limits

120 kg. The zone is only kept free of other robots that claim the same number, not of people.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Number of the zone marker | 1 | 1 to 99 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
arm gantry
use heavy_gripper
place FROM any 1 -1
place TO any 4 1
zone ROAD 1
input RUN 1
output MOVES 1
num MOVED
home
NEXT:
wait RUN
pick FROM any
on MOVES
claim ROAD
put TO
free ROAD
off MOVES
set MOVED = MOVED + 1
go NEXT
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Carries heavy machines**
  `FROM=lathe*2 RUN=1 wait=60 TO?lathe*2 MOVED?2 MOVES?0`
- **Holds on without current**
  `FROM=lathe RUN=1 wait=5 HELD?lathe power=0 wait=10 HELD?lathe TO?0 lost?0`

[All plans](README.md)
