# Heavy conveyor

Steel plates on two chains, for the largest drills: 1200 pieces a minute from 60 turns of its shaft.

| | |
|---|---|
| Identifier | `heavy_conveyor` |
| Era | Era VII, Precision Engineering |
| Category | Logistics |
| Required research | Stage 63, The precision factory |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Precision conveyor](../logistics/precision_conveyor.md), 1 [Machine plate](../materials/machine_plate.md), 1 [Steel shaft](../power/steel_shaft.md) → 2 [Heavy conveyor](../logistics/heavy_conveyor.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the right, left |
| Output ports | goods at the front |
| Energy | passes the shaft on, friction 1.6 N·m |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Placed in the world.

## Related

[Precision conveyor](../logistics/precision_conveyor.md), [Machine plate](../materials/machine_plate.md), [Steel shaft](../power/steel_shaft.md)

[All logistics](README.md)
