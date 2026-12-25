# Vehicle stop

A lane with a number. Here a vehicle takes from what stands beside it, puts into it, or charges. [T] gives it the next free number.

| | |
|---|---|
| Identifier | `agv_stop` |
| Era | Era VI, Automation |
| Category | Logistics |
| Required research | Stage 55, Vehicles without drivers |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Vehicle lane](../logistics/agv_lane.md), 1 [Photodiode](../components/photodiode.md), 1 [Polymer casing](../materials/polymer_casing.md) → 1 [Vehicle stop](../logistics/agv_stop.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Vehicle lane](../logistics/agv_lane.md), 1 [Photodiode](../components/photodiode.md), 1 [Polymer casing](../materials/polymer_casing.md) → 1 [Vehicle stop](../logistics/agv_stop.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Vehicle lane](../logistics/agv_lane.md), 1 [Photodiode](../components/photodiode.md), 1 [Polymer casing](../materials/polymer_casing.md) → 1 [Vehicle stop](../logistics/agv_stop.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | none |
| Output ports | none |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### What its panel says, and what to do

- It has no states of its own. The panel shows what is in it and what it is connected to.

## Main uses

- Placed in the world.

## Related

[Vehicle lane](../logistics/agv_lane.md), [Photodiode](../components/photodiode.md), [Polymer casing](../materials/polymer_casing.md)

[All logistics](README.md)
