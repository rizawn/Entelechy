# Direct current generator

1500 W at 120 V and 150 rpm. Higher volts need fewer amperes, so the same cable loses six times less than at 48 V.

| | |
|---|---|
| Identifier | `dc_generator` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 22, Direct current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Industrial rotor](../materials/industrial_rotor.md), 1 [Wound stator](../materials/wound_stator.md), 2 [Commutator](../materials/commutator.md), 2 [Brushes](../materials/brush_assembly.md), 1 [Machine casing](../materials/machine_casing.md) → 1 [Direct current generator](../electrical/dc_generator.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | shaft at the back; cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, - |
| Current | makes direct current |
| Rated voltage | 120.0 V |
| Rated power | 1500.0 W |
| Rated speed | 150.0 rpm |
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

- Goes into: [Rotary converter](../electrical/rotary_converter.md)

## Related

[Industrial rotor](../materials/industrial_rotor.md), [Wound stator](../materials/wound_stator.md), [Commutator](../materials/commutator.md), [Brushes](../materials/brush_assembly.md), [Machine casing](../materials/machine_casing.md), [Rotary converter](../electrical/rotary_converter.md)

[All electrical](README.md)
