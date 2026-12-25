# BP-110 Integrated controller and robot production cell

A whole cell: a controller that leads, an arm that builds, another that brings and stacks.

| | |
|---|---|
| Identifier | `BP-110` |
| Kind | Robots: Cell of robots and controllers |
| Required research | Stage 48, Motion |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Input module](../../items/electronics/plc_inputs.md), [Output module](../../items/electronics/plc_outputs.md), [Operator screen](../../items/electronics/hmi_panel.md), [SCARA robot](../../items/electronics/scara_robot.md), [Six-axis robot](../../items/electronics/sixaxis_robot.md), [Assembly station](../../items/manufacturing/assembly_station.md) |

## What it is good for

- Cooled regulators from parts to pallet
- The pattern for every cell after it

## Limits

Stops after the piece it is working on. Every part is in a store, a hand, a machine or finished. After a restart of the world it goes on where it was.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces in a lot | 3 | 1 to 20 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
unit LINE plc
in READY 1.1
in DONE 1.2
in STACKED 1.3
out BUILD 2.1
out TAKE 2.2
key START "Start a lot"
key HALT "Stop after this piece"
num MADE
bit RUN
bit WAITS
RUN set if START & READY
MADE = 0 if rise(START) & !RUN
RUN reset if HALT | MADE >= 3
BUILD set if RUN & READY & !WAITS & !TAKE
BUILD reset if !READY
TAKE set if DONE
WAITS set if DONE
MADE = MADE + 1 if rise(STACKED)
TAKE reset if STACKED
WAITS reset if STACKED
alarm SLOW if RUN & T_SLOW "A piece takes too long"
T_SLOW on 120s if RUN & !STACKED
show MADE "Made of this lot"
lamp RUN "Works"
unit STATION machine robot_assemble_cooled_regulator
unit BUILDER robot
arm scara
use vacuum_gripper
place PARTS any 1 -1
place STATION assembly_station 1 1
place RACK tool_rack 0 2
input GO 1
input GONE 2
output READY 1
output DONE 2
home
NEXT:
on READY
wait GO
off READY
change vacuum_gripper at RACK
pick PARTS voltage_regulator x 2
put STATION
pick PARTS heat_sink
put STATION
pick PARTS thermal_pad
put STATION
change assembly_tool at RACK
work STATION
change vacuum_gripper at RACK
on DONE
wait GONE
off DONE
go NEXT
unit STACKER robot
arm sixaxis
use electric_gripper
place STATION assembly_station 1 -1
place PALLET any 1 1
input GO 1
output STACKED 1
home
NEXT:
wait GO
pick STATION cooled_regulator
put PALLET
on STACKED
wait !GO
off STACKED
go NEXT
wire BUILDER.READY LINE.READY
wire BUILDER.DONE LINE.DONE
wire STACKER.STACKED LINE.STACKED
wire LINE.BUILD BUILDER.GO
wire LINE.TAKE STACKER.GO
wire STACKER.STACKED BUILDER.GONE
```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Makes a lot and stops**
  `RACK=assembly_tool PARTS.room=2000 PARTS=voltage_regulator*6+heat_sink*3+thermal_pad*3 wait=5 LINE.START^ wait=165 PALLET?cooled_regulator*3 PARTS?0 LINE.MADE?3 LINE.RUN?0`
- **Goes on after saving**
  `RACK=assembly_tool PARTS=voltage_regulator*2+heat_sink+thermal_pad wait=5 LINE.START^ wait=8 save wait=60 PALLET?cooled_regulator PARTS?0`
- **Stops after the piece**
  `RACK=assembly_tool PARTS.room=2000 PARTS=voltage_regulator*8+heat_sink*4+thermal_pad*4 wait=5 LINE.START^ wait=8 LINE.HALT^ wait=70 PALLET?1 LINE.RUN?0`

[All plans](README.md)
