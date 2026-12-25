# BP-210 Custom machine manufacturing cell

A mill makes the plates, a robot brings them, and at the assembly bench stands the next machine.

| | |
|---|---|
| Identifier | `BP-210` |
| Kind | Machines of your own: Machine of one's own |
| Required research | Stage 62, Machines of your own |
| Works with | [Machine assembly bench](../../items/manufacturing/machine_bench.md), [Machine stand](../../items/power/machine_stand.md), [CNC mill](../../items/manufacturing/cnc_mill.md), [Four-axis robot](../../items/electronics/palletizer_robot.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Machines that make machines

## Limits

It makes the plates itself; rails, bolts, contacts and the switch box have to be brought to the bench. Nothing is made while the last machine still stands there.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit M mill
block steel 204 124 12
make plate steel width=200 height=120 thickness=10 holes=4 hole=9 edge=20
from IN
to TRAY
tool 1 end_mill
tool 2 twist_drill
clamp
T1
face 2
outline 200 120 10
T2
hole 20 20 9 10
hole 180 20 9 10
hole 20 100 9 10
hole 180 100 9 10
release
unit BENCH machine machine_stand
unit ARM robot
arm fouraxis
use heavy_gripper
place TRAY any 2 -1
place BENCH any 2 1
place OUT any 2 0
input GO 1
home
NEXT:
wait GO
pick TRAY machine_plate for 5s else CLEAR
put BENCH
go NEXT
CLEAR:
pick BENCH machine_stand for 2s else NEXT
put OUT
go NEXT
unit C plc
in GO 1.1
in READY 1.2
in ALARM 3.1 analog
out START 2.1
out ROBOT 2.2
out FAULT 2.3
START = GO & READY
ROBOT = GO
FAULT = ALARM > 1
wire STAND.IN1 C.GO
wire M.READY C.READY
wire M.ALARM C.ALARM
wire C.START M.START
wire C.ROBOT ARM.GO
wire C.FAULT STAND.OUT2
wire BENCH.RUN STAND.OUT1

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A second machine**
  `IN=steel_stock*8 BENCH=frame_rail*8+electrical_enclosure+coined_contact*8+steel_bolt*16 STAND.IN1=1 wait=900 OUT?machine_stand*1 IN?0`

[All plans](README.md)
