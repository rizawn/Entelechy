# BP-225 Transformer distribution substation

Takes 3300 volts from a far line and hands on 400 volts for motors and 230 for tools, each behind a breaker of its own.

| | |
|---|---|
| Identifier | `BP-225` |
| Kind | Whole works: Whole works |
| Required research | Stage 24, Distribution |
| Works with | [Step-down transformer](../../items/electrical/step_down_transformer.md), [Lighting transformer](../../items/electrical/lighting_transformer.md), [Main breaker](../../items/electrical/main_breaker.md), [Three-pole isolator](../../items/electrical/isolator.md), [Earth rod](../../items/electrical/grounding_rod.md) |

## What it is good for

- At the edge of a works that is far from its power station
- Behind BP-224 with a step-up transformer there

## Limits

The isolator is opened only when nothing runs. 230 volts come from two of the three wires, up to 3 kVA. Both earth rods belong to it.

## Building it

13 by 3 cells, 11 pieces, on level ground.

1. Open **Plans** in the bag or at a design desk, choose it, and point at the ground. **R** turns it.
2. The first click marks its concrete: 2 reinforced foundation cells. Form, pour and cure it yourself.
3. Every further click builds what your bag pays for. Bring the rest and click again in the same place.
4. Fill in water, fuel and goods. The plan brings none of them.

| Piece | Number |
|---|---|
| [Three-pole isolator](../../items/electrical/isolator.md) | 1 |
| [Armoured cable](../../items/materials/armoured_cable.md) | 2 |
| [Step-down transformer](../../items/electrical/step_down_transformer.md) | 1 |
| [Feeder cable](../../items/materials/feeder_cable.md) | 6 |
| [Earth rod](../../items/electrical/grounding_rod.md) | 1 |
| [Main breaker](../../items/electrical/main_breaker.md) | 1 |
| [Busbar](../../items/electrical/busbar.md) | 1 |
| [Three-core cable](../../items/materials/three_core_cable.md) | 2 |
| [Reinforced cable](../../items/materials/reinforced_cable.md) | 6 |
| [Three-pole breaker](../../items/electrical/motor_breaker.md) | 1 |
| [Lighting transformer](../../items/electrical/lighting_transformer.md) | 1 |
| [Two-pole breaker](../../items/electrical/line_breaker.md) | 1 |
| [Energy meter](../../items/electrical/energy_meter.md) | 1 |

## The plan

With its usual settings, as [this language](languages.md) writes it:

```
fill reinforced_foundation 2 0 3 0
put isolator GATE 0 0 on=on
put step_down_transformer TRAFO 2 0
put grounding_rod EARTH 2 2
put main_breaker BREAKER 5 0 on=on
put busbar BUS 8 0
put motor_breaker OUT400 10 0 on=on
put lighting_transformer SMALL 8 2
put line_breaker OUT230 10 2 on=on
put energy_meter METER 12 2
cable armoured_cable GATE load TRAFO "3300 V"
cable feeder_cable TRAFO "400 V" BREAKER line
cable feeder_cable BREAKER load BUS
cable three_core_cable BUS OUT400 line
cable reinforced_cable BUS "L1-L2" SMALL "400 V"
cable reinforced_cable SMALL "230 V" OUT230 line
cable reinforced_cable OUT230 load METER line
trial
site POWER BP-224 0 14
fill reinforced_foundation 15 14 16 14
put step_up_transformer UP 15 14
put grounding_rod - 15 12
put distribution_pole POLE1 13 12
put distribution_pole POLE2 0 4
cable feeder_cable POWER:BUS UP "400 V"
cable overhead_line UP "3300 V" POLE1
cable overhead_line POLE1 POLE2
cable overhead_line POLE2 GATE line
put three_phase_motor MOTOR 15 0
fill concrete_foundation 14 0 15 0
fill load 16 0 23 0 east
cable three_core_cable OUT400 load MOTOR
put arc_floodlight LAMP1 14 2
put arc_floodlight LAMP2 15 3
cable insulated_cable METER load LAMP1
cable insulated_cable METER load LAMP2

```

## Tests

Anyone can run them: open the plan at the design desk and choose **Try it**.

- **Motor and lamps far from the station**
  `POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 wait=300 METER.volts?>205 LAMP1.volts?>205 LAMP2.watts?>330 MOTOR.rpm?>130 TRAFO.watts?>0`
- **A branch is cut off, the other goes on**
  `POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 wait=300 OUT400.on=0 wait=60 MOTOR.rpm?<5 LAMP1.volts?>205 OUT400.on=1 wait=60 MOTOR.rpm?>130`
- **Isolated**
  `POWER:TANK1.water=190 POWER:COAL1=coal*20 POWER:BOILER1.water=120 wait=300 BREAKER.on=0 wait=2 GATE.on=0 wait=30 LAMP1.volts?0 TRAFO.watts?0`

[All plans](README.md)
