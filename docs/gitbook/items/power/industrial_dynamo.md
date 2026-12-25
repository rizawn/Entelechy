# Industrial dynamo

2400 W at 48 V and 120 rpm. Connect it with reinforced cable: thin cable would burn it all.

| | |
|---|---|
| Identifier | `industrial_dynamo` |
| Era | Era II, Industrial Revolution |
| Category | Electric |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Industrial rotor](../materials/industrial_rotor.md), 1 [Industrial stator](../materials/industrial_stator.md), 1 [Steel machine frame](../materials/steel_frame.md), 2 [Commutator](../materials/commutator.md), 2 [Brushes](../materials/brush_assembly.md), 2 [Terminal block](../materials/terminal_block.md) → 1 [Industrial dynamo](../power/industrial_dynamo.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | shaft at the back; cable terminal |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 1.0 N·m |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, - |
| Current | makes direct current |
| Rated voltage | 48.0 V |
| Rated power | 2400.0 W |
| Rated speed | 120.0 rpm |
| Efficiency | 88 % |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Industrial rotor](../materials/industrial_rotor.md), [Industrial stator](../materials/industrial_stator.md), [Steel machine frame](../materials/steel_frame.md), [Commutator](../materials/commutator.md), [Brushes](../materials/brush_assembly.md), [Terminal block](../materials/terminal_block.md)

[All power](README.md)
