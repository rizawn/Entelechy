# BP-249 Custom machine assembly factory

Two benches: one makes stands, one makes the machine you designed. Beside them stands a finished stand, where the machine is put on and shown to work.

| | |
|---|---|
| Identifier | `BP-249` |
| Kind | Whole works: Whole works |
| Required research | Stage 62, Machines of your own |
| Works with | [Machine assembly bench](../../items/manufacturing/machine_bench.md), [Machine stand](../../items/power/machine_stand.md), [CNC mill](../../items/manufacturing/cnc_mill.md), [Selector switch](../../items/electrical/selector_station.md), [Component feeder](../../items/logistics/component_feeder.md) |

## What it is good for

- Building machines of your own in numbers
- Trying one before it goes to its place

## Limits

The bench is set to the conveyor drive that counts, BP-208. Close another plan of yours and choose it at the bench: the feeders then want other parts. The machine is carried to the stand by hand.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Things at a time | 5 | 1 to 20 |

## Building it

10 by 7 cells, 19 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

Some machines work after designs of your own library: BP-208 Custom precision conveyor drive. The desk takes them over; prove and release them before you build.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 5 |
| [Feeder hopper](../../items/logistics/hopper.md) | 5 |
| [CNC mill](../../items/manufacturing/cnc_mill.md) | 1 |
| [End mill set](../../items/tools/end_mill.md) | 1 |
| [Twist drill set](../../items/tools/twist_drill.md) | 1 |
| [Cutting fluid](../../items/materials/cutting_fluid.md) | 1 |
| [Machine assembly bench](../../items/manufacturing/machine_bench.md) | 2 |
| [Component feeder](../../items/logistics/component_feeder.md) | 3 |
| [Machine stand](../../items/power/machine_stand.md) | 1 |
| [Control wire](../../items/materials/control_wire.md) | 2 |
| [Selector switch](../../items/electrical/selector_station.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 22 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put crate STOCK 0 1
put hopper - 1 1 east
put cnc_mill MILL 2 1 east recipe=cnc_machine_plate
fit MILL end_mill twist_drill cutting_fluid
put hopper - 3 1 east
put machine_bench STANDS 4 1 east recipe=machine_stand
put component_feeder PARTS1 4 0
put hopper - 5 1 east
put crate DONE 6 1
put hopper - 7 1 west
put machine_bench BENCH 8 1 west
make BENCH BP-208 many=5
put component_feeder PARTS2 9 1
put component_feeder PARTS3 8 2
put crate GOODS 6 5
put hopper - 7 5 east
put machine_stand STAND 8 5 east
put crate COUNTED 9 5
put crate WASTE 8 6
put selector_station GO 8 4 on=off
cable control_wire STAND "+" GO "11"
cable control_wire GO "14" STAND "IN1"
put busbar BUS 5 6
cable reinforced_cable BUS "L1-L2" MILL "supply L N"
cable reinforced_cable BUS "L2-L3" STANDS
cable reinforced_cable BUS "L3-L1" BENCH
cable reinforced_cable BUS "L2-L3" STAND "supply L N"
trial
site POWER BP-224 0 8 units=2
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **A machine is made, put up, and counts**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 PARTS2=frame_rail*4+machine_plate*1+steel_bolt*8+drive_kit*1+precision_gear*4+conveyor*2 PARTS3=plc_cpu*1+plc_supply*1+plc_inputs*1+plc_counter*1+plc_outputs*1+plc_analog_out*1 wait=150 DONE?@BP-208 PARTS2?0 PARTS3?0 DONE->STAND=@BP-208 DONE?0 GOODS=copper_plate*12 wait=3 GO.on=1 wait=55 COUNTED?copper_plate*5 GO.on=0 wait=2 save GO.on=1 wait=55 COUNTED?copper_plate*10`
- **A stand out of stock and parts**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 STOCK=steel_stock*8 PARTS1=frame_rail*8+electrical_enclosure*1+coined_contact*8+steel_bolt*16 wait=400 DONE?machine_stand*1 STOCK?0 PARTS1?0`
- **A part is missing: no machine**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 PARTS2=frame_rail*4+machine_plate*1+steel_bolt*8+precision_gear*4+conveyor*2 PARTS3=plc_cpu*1+plc_supply*1+plc_inputs*1+plc_counter*1+plc_outputs*1+plc_analog_out*1 wait=100 DONE?0 PARTS2=drive_kit*1 wait=100 DONE?@BP-208`

[All plans](README.md)
