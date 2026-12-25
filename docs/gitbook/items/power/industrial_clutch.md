# Industrial clutch

Connects and separates shafts under full load, up to 1000 N·m.

| | |
|---|---|
| Identifier | `industrial_clutch` |
| Era | Era II, Industrial Revolution |
| Category | Control |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel plate](../materials/steel_plate.md), 4 [Steel wire](../materials/steel_wire.md), 1 [Industrial bearing](../materials/industrial_bearing.md), 1 [Coupling](../materials/coupling.md) → 1 [Industrial clutch](../power/industrial_clutch.md)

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

[Steel plate](../materials/steel_plate.md), [Steel wire](../materials/steel_wire.md), [Industrial bearing](../materials/industrial_bearing.md), [Coupling](../materials/coupling.md)

[All power](README.md)
