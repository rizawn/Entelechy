# Brake

Clamps the shaft with up to 300 N·m when applied.

| | |
|---|---|
| Identifier | `brake` |
| Era | Era I, Mechanical Age |
| Category | Control |
| Required research | Stage 4, Mechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Gear blank](../materials/gear_blank.md), 1 [Timber](../materials/timber.md), 2 [Crushed ore](../materials/crushed_ore.md) → 1 [Brake](../power/brake.md)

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

[Gear blank](../materials/gear_blank.md), [Timber](../materials/timber.md), [Crushed ore](../materials/crushed_ore.md)

[All power](README.md)
