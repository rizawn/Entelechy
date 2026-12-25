# Great three-phase motor

7.5 kW at 400 V for a whole line shaft.

| | |
|---|---|
| Identifier | `great_motor` |
| Era | Era III, Electrical Revolution |
| Category | Power |
| Required research | Stage 23, Alternating current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Cage rotor](../materials/cage_rotor.md), 2 [Three-phase stator](../materials/three_phase_stator.md), 1 [Machine casing](../materials/machine_casing.md), 1 [Steel machine frame](../materials/steel_frame.md) → 1 [Great three-phase motor](../electrical/great_motor.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 3 by 1 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
| Input ports | shaft at the front; cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | U, V, W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Rated power | 7500.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 92 % |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [High-capacity pump](../electrical/high_capacity_pump.md), [Multi-head drill](../mining/multi_drill.md), [Earthmover](../manufacturing/earthmover.md)

## Related

[Cage rotor](../materials/cage_rotor.md), [Three-phase stator](../materials/three_phase_stator.md), [Machine casing](../materials/machine_casing.md), [Steel machine frame](../materials/steel_frame.md), [High-capacity pump](../electrical/high_capacity_pump.md), [Multi-head drill](../mining/multi_drill.md), [Earthmover](../manufacturing/earthmover.md)

[All electrical](README.md)
