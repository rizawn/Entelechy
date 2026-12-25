# Precision conveyor

Driven by gears instead of slipping rollers: 960 pieces a minute from 60 turns of its shaft.

| | |
|---|---|
| Identifier | `precision_conveyor` |
| Era | Era VI, Automation |
| Category | Logistics |
| Required research | Stage 50, Arms for every task |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Rapid conveyor](../logistics/rapid_conveyor.md), 1 [Precision gear](../materials/precision_gear.md), 2 [Steel rod](../materials/steel_rod.md) → 2 [Precision conveyor](../logistics/precision_conveyor.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the right, left |
| Output ports | goods at the front |
| Energy | passes the shaft on, friction 1.2 N·m |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Goes into: [Heavy conveyor](../logistics/heavy_conveyor.md)

## Related

[Rapid conveyor](../logistics/rapid_conveyor.md), [Precision gear](../materials/precision_gear.md), [Steel rod](../materials/steel_rod.md), [Heavy conveyor](../logistics/heavy_conveyor.md)

[All logistics](README.md)
