# Steel shaft

Runs in greased bronze. Twelve times less drag than a wooden shaft.

| | |
|---|---|
| Identifier | `steel_shaft` |
| Era | Era II, Industrial Revolution |
| Category | Transmission |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel rod](../materials/steel_rod.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 2 [Steel shaft](../power/steel_shaft.md)
- Industrial assembler: 1 [Steel rod](../materials/steel_rod.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 2 [Steel shaft](../power/steel_shaft.md) (40.0 N·m, 7.5 runs a minute at 60 rpm)
- Assembly station: 1 [Steel rod](../materials/steel_rod.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 2 [Steel shaft](../power/steel_shaft.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.004 N·m |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Goes into: [Hydraulic motor](../power/hydraulic_motor.md), [Reinforced steam drill](../mining/reinforced_drill.md), [Geared electric drill](../mining/geared_drill.md), [Multi-head drill](../mining/multi_drill.md), [Heavy conveyor](../logistics/heavy_conveyor.md)

## Related

[Steel rod](../materials/steel_rod.md), [Industrial bearing](../materials/industrial_bearing.md), [Hydraulic motor](../power/hydraulic_motor.md), [Reinforced steam drill](../mining/reinforced_drill.md), [Geared electric drill](../mining/geared_drill.md), [Multi-head drill](../mining/multi_drill.md), [Heavy conveyor](../logistics/heavy_conveyor.md)

[All power](README.md)
