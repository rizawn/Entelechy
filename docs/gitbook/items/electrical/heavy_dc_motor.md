# Heavy direct current motor

2 kW at 120 V, for rolling mills and crushers.

| | |
|---|---|
| Identifier | `heavy_dc_motor` |
| Era | Era III, Electrical Revolution |
| Category | Power |
| Required research | Stage 22, Direct current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Industrial rotor](../materials/industrial_rotor.md), 2 [Wound stator](../materials/wound_stator.md), 2 [Commutator](../materials/commutator.md), 2 [Brushes](../materials/brush_assembly.md), 1 [Steel machine frame](../materials/steel_frame.md) → 1 [Heavy direct current motor](../electrical/heavy_dc_motor.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | shaft at the front; cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, - |
| Current | direct |
| Rated voltage | 120.0 V |
| Rated power | 2000.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 88 % |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Traction substation](../railway/traction_substation.md), [Traction motor](../materials/traction_motor.md), [Geared electric drill](../mining/geared_drill.md), [Electric excavator](../manufacturing/electric_excavator.md)

## Related

[Industrial rotor](../materials/industrial_rotor.md), [Wound stator](../materials/wound_stator.md), [Commutator](../materials/commutator.md), [Brushes](../materials/brush_assembly.md), [Steel machine frame](../materials/steel_frame.md), [Traction substation](../railway/traction_substation.md), [Traction motor](../materials/traction_motor.md), [Geared electric drill](../mining/geared_drill.md), [Electric excavator](../manufacturing/electric_excavator.md)

[All electrical](README.md)
