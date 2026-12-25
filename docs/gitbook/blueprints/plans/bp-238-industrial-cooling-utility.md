# BP-238 Industrial cooling utility

Cools a big engine's steam back into water with a tower, pumps the water home, and stops both when there is nothing to cool.

| | |
|---|---|
| Identifier | `BP-238` |
| Kind | Whole works: Whole works |
| Required research | Stage 45, Modular controllers |
| Works with | [Condenser](../../items/thermal/condenser.md), [Forced cooler](../../items/electrical/cooling_tower.md), [Electric pump](../../items/electrical/electric_pump.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Behind every big engine and turbine
- Where water is scarce

## Limits

One tower takes 24 kilowatts besides the 6 of the condenser. The boiler here is the heat load: put your own engine in its place.

## Building it

9 by 9 cells, 92 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 45 heavy machine foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Foundation](../../items/construction/foundation.md) | 27 |
| [Storage crate](../../items/logistics/crate.md) | 1 |
| [Feeder hopper](../../items/logistics/hopper.md) | 1 |
| [Industrial boiler](../../items/thermal/industrial_boiler.md) | 1 |
| [Steam main junction](../../items/thermal/steam_main_junction.md) | 1 |
| [Industrial steam engine](../../items/power/industrial_engine.md) | 1 |
| [Condenser](../../items/thermal/condenser.md) | 1 |
| [Forced cooler](../../items/electrical/cooling_tower.md) | 1 |
| [Control wire](../../items/materials/control_wire.md) | 30 |
| [Electric pump](../../items/electrical/electric_pump.md) | 1 |
| [Water junction](../../items/fluids/fluid_junction.md) | 1 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Fill funnel](../../items/fluids/fill_funnel.md) | 1 |
| [Level sensor](../../items/electronics/level_sensor.md) | 1 |
| [Sensor cable](../../items/electronics/sensor_cable.md) | 10 |
| [Pressure sensor](../../items/electronics/pressure_sensor.md) | 1 |
| [Controller supply](../../items/electronics/plc_supply.md) | 1 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Analog input module](../../items/electronics/plc_analog_in.md) | 1 |
| [Relay output module](../../items/electronics/plc_relays.md) | 1 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 1 |
| [Two-pole breaker](../../items/electrical/line_breaker.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 8 |
| [Wall terminal](../../items/power/wall_terminal.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill heavy_foundation 0 1 8 5
fill foundation 0 6 8 8
put crate COAL 0 4
put hopper - 1 4 east
put industrial_boiler BOILER 3 4 east
put steam_main_junction STEAM 4 4
put industrial_engine ENGINE 7 4 east set=3
put condenser CONDENSER 5 3
put cooling_tower TOWER 5 2
put electric_pump RETURN 4 3 west
put fluid_junction - 3 3
put water_tank TANK 3 2
put fill_funnel FUNNEL 3 1
put level_sensor WATER 6 3
put pressure_sensor PRESSURE 4 5
put plc_supply SUPPLY 1 8 north
put plc_cpu CPU 2 8 north
put plc_analog_in READINGS 3 8 north
put plc_relays RELAYS 4 8 north
put hmi_panel PANEL 5 8 north
program CPU
in WATER 1.1 analog
in STEAM 1.2 analog
out COOLER 2.1
out RETURN 2.2
bit HOT
HOT set if STEAM > 20% | !valid(STEAM)
HOT reset if valid(STEAM) & STEAM < 10%
COOLER = HOT
RETURN set if WATER > 20%
RETURN reset if WATER < 5% | !valid(WATER)
STUCK on 60s if WATER > 90%
show WATER "Water won back"
show STEAM "Steam"
lamp COOLER "Tower"
lamp RETURN "Return pump"
alarm FULL if STUCK "The water does not flow back"
done
cable sensor_cable WATER READINGS "+, - and 1"
cable sensor_cable PRESSURE READINGS "+, - and 2"
put line_breaker MAINS 7 7 on=on
put wall_terminal BAR 7 6
cable insulated_cable MAINS load BAR
cable insulated_cable BAR "1-2" SUPPLY "supply L N"
cable control_wire BAR "1" RELAYS "K1"
cable control_wire RELAYS "K1'" TOWER "L"
cable control_wire TOWER "N" BAR "2"
cable control_wire BAR "1" RELAYS "K2"
cable control_wire RELAYS "K2'" RETURN "L"
cable control_wire RETURN "N" BAR "2"
trial
fill heavy_foundation 9 4 17 4
put industrial_flywheel - 8 4 east
fill load 9 4 16 4 east
site POWER BP-224 0 9
put lighting_transformer T230 10 8
cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
cable reinforced_cable T230 "230 V" MAINS line

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Cools and brings the water home**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=100 COAL=coal*20 BOILER.water=120 wait=800 TOWER.watts?>450 ENGINE.rpm?>140 BOOK.condensed?>0.006 CONDENSER.water?<9 TANK.water?>95 BOILER.water?>100`
- **Nothing to cool, no current used**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=100 BOILER.water=120 wait=150 TOWER.watts?0 COAL=coal*3 wait=200 TOWER.watts?>450 ENGINE.on=0 BOILER.steam=0 BOILER.heat=0 COAL?0 wait=3 TOWER.watts?0 CPU.COOLER?0`
- **Saved while it cools**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=100 COAL=coal*20 BOILER.water=120 wait=400 save wait=400 TOWER.watts?>450 ENGINE.rpm?>140 TANK.water?>95 BOILER.water?>100`

[All plans](README.md)
