# Industrial flywheel

Ten times the store of a wooden flywheel. Carries a press through its stroke.

| | |
|---|---|
| Identifier | `industrial_flywheel` |
| Era | Era II, Industrial Revolution |
| Category | Control |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Flywheel rim](../materials/flywheel_rim.md), 1 [Steel rod](../materials/steel_rod.md), 2 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Industrial flywheel](../power/industrial_flywheel.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | shaft at the front, back |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.2 N·m |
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

[Flywheel rim](../materials/flywheel_rim.md), [Steel rod](../materials/steel_rod.md), [Industrial bearing](../materials/industrial_bearing.md)

[All power](README.md)
