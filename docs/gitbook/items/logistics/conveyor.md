# Conveyor

Carries items ahead while a shaft from the side turns it. Conveyors in a row share the drive.

| | |
|---|---|
| Identifier | `conveyor` |
| Era | Era I, Mechanical Age |
| Category | Logistics |
| Required research | Stage 6, Industrial automation |
| Workstation | Workbench, Mechanical assembler |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Planks](../materials/planks.md), 1 [Wooden rod](../materials/rod.md), 1 [Belt](../materials/belt.md) → 1 [Conveyor](../logistics/conveyor.md)
- Mechanical assembler: 1 [Planks](../materials/planks.md), 1 [Wooden rod](../materials/rod.md), 1 [Belt](../materials/belt.md) → 2 [Conveyor](../logistics/conveyor.md) (10.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the right, left |
| Output ports | goods at the front |
| Energy | passes the shaft on, friction 1.5 N·m |
| Buffer | none |
| Replaced in place by | [Industrial conveyor](../logistics/fast_conveyor.md), [Electric conveyor](../electrical/electric_conveyor.md), [Rapid conveyor](../logistics/rapid_conveyor.md), [Precision conveyor](../logistics/precision_conveyor.md), [Heavy conveyor](../logistics/heavy_conveyor.md) |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Goes into: [Inclined conveyor](../logistics/inclined_conveyor.md)

## Related

[Planks](../materials/planks.md), [Wooden rod](../materials/rod.md), [Belt](../materials/belt.md), [Inclined conveyor](../logistics/inclined_conveyor.md)

[All logistics](README.md)
