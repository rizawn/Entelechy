# Belt pulley

A belt links two parallel pulleys up to 8 m apart. It slips when overloaded.

| | |
|---|---|
| Identifier | `pulley` |
| Era | Era I, Mechanical Age |
| Category | Transmission |
| Required research | Stage 3, Mechanical transmission |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Gear blank](../materials/gear_blank.md), 1 [Shaft](../power/shaft.md), 1 [Belt](../materials/belt.md) → 1 [Belt pulley](../power/pulley.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.08 N·m |
| Buffer | none |
| Replaced in place by | [Steel pulley](../power/steel_pulley.md) |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Placed in the world.

## Related

[Gear blank](../materials/gear_blank.md), [Shaft](../power/shaft.md), [Belt](../materials/belt.md)

[All power](README.md)
