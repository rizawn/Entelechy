# BP-246 Hydraulic manufacturing workshop

One pump and two presses: the first makes panels out of sheets, the second presses four of them into two enclosures.

| | |
|---|---|
| Identifier | `BP-246` |
| Kind | Whole works: Whole works |
| Required research | Stage 57, Oil under pressure |
| Works with | [Hydraulic press](../../items/manufacturing/hydraulic_press.md), [Hydraulic unit](../../items/power/hydraulic_unit.md), [Directional valve](../../items/power/oil_valve.md), [Relief manifold](../../items/power/relief_manifold.md), [Controller processor](../../items/electronics/plc_cpu.md), [Machine interface](../../items/electronics/machine_interface.md) |

## What it is good for

- Enclosures for every control cabinet
- Any two press jobs one after the other

## Limits

One press at a time, or the pump would serve neither. A press goes down only when something lies ready and never harder than the relief lets it. When it does not get through the piece within its time it goes up, says so and waits for ACK.

## Settings

| Setting | Usual | Can be |
|---|---|---|
| Longest stroke, seconds | 25 | 15 to 90 |

## Building it

9 by 9 cells, 25 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. It needs no concrete.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Storage crate](../../items/logistics/crate.md) | 2 |
| [Feeder hopper](../../items/logistics/hopper.md) | 3 |
| [Hydraulic press](../../items/manufacturing/hydraulic_press.md) | 2 |
| [Sensor cable](../../items/electronics/sensor_cable.md) | 47 |
| [Control wire](../../items/materials/control_wire.md) | 31 |
| [Machine interface](../../items/electronics/machine_interface.md) | 2 |
| [Component feeder](../../items/logistics/component_feeder.md) | 1 |
| [Hydraulic unit](../../items/power/hydraulic_unit.md) | 1 |
| [Hydraulic oil](../../items/materials/hydraulic_oil.md) | 6 |
| [Hydraulic hose](../../items/materials/hydraulic_hose.md) | 37 |
| [Relief manifold](../../items/power/relief_manifold.md) | 1 |
| [Oil junction](../../items/power/oil_junction.md) | 2 |
| [Directional valve](../../items/power/oil_valve.md) | 2 |
| [Pressure transmitter](../../items/power/pressure_transmitter.md) | 1 |
| [Controller supply](../../items/electronics/plc_supply.md) | 1 |
| [Controller processor](../../items/electronics/plc_cpu.md) | 1 |
| [Input module](../../items/electronics/plc_inputs.md) | 1 |
| [Analog input module](../../items/electronics/plc_analog_in.md) | 1 |
| [Output module](../../items/electronics/plc_outputs.md) | 1 |
| [Operator screen](../../items/electronics/hmi_panel.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 10 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 1 |
| [Insulated cable](../../items/materials/insulated_cable.md) | 8 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
put crate SHEETS 0 2
put hopper - 1 2 east
put hydraulic_press PRESS1 2 2 east recipe=pressed_panel
put machine_interface GATE1 2 1 north
put hopper - 3 2 east
put hydraulic_press PRESS2 4 2 east recipe=press_electrical_enclosure
put machine_interface GATE2 4 1 north
put component_feeder TERMINALS 4 4
put hopper - 5 2 east
put crate ENCLOSURES 6 2
put hydraulic_unit UNIT 0 5
fit UNIT hydraulic_oil hydraulic_oil hydraulic_oil hydraulic_oil hydraulic_oil hydraulic_oil
put relief_manifold RELIEF 1 5
put oil_junction PRESSURE 2 5
put oil_junction RETURN 3 5
put oil_valve VALVE1 5 5
put oil_valve VALVE2 6 5
put pressure_transmitter BAR 1 6
cable hydraulic_hose UNIT "P" RELIEF "P"
cable hydraulic_hose RELIEF "P" PRESSURE "1"
cable hydraulic_hose UNIT "TANK" RELIEF "T"
cable hydraulic_hose RELIEF "T" RETURN "1"
cable hydraulic_hose PRESSURE "2" BAR "P"
cable hydraulic_hose PRESSURE "3" VALVE1 "P"
cable hydraulic_hose PRESSURE "4" VALVE2 "P"
cable hydraulic_hose RETURN "3" VALVE1 "T"
cable hydraulic_hose RETURN "4" VALVE2 "T"
cable hydraulic_hose VALVE1 "A" PRESS1 "A"
cable hydraulic_hose VALVE1 "B" PRESS1 "B"
cable hydraulic_hose VALVE2 "A" PRESS2 "A"
cable hydraulic_hose VALVE2 "B" PRESS2 "B"
put plc_supply SUPPLY 1 8 north
put plc_cpu CPU 2 8 north
put plc_inputs INPUTS 3 8 north
put plc_analog_in READINGS 4 8 north
put plc_outputs OUTPUTS 5 8 north
put hmi_panel PANEL 6 8 north
program CPU
in HOME1 1.1
in END1 1.2
in PART1 1.3
in HOME2 1.4
in END2 1.5
in PART2 1.6
in BAR 2.1 analog
out DOWN1 3.1
out UP1 3.2
out DOWN2 3.3
out UP2 3.4
out PUMP 3.5
out LET 3.6
switch ON "On"
bit GO1
bit GO2
bit LEFT1
bit LEFT2
bit WEAK
num MADE
GO2 set if ON & HOME1 & HOME2 & !GO1 & (PART2 | LEFT2) & !WEAK
GO1 set if ON & HOME1 & HOME2 & !GO2 & (PART1 | LEFT1) & !WEAK
READY1 on 1s if GO1
READY2 on 1s if GO2
DOWN1 = GO1 & READY1
DOWN2 = GO2 & READY2
LATE1 on 25s if DOWN1
LATE2 on 25s if DOWN2
LEFT1 set if DOWN1
LEFT1 reset if END1
LEFT2 set if DOWN2
LEFT2 reset if END2
GO1 reset if END1 | LATE1 | !ON
GO2 reset if END2 | LATE2 | !ON
UP1 = !GO1 & !HOME1
UP2 = !GO2 & !HOME2
WEAK set if LATE1 | LATE2
WEAK reset if ACK
PUMP = GO1 | GO2 | UP1 | UP2
LET = ON
MADE = MADE + 1 if rise(END2)
alarm TOO_WEAK if WEAK "A press does not get through its piece"
show MADE "Strokes of the second press"
show BAR "Pressure"
done
cable sensor_cable PRESS1 "+, - and HOME" INPUTS "+, - and 1"
cable control_wire PRESS1 "END" INPUTS "2"
cable sensor_cable GATE1 "+, - and INPUT" INPUTS "+, - and 3"
cable sensor_cable PRESS2 "+, - and HOME" INPUTS "+, - and 4"
cable control_wire PRESS2 "END" INPUTS "5"
cable sensor_cable GATE2 "+, - and INPUT" INPUTS "+, - and 6"
cable sensor_cable BAR READINGS "+, - and 1"
cable sensor_cable VALVE1 "+, - and A" OUTPUTS "+, - and 1"
cable control_wire VALVE1 "B" OUTPUTS "2"
cable sensor_cable VALVE2 "+, - and A" OUTPUTS "+, - and 3"
cable control_wire VALVE2 "B" OUTPUTS "4"
cable sensor_cable UNIT "sensor at ON" OUTPUTS "+, - and 5"
cable control_wire OUTPUTS "6" GATE1 "ENABLE"
cable control_wire GATE1 "ENABLE" GATE2 "ENABLE"
put busbar BUS 8 5
put lighting_transformer SMALL 8 7
cable reinforced_cable BUS "L1-L2" UNIT "supply L N"
cable reinforced_cable BUS "L2-L3" SMALL "400 V"
cable insulated_cable SMALL "230 V" SUPPLY "supply L N"
trial
site POWER BP-224 0 10 units=2
cable feeder_cable POWER:BUS BUS

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Sheets become enclosures**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 CPU.ON=1 SHEETS=steel_sheet*8 TERMINALS=terminal_block*2 wait=450 ENCLOSURES?electrical_enclosure*4 SHEETS?0 TERMINALS?0 CPU.WEAK?0`
- **Too weak: nothing is made, then it goes on**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 RELIEF.set=2 wait=200 CPU.ON=1 SHEETS=steel_sheet*4 TERMINALS=terminal_block*1 wait=100 CPU.WEAK?1 ENCLOSURES?0 RELIEF.set=0 CPU.ACK^ wait=200 ENCLOSURES?electrical_enclosure*2 CPU.WEAK?0`
- **Saved in the stroke**
  `POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK1.water=190 POWER:COAL1=coal*40 POWER:BOILER1.water=120 POWER:TANK2.water=190 POWER:COAL2=coal*40 POWER:BOILER2.water=120 wait=200 CPU.ON=1 SHEETS=steel_sheet*4 TERMINALS=terminal_block*1 wait=6 save wait=150 ENCLOSURES?electrical_enclosure*2 SHEETS?0`

[All plans](README.md)
