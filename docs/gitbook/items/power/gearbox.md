# Gearbox

Selectable ratio. It shifts only at a standstill, so put a clutch between it and the power source.

| | |
|---|---|
| Identifier | `gearbox` |
| Era | Era I, Mechanical Age |
| Category | Transmission |
| Required research | Stage 3, Mechanical transmission |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine frame](../materials/frame.md), 3 [Wooden gear](../materials/gear_wood.md), 2 [Shaft](../power/shaft.md) → 1 [Gearbox](../power/gearbox.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.15 N·m |
| Buffer | none |
| Replaced in place by | [Industrial gearbox](../power/industrial_gearbox.md) |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Placed in the world.

## Related

[Machine frame](../materials/frame.md), [Wooden gear](../materials/gear_wood.md), [Shaft](../power/shaft.md)

[All power](README.md)
