# BP-109 Robot recovery routine

After a loss of current it goes home, brings back what it still holds, and goes on.

| | |
|---|---|
| Identifier | `BP-109` |
| Kind | Robots: Program of a robot |
| Required research | Stage 48, Motion |
| Works with | [Cartesian robot](../../items/electronics/cartesian_robot.md), [Electric gripper](../../items/tools/electric_gripper.md), [Push buttons](../../items/electrical/push_button_station.md) |

## What it is good for

- Every hall whose current fails now and then
- Cells that run alone at night

## Limits

It never moves by itself after a fault: somebody has to press RESET. A piece is in its hand, at its old place or at its new one, never in two of them.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
arm cartesian
use electric_gripper
place FROM any 2 -1
place TO any 2 1
input RUN 1
input RESET 2
output OK 1
output HELP 2
num MOVED
num SAVED
home
NEXT:
on OK
wait RUN
pick FROM any
put TO for 20s else NO_ROOM
set MOVED = MOVED + 1
go NEXT
NO_ROOM:
back
on HELP
pause 5s
off HELP
go NEXT
RECOVER:
home
if HOLDS
back
set SAVED = SAVED + 1
end
go NEXT
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Brings back what it held**
  `FROM=copper_plate*3 RUN=1 wait=6 HELD?copper_plate power=0 wait=2 ARM?fault OK?0 power=1 RESET=1 RUN=0 RESET=0 wait=14 FROM?3 TO?0 HELD?0 SAVED?1 OK?1`
- **Goes on after it**
  `FROM=copper_plate*3 RUN=1 wait=6 power=0 wait=2 power=1 RESET=1 RESET=0 wait=70 TO?3 FROM?0 lost?0`
- **Does not move by itself**
  `FROM=copper_plate RUN=1 wait=6 power=0 wait=2 power=1 wait=10 ARM?fault HELD?copper_plate`
- **No room at the end**
  `TO.room=0 FROM=copper_plate RUN=1 wait=33 FROM?1 HELP?1`

[All plans](README.md)
