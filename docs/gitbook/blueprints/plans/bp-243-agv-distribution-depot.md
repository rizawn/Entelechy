# BP-243 AGV distribution depot

Two vehicles fetch what two workshops call for out of one depot. Each call gets one vehicle, and a vehicle that rests is charged.

| | |
|---|---|
| Identifier | `BP-243` |
| Kind | Whole works: Whole works |
| Required research | Stage 55, Vehicles without drivers |
| Works with | [Vehicle control](../../items/electronics/agv_control.md), [Vehicle lane](../../items/logistics/agv_lane.md), [Vehicle stop](../../items/logistics/agv_stop.md), [Vehicle charger](../../items/electronics/agv_charger.md), [Guided vehicle](../../items/materials/guided_vehicle.md), [Controller processor](../../items/electronics/plc_cpu.md), [Memory module](../../items/materials/plc_memory.md) |

## What it is good for

- Workshops across a yard
- Where no belt may lie

## Limits

Each vehicle keeps to its own lane, so none waits for the other; the lane goes round the stop at the first workshop, for no vehicle drives over a stop that is not its own. It brings what lies in the depot, the first kind by its name; what a workshop has no room for comes home again. Six calls can wait.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Pieces for one call | 12 | 1 to 40 |
| Battery that is enough for a trip, thousandths | 200 | 100 to 400 |

## Building it

11 by 9 cells, 39 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Vehicle stop](../../items/logistics/agv_stop.md) | 6 |
| [Guided vehicle](../../items/materials/guided_vehicle.md) | 2 |
| [Vehicle lane](../../items/logistics/agv_lane.md) | 22 |
| [Storage crate](../../items/logistics/crate.md) | 3 |
| [Vehicle charger](../../items/electronics/agv_charger.md) | 2 |
| [Vehicle control](../../items/electronics/agv_control.md) | 1 |
| [Controller supply](../../items/electronics/plc_supply.md) | 1 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Memory module](../../items/materials/plc_memory.md) | 1 |
| [Data cable](../../items/electronics/data_cable.md) | 5 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 12 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 8 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put agv_stop HOME1 0 2 stop=1
fit HOME1 guided_vehicle
fill agv_lane 1 2 5 2
put agv_stop A1 6 2 stop=3
fill agv_lane 5 1 7 1
fill agv_lane 7 2 9 2
put agv_stop B1 10 2 stop=5
put agv_stop HOME2 0 4 stop=2
fit HOME2 guided_vehicle
fill agv_lane 1 4 5 4
put agv_stop A2 6 4 stop=4
fill agv_lane 5 5 7 5
fill agv_lane 7 4 9 4
put agv_stop B2 10 4 stop=6
put crate DEPOT 0 3
put crate SHOP_A 6 3
put crate SHOP_B 10 3
put agv_charger CHARGER1 0 1
put agv_charger CHARGER2 0 5
put agv_control FLEET 3 3 node=9
put plc_supply SUPPLY 5 6 north
put plc_cpu OFFICE 6 6 north node=1
fit OFFICE plc_memory
put hmi_panel PANEL 7 6 north
program OFFICE
node AGV 9
key CALL_A "Bring some to A"
key CALL_B "Bring some to B"
keep list CALLS 6
keep num S1
keep num S2
keep num V1
keep num V2
keep num SERVED
num ACT1
num ACT2
keep num NO1
keep num NO2
keep num CMD1
keep num CMD2
keep num G1
keep num G2
keep num D1
keep num D2
bit R1
bit R2
bit NOTHING
WAITED on 700ms if !WAITED
CALLS add 1 if rise(CALL_A)
CALLS add 2 if rise(CALL_B)
R1 = valid(AGV) & AGV.N_DONE1 == NO1 & CMD1 == NO1 & WAITED
R2 = valid(AGV) & AGV.N_DONE2 == NO2 & CMD2 == NO2 & WAITED
ACT1 = 0
ACT1 = 1 if R1 & S1 == 0 & CALLS[1] > 0 & AGV.N_BATT1 >= 200
V1 = CALLS[1] if ACT1 == 1
CALLS drop if ACT1 == 1
ACT1 = 2 if R1 & S1 == 1 & AGV.N_LOAD1 > 0
ACT1 = 4 if R1 & S1 == 1 & AGV.N_LOAD1 == 0
ACT1 = 3 if R1 & S1 == 2
ACT1 = 4 if R1 & S1 == 3
NOTHING set if ACT1 == 4 & S1 == 1
S1 = ACT1 mod 4 if ACT1 > 0
G1 = 1 if ACT1 == 1 | ACT1 == 3
G1 = V1 * 2 + 1 if ACT1 == 2
D1 = ACT1 mod 3 if ACT1 >= 1 & ACT1 <= 3
NO1 = AGV.N_DONE1 + 1 if ACT1 >= 1 & ACT1 <= 3
SERVED = SERVED + 1 if ACT1 == 3
ACT2 = 0
ACT2 = 1 if R2 & S2 == 0 & CALLS[1] > 0 & AGV.N_BATT2 >= 200
V2 = CALLS[1] if ACT2 == 1
CALLS drop if ACT2 == 1
ACT2 = 2 if R2 & S2 == 1 & AGV.N_LOAD2 > 0
ACT2 = 4 if R2 & S2 == 1 & AGV.N_LOAD2 == 0
ACT2 = 3 if R2 & S2 == 2
ACT2 = 4 if R2 & S2 == 3
NOTHING set if ACT2 == 4 & S2 == 1
S2 = ACT2 mod 4 if ACT2 > 0
G2 = 2 if ACT2 == 1 | ACT2 == 3
G2 = V2 * 2 + 2 if ACT2 == 2
D2 = ACT2 mod 3 if ACT2 >= 1 & ACT2 <= 3
NO2 = AGV.N_DONE2 + 1 if ACT2 >= 1 & ACT2 <= 3
SERVED = SERVED + 1 if ACT2 == 3
NOTHING reset if rise(CALL_A) | rise(CALL_B)
SOON1 on 600ms if CMD1 != NO1
SOON2 on 600ms if CMD2 != NO2
CMD1 = NO1 if SOON1
CMD2 = NO2 if SOON2
AGV.N_GO1 = G1
AGV.N_GO2 = G2
AGV.N_DO1 = D1
AGV.N_DO2 = D2
AGV.N_MANY1 = 12
AGV.N_MANY2 = 12
AGV.N_CMD1 = CMD1
AGV.N_CMD2 = CMD2
show SERVED "Calls answered"
show AGV.N_BATT1 "Battery of the first"
show AGV.N_BATT2 "Battery of the second"
alarm EMPTY_DEPOT if NOTHING "Nothing lies in the depot"
alarm FLAT if AGV.N_FAULT1 == 3 | AGV.N_FAULT2 == 3 "A battery is empty"
done
cable data_cable OFFICE FLEET
put busbar BUS 3 6
put lighting_transformer SMALL 3 8
cable reinforced_cable BUS "L1-L2" CHARGER1
cable reinforced_cable BUS "L2-L3" CHARGER2
cable reinforced_cable BUS "L3-L1" SMALL "400 V"
cable insulated_cable SMALL "230 V" FLEET "supply L N"
cable insulated_cable SMALL "230 V" SUPPLY "supply L N"
trial
site POWER BP-224 0 10 units=2
put busbar BETWEEN 9 9
cable feeder_cable POWER:BUS BETWEEN
cable feeder_cable BETWEEN BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Two calls, two vehicles**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=230 DEPOT=iron_plate*36 OFFICE.CALL_A^ OFFICE.CALL_B^ wait=60 SHOP_A?iron_plate*12 SHOP_B?iron_plate*12 DEPOT?iron_plate*12 OFFICE.SERVED?2 OFFICE.CALL_B^ wait=60 SHOP_B?iron_plate*24 DEPOT?0 OFFICE.S1?0`
- **An empty depot**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=230 OFFICE.CALL_A^ wait=30 OFFICE.NOTHING?1 SHOP_A?0 DEPOT=iron_plate*12 OFFICE.CALL_A^ wait=60 SHOP_A?iron_plate*12 OFFICE.NOTHING?0`
- **The current goes on the way**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=230 DEPOT=iron_plate*12 OFFICE.CALL_B^ wait=9 POWER:BREAKER.on=0 wait=10 save POWER:BREAKER.on=1 wait=90 SHOP_B?iron_plate*12 DEPOT?0`

[All plans](README.md)
