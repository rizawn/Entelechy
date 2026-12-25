# Torque limiter

Slips above 120 N·m, so that one blocked machine does not stop the whole line.

| | |
|---|---|
| Identifier | `torque_limiter` |
| Era | Era II, Industrial Revolution |
| Category | Control |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel plate](../materials/steel_plate.md), 4 [Steel wire](../materials/steel_wire.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Steel bolts](../materials/steel_bolt.md) → 1 [Torque limiter](../power/torque_limiter.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.03 N·m |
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

[Steel plate](../materials/steel_plate.md), [Steel wire](../materials/steel_wire.md), [Steel rod](../materials/steel_rod.md), [Steel bolts](../materials/steel_bolt.md)

[All power](README.md)
