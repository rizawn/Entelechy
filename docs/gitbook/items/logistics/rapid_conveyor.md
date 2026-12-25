# Rapid conveyor

A smooth plastic belt on ball bearings: 720 pieces a minute from 60 turns of its shaft.

| | |
|---|---|
| Identifier | `rapid_conveyor` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Logistics |
| Required research | Stage 36, Materials engineering |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel sheet](../materials/steel_sheet.md), 1 [Industrial bearing](../materials/industrial_bearing.md), 1 [Polymer sheet](../materials/polymer_sheet.md) → 2 [Rapid conveyor](../logistics/rapid_conveyor.md)
- Industrial assembler: 1 [Steel sheet](../materials/steel_sheet.md), 1 [Industrial bearing](../materials/industrial_bearing.md), 1 [Polymer sheet](../materials/polymer_sheet.md) → 3 [Rapid conveyor](../logistics/rapid_conveyor.md) (40.0 N·m, 5.0 runs a minute at 60 rpm)
- Assembly station: 1 [Steel sheet](../materials/steel_sheet.md), 1 [Industrial bearing](../materials/industrial_bearing.md), 1 [Polymer sheet](../materials/polymer_sheet.md) → 3 [Rapid conveyor](../logistics/rapid_conveyor.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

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

- Goes into: [Precision conveyor](../logistics/precision_conveyor.md)

## Related

[Steel sheet](../materials/steel_sheet.md), [Industrial bearing](../materials/industrial_bearing.md), [Polymer sheet](../materials/polymer_sheet.md), [Precision conveyor](../logistics/precision_conveyor.md)

[All logistics](README.md)
