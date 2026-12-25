# BP-235 Embedded sensor network lab

Two nodes at the ends of data cables measure a tank and a boiler; the head shows both and says when a reading has gone stale.

| | |
|---|---|
| Identifier | `BP-235` |
| Kind | Whole works: Whole works |
| Required research | Stage 52, One cable for all |
| Works with | [Controller processor](../../items/electronics/plc_cpu.md), [Fieldbus node](../../items/electronics/bus_node.md), [Data hub](../../items/electronics/data_hub.md), [Level sensor](../../items/electronics/level_sensor.md), [Temperature sensor](../../items/electronics/temperature_sensor.md) |

## What it is good for

- Learning how readings travel
- The first network of a works

## Limits

The last good reading stays on the screen, and FRESH tells whether it still counts. A node without current is silent, not zero.

## Building it

10 by 6 cells, 15 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Controller supply](../../items/electronics/plc_supply.md) | 3 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Data cable](../../items/electronics/data_cable.md) | 13 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 1 |
| [Data hub](../../items/electronics/data_hub.md) | 1 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Level sensor](../../items/electronics/level_sensor.md) | 1 |
| [Sensor cable](../../items/electronics/sensor_cable.md) | 2 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 21 |
| [Fieldbus node](../../items/electronics/bus_node.md) | 2 |
| [Small boiler](../../items/thermal/boiler.md) | 1 |
| [Temperature sensor](../../items/electronics/temperature_sensor.md) | 1 |
| [Two-pole breaker](../../items/electrical/line_breaker.md) | 1 |
| [Wall terminal](../../items/power/wall_terminal.md) | 1 |
| [Two-pole switch](../../items/electrical/knife_switch.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put plc_supply SUPPLY 0 1 north
put plc_cpu HEAD 1 1 north
put hmi_panel PANEL 2 1 north
program HEAD
node TANK_NODE 7
node BOILER_NODE 8
num LEVEL
num HEAT
bit FRESH_L
bit FRESH_H
FRESH_L = valid(TANK_NODE) & TANK_NODE.OK1
FRESH_H = valid(BOILER_NODE) & BOILER_NODE.OK1
LEVEL = TANK_NODE.N_IN1 if FRESH_L
HEAT = BOILER_NODE.N_IN1 if FRESH_H
STALE_L on 3s if !FRESH_L
STALE_H on 3s if !FRESH_H
show LEVEL "Tank"
show HEAT "Boiler"
lamp FRESH_L "The tank is fresh"
lamp FRESH_H "The boiler is fresh"
alarm TANK_SILENT if STALE_L "No reading from the tank"
alarm BOILER_SILENT if STALE_H "No reading from the boiler"
done
put data_hub HUB 4 1
put water_tank TANK 9 0
put level_sensor LEVEL 8 0
put plc_supply SUPPLY1 7 1 north
put bus_node NODE1 8 1 north node=7
put boiler BOILER 9 4 east
put temperature_sensor HEAT 8 4
put plc_supply SUPPLY2 7 5 north
put bus_node NODE2 8 5 north node=8
cable data_cable HEAD HUB
cable data_cable HUB NODE1
cable data_cable HUB NODE2
cable sensor_cable LEVEL NODE1 "+, - and IN1"
cable sensor_cable HEAT NODE2 "+, - and IN1"
cable insulated_cable SUPPLY1 "+ and -" NODE1 "+ and -"
cable insulated_cable SUPPLY2 "+ and -" NODE2 "+ and -"
put line_breaker MAINS 1 3 on=on
put wall_terminal BAR 4 3
put knife_switch CUT 5 2 on=on
cable insulated_cable MAINS load BAR
cable insulated_cable BAR SUPPLY "supply L N"
cable insulated_cable BAR HUB
cable insulated_cable BAR CUT line
cable insulated_cable CUT load SUPPLY1 "supply L N"
cable insulated_cable BAR SUPPLY2 "supply L N"
trial
site POWER BP-224 0 7
put lighting_transformer T230 11 8
put wall_terminal W230 5 6
cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
cable reinforced_cable T230 "230 V" W230
cable reinforced_cable W230 MAINS line

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **What is measured arrives**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=150 wait=150 HEAD.LEVEL?>700 HEAD.LEVEL?<800 HEAD.FRESH_H?1 TANK.water=20 wait=5 HEAD.LEVEL?<150 HEAD.HEAT?<50 BOILER=coal*5 BOILER.water=15 wait=120 HEAD.HEAT?>90`
- **Silent is not empty**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 TANK.water=150 wait=150 HEAD.FRESH_L?1 CUT.on=0 wait=10 HEAD.FRESH_L?0 HEAD.LEVEL?>700 HEAD.TANK_SILENT?1 HEAD.FRESH_H?1 CUT.on=1 wait=10 HEAD.FRESH_L?1 HEAD.TANK_SILENT?0`

[All plans](README.md)
