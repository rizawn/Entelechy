# BP-241 Robotic machine tending cell

An arm loads a press, waits outside while it works, and lays what it made into a box.

| | |
|---|---|
| Identifier | `BP-241` |
| Kind | Whole works: Whole works |
| Required research | Stage 50, Arms for every task |
| Works with | [Six-axis robot](../../items/electronics/sixaxis_robot.md), [Heavy gripper](../../items/tools/heavy_gripper.md), [Electric press](../../items/manufacturing/electric_press.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Mounting rails through the night

## Limits

The arm holds the press while it reaches in and stays out while it runs. When the box is full it waits with the pieces in its hand and the press gets no more. When the current comes back the arm stands until somebody clicks it.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Sheets at a time | 2 | 1 to 10 |

## Building it

9 by 6 cells, 12 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 4 heavy machine foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 3 |
| [Feeder hopper](../../items/logistics/hopper.md) | 1 |
| [Six-axis robot](../../items/electronics/sixaxis_robot.md) | 1 |
| [Heavy gripper](../../items/tools/heavy_gripper.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 4 |
| [Control wire](../../items/materials/control_wire.md) | 16 |
| [Electric press](../../items/manufacturing/electric_press.md) | 1 |
| [Machine interface](../../items/electronics/machine_interface.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 6 |
| [Three-core cable](../../items/materials/three_core_cable.md) | 4 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill heavy_foundation 5 3 6 4
put crate SHEETS 4 0
put hopper - 4 1 south
put crate RAW 4 2
put sixaxis_robot ARM 3 3 east
fit ARM heavy_gripper
put electric_press PRESS 5 3 east recipe=mounting_rail
put machine_interface GATE 7 3 east
put crate OUT 4 4
program ARM BP-108:ARM batch=2
cable insulated_cable ARM "+ and -" GATE "+ and -"
cable control_wire GATE "RUN" ARM "IN1"
cable control_wire GATE "INPUT" ARM "IN2"
cable control_wire ARM "OUT1" GATE "STOP"
cable control_wire ARM "+" GATE "ENABLE"
put busbar BUS 8 5
cable reinforced_cable BUS "L1-L2" ARM "supply L N"
cable three_core_cable BUS PRESS
trial
site POWER BP-224 0 7
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Loads, works, empties**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ARM.RESET=1 SHEETS=steel_sheet*4 wait=250 OUT?mounting_rail*16 SHEETS?0 RAW?0 PRESS?0`
- **The current goes with the arm in the press**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ARM.RESET=1 SHEETS=steel_sheet*2 wait=12 POWER:BREAKER.on=0 wait=10 save POWER:BREAKER.on=1 wait=3 ARM.RESET=1 wait=200 OUT?mounting_rail*8 PRESS?0`

[All plans](README.md)
