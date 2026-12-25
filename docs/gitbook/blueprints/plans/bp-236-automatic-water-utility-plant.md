# BP-236 Automatic water utility plant

Keeps a works in water by itself: river pump, raw tank, valve, two service pumps and a controller that looks after them.

| | |
|---|---|
| Identifier | `BP-236` |
| Kind | Whole works: Whole works |
| Required research | Stage 45, Modular controllers |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Electric pump](../../items/electrical/electric_pump.md), [Solenoid valve](../../items/electrical/solenoid_valve.md), [Level sensor](../../items/electronics/level_sensor.md), [Flow sensor](../../items/electronics/flow_sensor.md), [Float switch](../../items/electrical/float_switch.md) |

## What it is good for

- Water for boilers, washers and growers
- The town side of a river works

## Limits

The river pump hangs on a float switch and needs no controller. When no water comes the service pumps stop and try again after a rest. 230 volts, half a kilowatt.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Fill below, percent | 50 | 20 to 70 |
| Full at, percent | 85 | 72 to 95 |

## Building it

11 by 7 cells, 24 pieces, on the bank of a river.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Water intake](../../items/fluids/water_intake.md) | 1 |
| [Electric pump](../../items/electrical/electric_pump.md) | 3 |
| [Control wire](../../items/materials/control_wire.md) | 59 |
| [Water tank](../../items/fluids/water_tank.md) | 3 |
| [Solenoid valve](../../items/electrical/solenoid_valve.md) | 1 |
| [Water junction](../../items/fluids/fluid_junction.md) | 2 |
| [Level sensor](../../items/electronics/level_sensor.md) | 2 |
| [Sensor cable](../../items/electronics/sensor_cable.md) | 28 |
| [Position sensor](../../items/electronics/position_sensor.md) | 1 |
| [Flow sensor](../../items/electronics/flow_sensor.md) | 1 |
| [Float switch](../../items/electrical/float_switch.md) | 1 |
| [Controller supply](../../items/electronics/plc_supply.md) | 1 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Analog input module](../../items/electronics/plc_analog_in.md) | 1 |
| [Input module](../../items/electronics/plc_inputs.md) | 1 |
| [Relay output module](../../items/electronics/plc_relays.md) | 1 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 1 |
| [Two-pole breaker](../../items/electrical/line_breaker.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 9 |
| [Wall terminal](../../items/power/wall_terminal.md) | 1 |
| [Control transformer](../../items/electrical/control_transformer.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
ground river
put water_intake - 2 0
put electric_pump RIVER 2 1 south
put water_tank SOURCE 2 2
put solenoid_valve VALVE 2 3 south
put fluid_junction - 2 4
put fluid_junction - 3 4
put electric_pump PUMP1 2 5 south
put electric_pump PUMP2 3 5 south
put water_tank TANK 2 6
put water_tank TANK2 3 6
put level_sensor SOURCE_LEVEL 1 2
put position_sensor VALVE_POSITION 1 3
put flow_sensor FLOW 1 5
put level_sensor LEVEL 1 6
put float_switch FLOAT 3 2
put plc_supply SUPPLY 5 5 north
put plc_cpu CPU 6 5 north
put plc_analog_in READINGS 7 5 north
put plc_inputs INPUTS 8 5 north
put plc_relays RELAYS 9 5 north
put hmi_panel PANEL 10 5 north
program CPU BP-090 low=50 high=85 rest=20
put line_breaker MAINS 5 1 on=on
put wall_terminal BAR 7 2
put control_transformer SMALL 9 2
cable insulated_cable MAINS load BAR
cable insulated_cable BAR "1-2" SUPPLY "supply L N"
cable insulated_cable BAR "1-2" SMALL "230 V"
cable control_wire BAR "1" FLOAT "11"
cable control_wire FLOAT "12" RIVER "L"
cable control_wire RIVER "N" BAR "2"
cable sensor_cable SOURCE_LEVEL READINGS "+, - and 1"
cable sensor_cable LEVEL READINGS "+, - and 2"
cable sensor_cable FLOW READINGS "+, - and 3"
cable sensor_cable VALVE_POSITION INPUTS "+, - and 1"
cable control_wire SMALL "2U" RELAYS "K1"
cable control_wire RELAYS "K1'" VALVE "A1"
cable control_wire VALVE "A2" SMALL "2V"
cable control_wire BAR "1" RELAYS "K2"
cable control_wire RELAYS "K2'" PUMP1 "L"
cable control_wire PUMP1 "N" BAR "2"
cable control_wire BAR "1" RELAYS "K3"
cable control_wire RELAYS "K3'" PUMP2 "L"
cable control_wire PUMP2 "N" PUMP1 "N"
trial
site POWER BP-224 0 8
put lighting_transformer T230 10 7
cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
cable reinforced_cable T230 "230 V" MAINS line

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Keeps the tank between its marks**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=600 TANK.water?>95 CPU.PUMP1?0 BOOK.drawn_water?>0.1 TANK.water=90 wait=3 CPU.PUMP1?1 wait=200 TANK.water?>95`
- **The raw tank is empty: no pump runs dry**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=300 MAINS.on=1 TANK.water?>50 FLOAT.set=0 SOURCE.water=5 TANK.water=50 wait=1 CPU.PUMP1?0 wait=400 TANK.water?>70`
- **The mains fail and come back**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=100 MAINS.on=0 wait=60 PUMP1.rpm?<2 VALVE.volts?0 MAINS.on=1 wait=500 TANK.water?>95`
- **Saved**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 save wait=400 TANK.water?>95`

[All plans](README.md)
