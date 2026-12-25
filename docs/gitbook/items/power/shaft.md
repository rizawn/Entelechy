# Shaft

Carries rotation to the next machine in line.

| | |
|---|---|
| Identifier | `shaft` |
| Era | Era I, Mechanical Age |
| Category | Transmission |
| Required research | Stage 1, Primitive workshop |
| Workstation | By hand, Mechanical assembler |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- By hand: 2 [Wood](../resources/wood.md) → 1 [Shaft](../power/shaft.md)
- Mechanical assembler: 1 [Wooden rod](../materials/rod.md), 1 [Coupling](../materials/coupling.md) → 2 [Shaft](../power/shaft.md) (7.0 N·m, 5.0 runs a minute at 60 rpm)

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

- Goes into: [Gearbox](../power/gearbox.md), [Belt pulley](../power/pulley.md), [Grindstone](../manufacturing/grinder.md), [Shaft drill](../mining/drill.md), [Shaft on bearings](../power/shaft_bearing.md)

## Related

[Wood](../resources/wood.md), [Wooden rod](../materials/rod.md), [Coupling](../materials/coupling.md), [Gearbox](../power/gearbox.md), [Belt pulley](../power/pulley.md), [Grindstone](../manufacturing/grinder.md), [Shaft drill](../mining/drill.md), [Shaft on bearings](../power/shaft_bearing.md)

[All power](README.md)
