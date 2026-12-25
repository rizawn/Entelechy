# BP-097 SCARA assembly cell

One quick arm fetches the parts, changes its tool and puts them together.

| | |
|---|---|
| Identifier | `BP-097` |
| Kind | Robots: Cell of robots and controllers |
| Required research | Stage 48, Motion |
| Works with | [SCARA robot](../../items/electronics/scara_robot.md), [Assembly station](../../items/manufacturing/assembly_station.md), [Tool rack](../../items/logistics/tool_rack.md), [Vacuum gripper](../../items/tools/vacuum_gripper.md), [Assembly tool](../../items/tools/assembly_tool.md) |

## What it is good for

- Small parts for boards
- Everything an assembler makes, without an assembler

## Limits

6 kg, 2.1 m around. It uses exactly what the recipe asks. When a part is missing longer than the time allowed it stops with a fault and keeps what it holds.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds it waits for a part | 60 | 10 to 600 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit STATION machine robot_assemble_cooled_regulator
unit ARM robot
arm scara
use vacuum_gripper
place REGULATORS any 1 -1
place SINKS any 2 0
place PADS any 0 -2
place STATION assembly_station 1 1
place RACK tool_rack 0 2
place FINISHED any 1 0
input RUN 1
output READY 1
num MADE
home
NEXT:
on READY
wait RUN
off READY
change vacuum_gripper at RACK
pick REGULATORS voltage_regulator x 2 for 60s
put STATION
pick SINKS heat_sink for 60s
put STATION
pick PADS thermal_pad for 60s
put STATION
change assembly_tool at RACK
work STATION for 60s
change vacuum_gripper at RACK
pick STATION cooled_regulator for 60s
put FINISHED
set MADE = MADE + 1
go NEXT
RECOVER:
home
go NEXT
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Puts one together**
  `RACK=assembly_tool REGULATORS=voltage_regulator*4 SINKS=heat_sink*2 PADS=thermal_pad*2 ARM.RUN=1 wait=8 ARM.RUN=0 wait=80 FINISHED?cooled_regulator REGULATORS?2 SINKS?1 PADS?1 ARM.READY?1 ARM.MADE?1`
- **A missing part is a fault, not a guess**
  `RACK=assembly_tool REGULATORS=voltage_regulator*2 ARM.RUN=1 wait=90 ARM?fault FINISHED?0`

[All plans](README.md)
