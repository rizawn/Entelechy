# BP-244 Rail freight terminal

Forty metres of electric railway with a platform at each end: the train leaves when it is worth it and goes back when it is empty.

| | |
|---|---|
| Identifier | `BP-244` |
| Kind | Whole works: Whole works |
| Required research | Stage 56, One works from many |
| Works with | [Railway platform](../../items/railway/rail_station.md), [Freight port](../../items/electronics/freight_port.md), [Electric locomotive](../../items/railway/electric_locomotive.md), [Ore wagon](../../items/materials/ore_wagon.md), [Traction substation](../../items/railway/traction_substation.md), [Railway mast](../../items/railway/catenary_mast.md), [Controller processor](../../items/electronics/plc_cpu.md) |

## What it is good for

- Ore from the mine to the furnaces
- The first kilometre of a longer line

## Limits

Put a locomotive and a wagon on the rails and set the train to run by itself: they are no part of the plan. For a longer line lay rails and masts between the platforms; the wire has to follow.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces that are worth a trip | 50 | 5 to 200 |
| Seconds it waits at most | 60 | 10 to 900 |

## Building it

41 by 10 cells, 69 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 2 heavy machine foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Buffer stop](../../items/railway/rail_buffer.md) | 2 |
| [Rail](../../items/railway/rail.md) | 39 |
| [Storage crate](../../items/logistics/crate.md) | 2 |
| [Feeder hopper](../../items/logistics/hopper.md) | 2 |
| [Railway platform](../../items/railway/rail_station.md) | 2 |
| [Freight port](../../items/electronics/freight_port.md) | 2 |
| [Controller supply](../../items/electronics/plc_supply.md) | 2 |
| [Sensor cable](../../items/electronics/sensor_cable.md) | 11 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 2 |
| [Data cable](../../items/electronics/data_cable.md) | 11 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 2 |
| [Traction substation](../../items/railway/traction_substation.md) | 1 |
| [Railway feeder cable](../../items/materials/railway_cable.md) | 3 |
| [Rail feeder](../../items/railway/rail_feeder.md) | 1 |
| [Contact wire](../../items/materials/contact_wire.md) | 37 |
| [Railway mast](../../items/railway/catenary_mast.md) | 7 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 19 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 2 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 7 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put rail_buffer - 0 4 west
fill rail 1 4 8 4
put rail TRACK 9 4
fill rail 10 4 39 4
put rail_buffer - 40 4 east
put crate ORE 8 7
put hopper - 8 6 north
put rail_station LOADING 8 5 north
put freight_port PORT1 9 5 node=10
put rail_station UNLOADING 32 5 north set=1
put freight_port PORT2 33 5 node=10
put hopper - 32 6 south
put crate STORE 32 7
put plc_supply SUPPLY1 11 7 north
put plc_cpu SENDER 12 7 north node=1
put hmi_panel - 13 7 north
program SENDER BP-145:OFFICE least=50 long=60
put plc_supply SUPPLY2 26 7 north
put plc_cpu RECEIVER 27 7 north node=1
put hmi_panel - 28 7 north
program RECEIVER BP-146:OFFICE
cable data_cable SENDER PORT1
cable sensor_cable SUPPLY1 PORT1
cable data_cable RECEIVER PORT2
cable sensor_cable SUPPLY2 PORT2
fill heavy_foundation 18 1 19 1
put traction_substation SUB 18 1
put rail_feeder FEEDER 20 3 south
put catenary_mast M1 3 3 south
put catenary_mast M2 9 3 south
put catenary_mast M3 15 3 south
put catenary_mast M4 21 3 south
put catenary_mast M5 27 3 south
put catenary_mast M6 33 3 south
put catenary_mast M7 39 3 south
chain contact_wire M1 M2 M3 M4 M5 M6 M7
cable contact_wire FEEDER M4
cable railway_cable SUB "600 V out" FEEDER
put busbar BUS 19 7
put lighting_transformer SMALL1 14 9
put lighting_transformer SMALL2 24 9
cable reinforced_cable BUS "L1-L2" SUB "400 V in"
cable reinforced_cable BUS "L2-L3" SMALL1 "400 V"
cable reinforced_cable BUS "L3-L1" SMALL2 "400 V"
cable insulated_cable SMALL1 "230 V" SUPPLY1 "supply L N"
cable insulated_cable SMALL2 "230 V" SUPPLY2 "supply L N"
trial
site POWER BP-224 0 11 units=2
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **The ore gets to the other end**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 ORE=ore*120 wait=250 TRACK.train=electric_locomotive+ore_wagon wait=400 STORE?ore*120 ORE?0 LOADING?0 SENDER.SENT?>0`
- **Not worth a trip yet**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 ORE=ore*49 wait=250 TRACK.train=electric_locomotive+ore_wagon wait=20 PORT1.TRAIN?1 STORE?0 ORE=ore*30 wait=300 STORE?>ore*48`

[All plans](README.md)
