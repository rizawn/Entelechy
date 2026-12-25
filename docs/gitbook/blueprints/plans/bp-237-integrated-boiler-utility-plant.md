# BP-237 Integrated boiler utility plant

A boiler that starts from cold at one switch, keeps its water and fire, and gives steam only when it has enough.

| | |
|---|---|
| Identifier | `BP-237` |
| Kind | Whole works: Whole works |
| Required research | Stage 45, Modular controllers |
| Works with | [Industrial boiler](../../items/thermal/industrial_boiler.md), [Controller processor](../../items/electronics/plc_cpu.md), [Level sensor](../../items/electronics/level_sensor.md), [Pressure sensor](../../items/electronics/pressure_sensor.md), [Magnetic steam valve](../../items/electrical/steam_solenoid_valve.md), [Electric inserter](../../items/electrical/electric_inserter.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Steam for the works next door
- Where nobody wants to stand at the fire

## Limits

The valve lets through what one ordinary pipe carries. The arm stops at nine tenths of the pressure; the safety valve is there all the same.

## Building it

14 by 9 cells, 146 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 4 heavy machine foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Foundation](../../items/construction/foundation.md) | 118 |
| [Storage crate](../../items/logistics/crate.md) | 1 |
| [Electric inserter](../../items/electrical/electric_inserter.md) | 1 |
| [Machine interface](../../items/electronics/machine_interface.md) | 1 |
| [Industrial boiler](../../items/thermal/industrial_boiler.md) | 1 |
| [Electric pump](../../items/electrical/electric_pump.md) | 1 |
| [Control wire](../../items/materials/control_wire.md) | 57 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Fill funnel](../../items/fluids/fill_funnel.md) | 1 |
| [Level sensor](../../items/electronics/level_sensor.md) | 1 |
| [Sensor cable](../../items/electronics/sensor_cable.md) | 9 |
| [Pressure sensor](../../items/electronics/pressure_sensor.md) | 1 |
| [Magnetic steam valve](../../items/electrical/steam_solenoid_valve.md) | 1 |
| [Steam junction](../../items/thermal/steam_junction.md) | 2 |
| [Steam relief](../../items/thermal/steam_relief.md) | 1 |
| [Selector switch](../../items/electrical/selector_station.md) | 2 |
| [Controller supply](../../items/electronics/plc_supply.md) | 1 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Analog input module](../../items/electronics/plc_analog_in.md) | 1 |
| [Input module](../../items/electronics/plc_inputs.md) | 1 |
| [Relay output module](../../items/electronics/plc_relays.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 28 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 1 |
| [Two-pole breaker](../../items/electrical/line_breaker.md) | 1 |
| [Wall terminal](../../items/power/wall_terminal.md) | 1 |
| [Control transformer](../../items/electrical/control_transformer.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill heavy_foundation 2 4 3 5
fill foundation 0 0 13 3
fill foundation 0 4 1 7
fill foundation 4 4 13 8
fill foundation 2 6 3 7
put crate COAL 0 4
put electric_inserter ARM 1 4 west reach=1
put machine_interface GATE 1 5
put industrial_boiler BOILER 3 4 east
put electric_pump FEED 3 3 south
put water_tank TANK 3 2
put fill_funnel FUNNEL 3 1
put level_sensor LEVEL 2 6
put pressure_sensor PRESSURE 3 6
put steam_solenoid_valve VALVE 4 4 east
put steam_junction LINE 5 4
put steam_relief SAFETY 5 3
put steam_junction OUT 6 4
put selector_station START 6 6 on=off
put selector_station STOP 7 6 on=off
put plc_supply SUPPLY 4 8 north
put plc_cpu CPU 5 8 north
put plc_analog_in READINGS 6 8 north
put plc_inputs INPUTS 7 8 north
put plc_relays RELAYS 8 8 north
put hmi_panel PANEL 9 8 north
program CPU BP-091 water=60 steam=70
put line_breaker MAINS 9 1 on=on
put wall_terminal BAR 7 2
put control_transformer SMALL 9 3
cable insulated_cable MAINS load BAR
cable insulated_cable BAR "1-2" SUPPLY "supply L N"
cable insulated_cable BAR "1-2" SMALL "230 V"
cable insulated_cable BAR "1-2" ARM
cable sensor_cable LEVEL READINGS "+, - and 1"
cable sensor_cable PRESSURE READINGS "+, - and 2"
cable control_wire INPUTS "+" START "11"
cable control_wire START "14" INPUTS "1"
cable control_wire INPUTS "+" STOP "11"
cable control_wire STOP "14" INPUTS "2"
cable control_wire BAR "1" RELAYS "K1"
cable control_wire RELAYS "K1'" FEED "L"
cable control_wire FEED "N" BAR "2"
cable control_wire INPUTS "+" RELAYS "K2"
cable insulated_cable RELAYS "+ and -" GATE "+ and -"
cable control_wire RELAYS "K2'" GATE "ENABLE"
cable control_wire SMALL "2U" RELAYS "K3"
cable control_wire RELAYS "K3'" VALVE "A1"
cable control_wire VALVE "A2" SMALL "2V"
trial
put steam_engine ENGINE 8 4 east
fill load 9 4 11 4 east
site POWER BP-224 0 10
put lighting_transformer T230 11 8
cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
cable reinforced_cable T230 "230 V" MAINS line

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **From cold to steam**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=200 COAL=coal*40 wait=150 CPU.UP?0 ENGINE.rpm?0 START.on=1 wait=400 ENGINE.rpm?>50 CPU.ON_LINE?1 BOILER.water?>50 COAL?<coal*40`
- **Too little water, then enough**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=200 COAL=coal*40 wait=150 START.on=1 wait=300 CPU.ON_LINE?1 TANK.water=0 BOILER.water=15 wait=2 CPU.DRY?1 CPU.FUEL?0 TANK.water=200 wait=60 CPU.DRY?0 BOILER.water?>50 wait=100 ENGINE.rpm?>50`
- **Stopped by hand and started again**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=200 COAL=coal*40 wait=150 START.on=1 wait=300 STOP.on=1 START.on=0 wait=60 ENGINE.rpm?<20 CPU.STEAM?0 STOP.on=0 START.on=1 wait=100 ENGINE.rpm?>50`

[All plans](README.md)
