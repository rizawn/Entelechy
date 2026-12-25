# BP-106 Robot PCB placement program

Puts the parts of a board onto it, each exactly once, and solders it.

| | |
|---|---|
| Identifier | `BP-106` |
| Kind | Robots: Cell of robots and controllers |
| Required research | Stage 48, Motion |
| Works with | [SCARA robot](../../items/electronics/scara_robot.md), [Assembly station](../../items/manufacturing/assembly_station.md), [Vacuum gripper](../../items/tools/vacuum_gripper.md), [Assembly tool](../../items/tools/assembly_tool.md), [Tool rack](../../items/logistics/tool_rack.md) |

## What it is good for

- Input boards for controllers
- Boards in small numbers without a placing machine

## Limits

Every part on the board came out of a feeder: what is counted as used is gone there. A missing part stops it before the board is soldered.

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit BENCH machine robot_assemble_input_board
unit ARM robot
arm scara
use vacuum_gripper
place BOARDS any 1 -1
place CHIPS any 2 0
place GATES any 0 -2
place PASTE any 0 -1
place BENCH assembly_station 1 1
place RACK tool_rack 0 2
place OUT any 1 0
output SHORT 1
num PLACED
home
NEXT:
pick BOARDS copper_clad_board
put BENCH
pick PASTE solder_paste for 20s else LACKS
put BENCH
pick CHIPS isolator_chip x 4 for 20s else LACKS
put BENCH
set PLACED = PLACED + 4
pick GATES ic_schmitt x 2 for 20s else LACKS
put BENCH
set PLACED = PLACED + 2
change assembly_tool at RACK
work BENCH for 20s else LACKS
change vacuum_gripper at RACK
pick BENCH input_board
put OUT
go NEXT
LACKS:
on SHORT
fail "a part is missing"
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Every part is used once**
  `RACK=assembly_tool BOARDS=copper_clad_board CHIPS=isolator_chip*8 GATES=ic_schmitt*4 PASTE=solder_paste*2 wait=90 OUT?input_board CHIPS?4 GATES?2 PASTE?1 BOARDS?0 ARM.PLACED?6 BENCH?0 BENCH.in?0`
- **Stops before it solders rubbish**
  `RACK=assembly_tool BOARDS=copper_clad_board CHIPS=isolator_chip*4 PASTE=solder_paste wait=60 ARM?fault OUT?0`

[All plans](README.md)
