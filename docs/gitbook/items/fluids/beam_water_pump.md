# Beam water pump

A rocking beam lifts water while a shaft turns it. The higher the lift, the more torque it takes.

| | |
|---|---|
| Identifier | `beam_water_pump` |
| Era | Era 1.5, Steambridge |
| Category | Water |
| Required research | Stage 10, Phase C: Fluids and conductors |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Hand water pump](../fluids/hand_water_pump.md), 1 [Crankshaft](../materials/crankshaft_assembly.md), 2 [Timber](../materials/timber.md), 1 [Coupling](../materials/coupling.md) → 1 [Beam water pump](../fluids/beam_water_pump.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the right, left; water at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.8 N·m |
| Buffer | none |
| Replaced in place by | [Industrial pump](../fluids/industrial_pump.md), [Electric pump](../electrical/electric_pump.md), [Industrial electric pump](../electrical/electric_industrial_pump.md), [High-capacity pump](../electrical/high_capacity_pump.md) |
| Automation | part of a line |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied
- NEEDS WATER: lead water to its side or pour a bucket in

## Main uses

- Placed in the world.

## Related

[Hand water pump](../fluids/hand_water_pump.md), [Crankshaft](../materials/crankshaft_assembly.md), [Timber](../materials/timber.md), [Coupling](../materials/coupling.md)

[All fluids](README.md)
