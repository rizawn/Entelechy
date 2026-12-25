# BP-240 Robotic PCB assembly line

An arm lays every part on its board, changes its tool and solders it. Boards fall in on one side and leave on the other.

| | |
|---|---|
| Identifier | `BP-240` |
| Kind | Whole works: Whole works |
| Required research | Stage 50, Arms for every task |
| Works with | [SCARA robot](../../items/electronics/scara_robot.md), [Assembly station](../../items/manufacturing/assembly_station.md), [Tool rack](../../items/logistics/tool_rack.md), [Vacuum gripper](../../items/tools/vacuum_gripper.md), [Assembly tool](../../items/tools/assembly_tool.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Input boards for controllers
- Other boards after a change of the program and of the bench

## Limits

It makes input boards. What it lays on the board is gone from the box it came from. When a part is missing it waits with the board half done, calls, and goes on when the part is there; nothing is thrown away. When the current comes back the arm stands until somebody clicks it.

## Building it

10 by 7 cells, 16 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 6 |
| [Feeder hopper](../../items/logistics/hopper.md) | 1 |
| [SCARA robot](../../items/electronics/scara_robot.md) | 1 |
| [Vacuum gripper](../../items/tools/vacuum_gripper.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 15 |
| [Assembly station](../../items/manufacturing/assembly_station.md) | 1 |
| [Tool rack](../../items/logistics/tool_rack.md) | 1 |
| [Assembly tool](../../items/tools/assembly_tool.md) | 1 |
| [Controller supply](../../items/electronics/plc_supply.md) | 1 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Input module](../../items/electronics/plc_inputs.md) | 1 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 1 |
| [Two-pole breaker](../../items/electrical/line_breaker.md) | 1 |
| [Wall terminal](../../items/power/wall_terminal.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put crate BLANKS 4 0
put hopper - 4 1 south
put crate BOARDS 4 2
put crate PASTE 3 2
put crate GATES 3 1
put crate CHIPS 5 3
put scara_robot ARM 3 3 east
fit ARM vacuum_gripper
put crate OUT 4 3
put assembly_station BENCH 4 4 recipe=robot_assemble_input_board
put tool_rack RACK 3 5
fit RACK assembly_tool
program ARM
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
num MADE
num STAGE
home
NEXT:
if STAGE == 0
pick BOARDS copper_clad_board
put BENCH
set STAGE = 1
end
if STAGE == 1
pick PASTE solder_paste for 5s else LACKS
off SHORT
put BENCH
set STAGE = 2
end
if STAGE >= 2 & STAGE < 6
pick CHIPS isolator_chip for 5s else LACKS
off SHORT
put BENCH
set STAGE = STAGE + 1
go NEXT
end
if STAGE >= 6 & STAGE < 8
pick GATES ic_schmitt for 5s else LACKS
off SHORT
put BENCH
set STAGE = STAGE + 1
go NEXT
end
if STAGE == 8
change assembly_tool at RACK
work BENCH
set STAGE = 9
end
change vacuum_gripper at RACK
pick BENCH input_board
put OUT
set MADE = MADE + 1
set STAGE = 0
go NEXT
LACKS:
on SHORT
go NEXT
RECOVER:
home
if HOLDS
back
end
go NEXT
done
put plc_supply SUPPLY 6 6 north
put plc_cpu CPU 7 6 north
put plc_inputs INPUTS 8 6 north
put hmi_panel PANEL 9 6 north
program CPU
in LACKS 1.1
num TIMES
TIMES = TIMES + 1 if rise(LACKS)
show TIMES "Times a part was missing"
alarm SHORT if LACKS "A part is missing at the arm"
done
cable insulated_cable ARM "OUT1 and -" INPUTS "1 and -"
put line_breaker MAINS 7 2 on=on
put wall_terminal BAR 6 4
cable insulated_cable MAINS load BAR
cable insulated_cable BAR "1-2" ARM "supply L N"
cable insulated_cable BAR "1-2" SUPPLY "supply L N"
trial
site POWER BP-224 0 8
put lighting_transformer T230 11 7
cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
cable reinforced_cable T230 "230 V" MAINS line

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Every part once**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ARM.RESET=1 BLANKS=copper_clad_board*2 CHIPS=isolator_chip*8 GATES=ic_schmitt*4 PASTE=solder_paste*3 wait=200 OUT?input_board*2 CHIPS?0 GATES?0 PASTE?solder_paste*1 BLANKS?0 BOARDS?0 CPU.LACKS?0`
- **A part is missing and comes**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ARM.RESET=1 BLANKS=copper_clad_board*1 CHIPS=isolator_chip*3 GATES=ic_schmitt*2 PASTE=solder_paste*1 wait=60 OUT?0 CPU.LACKS?1 CHIPS=isolator_chip*1 wait=60 OUT?input_board*1 CPU.LACKS?0`
- **The current goes with a part in the hand**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ARM.RESET=1 BLANKS=copper_clad_board*1 CHIPS=isolator_chip*4 GATES=ic_schmitt*2 PASTE=solder_paste*1 wait=14 MAINS.on=0 wait=10 save MAINS.on=1 wait=3 ARM.RESET=1 wait=100 OUT?input_board*1 CHIPS?0 GATES?0 PASTE?0`

[All plans](README.md)
