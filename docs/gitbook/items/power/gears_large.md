# Reduction gears

Quarter speed, four times the torque, reversed direction. Turned around it speeds a waterwheel up.

| | |
|---|---|
| Identifier | `gears_large` |
| Era | Era I, Mechanical Age |
| Category | Transmission |
| Required research | Stage 4, Mechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Large gear](../materials/gear_large.md), 1 [Wooden gear](../materials/gear_wood.md), 1 [Machine frame](../materials/frame.md) → 1 [Reduction gears](../power/gears_large.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.12 N·m |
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

[Large gear](../materials/gear_large.md), [Wooden gear](../materials/gear_wood.md), [Machine frame](../materials/frame.md)

[All power](README.md)
