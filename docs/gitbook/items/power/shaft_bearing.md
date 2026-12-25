# Shaft on bearings

A shaft in copper bushings. It drags six times less, which counts on long lines.

| | |
|---|---|
| Identifier | `shaft_bearing` |
| Era | Era I, Mechanical Age |
| Category | Transmission |
| Required research | Stage 4, Mechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Shaft](../power/shaft.md), 1 [Bearing](../materials/bearing.md) → 1 [Shaft on bearings](../power/shaft_bearing.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.008 N·m |
| Buffer | none |
| Replaced in place by | [Steel shaft](../power/steel_shaft.md) |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Placed in the world.

## Related

[Shaft](../power/shaft.md), [Bearing](../materials/bearing.md)

[All power](README.md)
