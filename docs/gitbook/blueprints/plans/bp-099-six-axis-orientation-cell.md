# BP-099 Six-axis orientation cell

Turns every piece the right way in the air before it goes into the machine through its door.

| | |
|---|---|
| Identifier | `BP-099` |
| Kind | Robots: Program of a robot |
| Required research | Stage 48, Motion |
| Works with | [Six-axis robot](../../items/electronics/sixaxis_robot.md), [Electric gripper](../../items/tools/electric_gripper.md) |

## What it is good for

- Machines that want a part one way round
- Reaching in from the side

## Limits

20 kg, 2.4 m around. An arm that would have to bend further than its joints go says so when the program is written.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Degrees the piece is turned | 90 | -180 to 180 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
arm sixaxis
use electric_gripper
place BELT any 1 -1
place MACHINE machine 2 0
place REJECT any 0 -1
point ABOVE 1.2 0 1.4
point TURNED 1.2 0 1.4 tilt 90 turn 90
input READY 1
output LOADED 1
home
NEXT:
wait READY
pick BELT any
move ABOVE
move TURNED
put MACHINE for 10s else REFUSED
pulse LOADED
go NEXT
REFUSED:
move ABOVE
put REJECT
go NEXT
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Turns and loads**
  `MACHINE.is=machine BELT=steel_plate*2 READY=1 wait=30 MACHINE?2 BELT?0`
- **What the machine refuses goes aside**
  `MACHINE.is=machine MACHINE.room=0 BELT=steel_plate READY=1 wait=40 REJECT?1 MACHINE?0`

[All plans](README.md)
