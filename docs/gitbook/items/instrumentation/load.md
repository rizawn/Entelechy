# Mechanical load

Adds a steady 4 N·m of resistance, for testing a line.

| | |
|---|---|
| Identifier | `load` |
| Era | Era I, Mechanical Age |
| Category | Control |
| Required research | Stage 1, Primitive workshop |
| Workstation | By hand |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- By hand: 2 [Wood](../resources/wood.md), 3 [Stone](../resources/stone.md) → 1 [Mechanical load](../instrumentation/load.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.05 N·m |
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

[Wood](../resources/wood.md), [Stone](../resources/stone.md)

[All instrumentation](README.md)
