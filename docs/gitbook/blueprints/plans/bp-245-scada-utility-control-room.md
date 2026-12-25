# BP-245 SCADA utility control room

From the desk you wish for a level; the controller at the tank checks the wish, does it with a real pump, and answers.

| | |
|---|---|
| Identifier | `BP-245` |
| Kind | Whole works: Whole works |
| Required research | Stage 53, The control room |
| Works with | [Control station](../../items/electronics/control_station.md), [Wall display](../../items/electronics/wall_display.md), [Controller processor](../../items/electronics/plc_cpu.md), [Electric pump](../../items/electrical/electric_pump.md), [Level sensor](../../items/electronics/level_sensor.md) |

## What it is good for

- Water, heat or speed of a hall far away
- The first desk of a control room

## Limits

ANSWER 1 is on its way, 2 taken, 3 outside its limits, 4 run from beside it. A tank that does not answer goes on by its last order.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Least it takes, thousandths | 100 | 0 to 400 |
| Most it takes, thousandths | 800 | 500 to 900 |

## Building it

10 by 6 cells, 13 pieces, on the bank of a river.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Water intake](../../items/fluids/water_intake.md) | 1 |
| [Electric pump](../../items/electrical/electric_pump.md) | 1 |
| [Control wire](../../items/materials/control_wire.md) | 14 |
| [Water tank](../../items/fluids/water_tank.md) | 1 |
| [Level sensor](../../items/electronics/level_sensor.md) | 1 |
| [Sensor cable](../../items/electronics/sensor_cable.md) | 3 |
| [Controller supply](../../items/electronics/plc_supply.md) | 1 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Analog input module](../../items/electronics/plc_analog_in.md) | 1 |
| [Relay output module](../../items/electronics/plc_relays.md) | 1 |
| [Control station](../../items/electronics/control_station.md) | 1 |
| [Data cable](../../items/electronics/data_cable.md) | 8 |
| [Wall display](../../items/electronics/wall_display.md) | 1 |
| [Two-pole breaker](../../items/electrical/line_breaker.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 14 |
| [Wall terminal](../../items/power/wall_terminal.md) | 1 |
| [Two-pole switch](../../items/electrical/knife_switch.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
ground river
put water_intake - 9 0
put electric_pump PUMP 9 1 south
put water_tank TANK 9 2
put level_sensor LEVEL 8 2
put plc_supply SUPPLY 5 4 north
put plc_cpu LOCAL 6 4 north node=2
put plc_analog_in READINGS 7 4 north
put plc_relays RELAYS 8 4 north
program LOCAL
in WATER 1.1 analog
out PUMP 2.1
switch BESIDE "Run from here"
num N_ASKED
num N_NO
num N_SEEN
num N_SAID
num N_LEVEL
keep num N_TARGET = 300
bit NEW
NEW = N_NO != N_SEEN
N_SAID = 2 if NEW
N_SAID = 3 if NEW & (N_ASKED < 100 | N_ASKED > 800)
N_SAID = 4 if NEW & BESIDE
N_TARGET = N_ASKED if NEW & N_SAID == 2
N_SEEN = N_NO if NEW
N_LEVEL = WATER if valid(WATER)
PUMP = valid(WATER) & WATER < N_TARGET
show N_TARGET "Target"
show N_LEVEL "Tank"
done
put control_station ROOM 1 4 node=1
program ROOM BP-129:ROOM
put wall_display WALL 3 2
cable data_cable ROOM LOCAL
cable data_cable WALL ROOM
cable sensor_cable LEVEL READINGS "+, - and 1"
put line_breaker MAINS 1 1 on=on
put wall_terminal BAR 4 1
put knife_switch CUT 5 1 on=on
cable insulated_cable MAINS load BAR
cable insulated_cable BAR "1-2" ROOM "supply L N"
cable insulated_cable BAR "1-2" WALL "supply L N"
cable insulated_cable BAR "1-2" CUT line
cable insulated_cable CUT load SUPPLY "supply L N"
cable control_wire BAR "1" RELAYS "K1"
cable control_wire RELAYS "K1'" PUMP "L"
cable control_wire PUMP "N" BAR "2"
trial
site POWER BP-224 0 7
put lighting_transformer T230 10 6
put wall_terminal W230 5 6
cable reinforced_cable POWER:BUS "L1-L2" T230 "400 V"
cable reinforced_cable T230 "230 V" W230
cable reinforced_cable W230 MAINS line

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A wish is done by a real pump**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ROOM.WISH=600 ROOM.SEND^ wait=3 ROOM.ANSWER?2 wait=200 LOCAL.N_LEVEL?>580 LOCAL.N_LEVEL?<640 TANK.water?>110`
- **Outside the limits, or run from beside it**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 ROOM.WISH=850 ROOM.SEND^ wait=3 ROOM.ANSWER?3 LOCAL.N_TARGET?300 LOCAL.BESIDE=1 ROOM.WISH=600 ROOM.SEND^ wait=3 ROOM.ANSWER?4 LOCAL.N_TARGET?300`
- **The tank does not answer**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 CUT.on=0 wait=5 ROOM.WISH=500 ROOM.SEND^ wait=5 ROOM.ANSWER?1 CUT.on=1 wait=10 ROOM.ANSWER?2 LOCAL.N_TARGET?500`

[All plans](README.md)
