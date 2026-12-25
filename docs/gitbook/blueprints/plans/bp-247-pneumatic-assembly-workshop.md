# BP-247 Pneumatic assembly workshop

Air holds a plate while it is drilled and shoves the pieces on to the bench where frames are put together.

| | |
|---|---|
| Identifier | `BP-247` |
| Kind | Whole works: Whole works |
| Required research | Stage 58, Air that works |
| Works with | [Air compressor](../../items/power/air_compressor.md), [Air tank](../../items/power/air_tank.md), [Air clamp](../../items/power/air_clamp.md), [Air pusher](../../items/power/air_pusher.md), [Air valve](../../items/power/air_valve.md), [Electric drill press](../../items/manufacturing/electric_drill_press.md), [Electric assembler](../../items/manufacturing/electric_assembler.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Frames for machines
- Light work that has to be held

## Limits

The drill turns only while the clamp is tight. The compressor runs when the tank wants it, not all day; without air everything stands and nothing is spoiled.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Compressor starts below, percent of 10 bar | 50 | 40 to 60 |

## Building it

9 by 10 cells, 54 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 4 concrete foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Foundation](../../items/construction/foundation.md) | 23 |
| [Storage crate](../../items/logistics/crate.md) | 2 |
| [Feeder hopper](../../items/logistics/hopper.md) | 3 |
| [Electric drill press](../../items/manufacturing/electric_drill_press.md) | 1 |
| [Air clamp](../../items/power/air_clamp.md) | 1 |
| [Sensor cable](../../items/electronics/sensor_cable.md) | 45 |
| [Machine interface](../../items/electronics/machine_interface.md) | 2 |
| [Control wire](../../items/materials/control_wire.md) | 22 |
| [Air pusher](../../items/power/air_pusher.md) | 1 |
| [Electric assembler](../../items/manufacturing/electric_assembler.md) | 1 |
| [Component feeder](../../items/logistics/component_feeder.md) | 1 |
| [Air compressor](../../items/power/air_compressor.md) | 1 |
| [Air hose](../../items/materials/air_hose.md) | 25 |
| [Air tank](../../items/power/air_tank.md) | 1 |
| [Air service unit](../../items/power/air_service_unit.md) | 1 |
| [Air junction](../../items/power/air_junction.md) | 1 |
| [Air valve](../../items/power/air_valve.md) | 2 |
| [Pressure transmitter](../../items/power/pressure_transmitter.md) | 1 |
| [Controller supply](../../items/electronics/plc_supply.md) | 1 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Input module](../../items/electronics/plc_inputs.md) | 1 |
| [Analog input module](../../items/electronics/plc_analog_in.md) | 1 |
| [Output module](../../items/electronics/plc_outputs.md) | 1 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 10 |
| [Three-core cable](../../items/materials/three_core_cable.md) | 5 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 16 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill concrete_foundation 5 3 6 4
fill foundation 0 2 4 4
fill foundation 5 2 6 2
fill foundation 7 2 8 4
put crate PLATES 0 3
put hopper - 1 3 east
put electric_drill_press DRILL 2 3 east recipe=drill_plate
put air_clamp CLAMP 2 2 south
put machine_interface GATE1 2 4 south
put hopper BETWEEN 3 3 east
put machine_interface GATE2 3 2 north
put air_pusher PUSHER 4 3 east
put electric_assembler BENCH 5 3 east recipe=assemble_frame
put component_feeder PARTS 5 2
put hopper - 7 3 east
put crate FRAMES 8 3
put air_compressor COMPRESSOR 0 6
put air_tank TANK 1 6
put air_service_unit SERVICE 2 6
put air_junction LINE 3 6
put air_valve HOLD 4 6
put air_valve SHOVE 5 6
put pressure_transmitter BAR 1 7
cable air_hose COMPRESSOR "P" TANK "P"
cable air_hose TANK "P" BAR "P"
cable air_hose TANK "P" SERVICE "IN"
cable air_hose SERVICE "OUT" LINE "1"
cable air_hose LINE "2" HOLD "P"
cable air_hose LINE "3" SHOVE "P"
cable air_hose HOLD "A" CLAMP "A"
cable air_hose HOLD "B" CLAMP "B"
cable air_hose SHOVE "A" PUSHER "A"
cable air_hose SHOVE "B" PUSHER "B"
put plc_supply SUPPLY 1 9 north
put plc_cpu CPU 2 9 north
put plc_inputs INPUTS 3 9 north
put plc_analog_in READINGS 4 9 north
put plc_outputs OUTPUTS 5 9 north
put hmi_panel PANEL 6 9 north
program CPU
in TIGHT 1.1
in THERE 1.2
in RUNS 1.3
in HOME 1.4
in END 1.5
in WAITS 1.6
in BAR 2.1 analog
out PUMP 3.1
out HOLD 3.2
out DRILL 3.3
out SHOVE 3.4
switch ON "On"
num STROKES
PUMP set if ON & BAR < 50%
PUMP reset if BAR > 75% | !ON
REST on 2s if !THERE & !RUNS
HOLD = ON & !REST
DRILL = ON & TIGHT
num EMPTY_ONES
EMPTY_ONES = EMPTY_ONES + 1 if rise(END)
EMPTY_ONES = 0 if WAITS | RUNS
STUCK on 8s if SHOVE
SHOVE set if ON & EMPTY_ONES < 8 & HOME & BAR > 35%
SHOVE reset if END | STUCK | !ON
STROKES = STROKES + 1 if rise(END)
LATE on 60s if HOLD & !TIGHT
alarm NO_GRIP if LATE "The clamp does not get tight: is there air?"
show STROKES "Pieces shoved"
show BAR "Air"
done
cable sensor_cable CLAMP "+, - and TIGHT" INPUTS "+, - and 1"
cable sensor_cable GATE1 "+, - and INPUT" INPUTS "+, - and 2"
cable control_wire GATE1 "RUN" INPUTS "3"
cable sensor_cable PUSHER "+, - and HOME" INPUTS "+, - and 4"
cable control_wire PUSHER "END" INPUTS "5"
cable sensor_cable GATE2 "+, - and INPUT" INPUTS "+, - and 6"
cable control_wire GATE1 "+" GATE2 "ENABLE"
cable sensor_cable BAR READINGS "+, - and 1"
cable sensor_cable COMPRESSOR "sensor at ON" OUTPUTS "+, - and 1"
cable sensor_cable HOLD "+, - and A" OUTPUTS "+, - and 2"
cable control_wire OUTPUTS "3" GATE1 "ENABLE"
cable sensor_cable SHOVE "+, - and A" OUTPUTS "+, - and 4"
put busbar BUS 8 6
put lighting_transformer SMALL 8 8
cable reinforced_cable BUS "L1-L2" COMPRESSOR "supply L N"
cable three_core_cable BUS BENCH
cable reinforced_cable BUS "L2-L3" SMALL "400 V"
cable insulated_cable SMALL "230 V" SUPPLY "supply L N"
cable insulated_cable SMALL "230 V" DRILL
trial
site POWER BP-224 0 11 units=2
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Drilled, shoved, put together**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 CPU.ON=1 PLATES=steel_plate*2 PARTS=i_beam*8+steel_bolt*8 wait=450 FRAMES?steel_frame*4 PLATES?0 CPU.NO_GRIP?0`
- **No air, no work**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 PLATES=steel_plate*2 PARTS=i_beam*4+steel_bolt*4 wait=60 FRAMES?0 CPU.ON=1 wait=400 FRAMES?steel_frame*2`

[All plans](README.md)
