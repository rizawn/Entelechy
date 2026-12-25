# Steel pulley

A reinforced belt between two of them pulls 600 N·m before it slips.

| | |
|---|---|
| Identifier | `steel_pulley` |
| Era | Era II, Industrial Revolution |
| Category | Transmission |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machined gear](../materials/steel_gear.md), 1 [Steel rod](../materials/steel_rod.md), 2 [Reinforced rubber](../materials/reinforced_rubber.md) → 1 [Steel pulley](../power/steel_pulley.md)
- Industrial assembler: 1 [Machined gear](../materials/steel_gear.md), 1 [Steel rod](../materials/steel_rod.md), 2 [Reinforced rubber](../materials/reinforced_rubber.md) → 1 [Steel pulley](../power/steel_pulley.md) (40.0 N·m, 5.0 runs a minute at 60 rpm)
- Assembly station: 1 [Machined gear](../materials/steel_gear.md), 1 [Steel rod](../materials/steel_rod.md), 2 [Reinforced rubber](../materials/reinforced_rubber.md) → 1 [Steel pulley](../power/steel_pulley.md) (0.0 N·m, 15.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.04 N·m |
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

[Machined gear](../materials/steel_gear.md), [Steel rod](../materials/steel_rod.md), [Reinforced rubber](../materials/reinforced_rubber.md)

[All power](README.md)
