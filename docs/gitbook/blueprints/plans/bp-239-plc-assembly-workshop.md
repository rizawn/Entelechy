# BP-239 PLC assembly workshop

Two assemblers in a row make bearings and then shafts, exactly as many as were ordered at the panel.

| | |
|---|---|
| Identifier | `BP-239` |
| Kind | Whole works: Whole works |
| Required research | Stage 45, Modular controllers |
| Works with | [Electric assembler](../../items/manufacturing/electric_assembler.md), [Machine interface](../../items/electronics/machine_interface.md), [Controller processor](../../items/electronics/plc_cpu.md), [Counter module](../../items/electronics/plc_counter.md), [Memory module](../../items/materials/plc_memory.md), [Component feeder](../../items/logistics/component_feeder.md) |

## What it is good for

- Shafts for the next machines
- Any two steps where one feeds the other

## Limits

Shafts come in twos, so an odd number gives one more. When parts run out the workshop waits and says which bench waits; when they come it goes on where it was, also after a loss of current.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Seconds without work until it calls | 15 | 5 to 120 |

## Building it

9 by 8 cells, 38 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 8 concrete foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Foundation](../../items/construction/foundation.md) | 13 |
| [Component feeder](../../items/logistics/component_feeder.md) | 2 |
| [Machine interface](../../items/electronics/machine_interface.md) | 2 |
| [Sensor cable](../../items/electronics/sensor_cable.md) | 12 |
| [Electric assembler](../../items/manufacturing/electric_assembler.md) | 2 |
| [Feeder hopper](../../items/logistics/hopper.md) | 2 |
| [Control wire](../../items/materials/control_wire.md) | 17 |
| [Storage crate](../../items/logistics/crate.md) | 1 |
| [Controller supply](../../items/electronics/plc_supply.md) | 1 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Memory module](../../items/materials/plc_memory.md) | 1 |
| [Input module](../../items/electronics/plc_inputs.md) | 1 |
| [Counter module](../../items/electronics/plc_counter.md) | 1 |
| [Output module](../../items/electronics/plc_outputs.md) | 1 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Three-core cable](../../items/materials/three_core_cable.md) | 13 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 2 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 8 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill concrete_foundation 1 2 2 3
fill concrete_foundation 4 2 5 3
fill foundation 1 1 7 1
fill foundation 3 2 3 3
fill foundation 6 2 7 3
put component_feeder PARTS 1 1
put machine_interface GATE1 2 1 north
put electric_assembler BEARINGS 1 2 east recipe=assemble_bearing
put hopper - 3 2 east
put component_feeder RODS 4 1
put machine_interface GATE2 5 1 north
put electric_assembler SHAFTS 4 2 east recipe=assemble_shaft
put hopper - 6 2 east
put crate GOODS 7 2
put plc_supply SUPPLY 1 6 north
put plc_cpu CPU 2 6 north
fit CPU plc_memory
put plc_inputs INPUTS 3 6 north
put plc_counter COUNTER 4 6 north
put plc_outputs OUTPUTS 5 6 north
put hmi_panel PANEL 6 6 north
program CPU
in RUNS1 1.1
in RUNS2 1.2
in MADE 2.1 count
out LET1 3.1
out LET2 3.2
set BATCH 1..200 = 10 "How many shafts"
key START "Start the order"
key STOP "Give it up"
keep num LEFT
keep num TOTAL
num SEEN
num CAME
bit READY
CAME = 0
CAME = max(MADE - SEEN, 0) if READY
SEEN = MADE
READY set if !READY
TOTAL = TOTAL + CAME
LEFT = max(LEFT - CAME, 0)
LEFT = BATCH if rise(START) & LEFT == 0
LEFT = 0 if rise(STOP)
LET1 = LEFT > 0
LET2 = LEFT > 0
LACK1 on 15s if LEFT > 0 & !RUNS1 & !RUNS2
show LEFT "Still to make"
show TOTAL "Made so far"
lamp LET2 "It works on an order"
alarm WAITS if LACK1 "Parts are missing"
done
cable sensor_cable GATE1 "+, - and RUN" INPUTS "+, - and 1"
cable sensor_cable GATE2 "+, - and RUN" INPUTS "+, - and 2"
cable control_wire GATE2 "DONE" COUNTER "1"
cable control_wire OUTPUTS "1" GATE1 "ENABLE"
cable control_wire OUTPUTS "2" GATE2 "ENABLE"
put busbar BUS 8 5
put lighting_transformer SMALL 8 7
cable three_core_cable BUS BEARINGS
cable three_core_cable BUS SHAFTS
cable reinforced_cable BUS "L1-L2" SMALL "400 V"
cable insulated_cable SMALL "230 V" SUPPLY "supply L N"
trial
site POWER BP-224 0 8
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **As many as were ordered**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 PARTS=housing_casting*8+bronze_bushing*8+lubricant*8 RODS=steel_rod*8 wait=30 GOODS?0 CPU.BATCH=6 CPU.START^ wait=250 GOODS?steel_shaft*6 CPU.LEFT?0 wait=60 GOODS?steel_shaft*6`
- **Parts run out and come**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 PARTS=housing_casting*2+bronze_bushing*2+lubricant*2 RODS=steel_rod*1 CPU.BATCH=4 CPU.START^ wait=150 GOODS?steel_shaft*2 CPU.WAITS?1 RODS=steel_rod*1 wait=80 GOODS?steel_shaft*4 CPU.WAITS?0 CPU.LEFT?0`
- **The current goes in the middle of an order**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 wait=200 PARTS=housing_casting*3+bronze_bushing*3+lubricant*3 RODS=steel_rod*3 CPU.BATCH=6 CPU.START^ wait=50 POWER:BREAKER.on=0 wait=20 save POWER:BREAKER.on=1 wait=220 GOODS?steel_shaft*6 CPU.LEFT?0`

[All plans](README.md)
