# Three-phase alternator

5 kW at 400 V on three wires, 50 Hz at 150 rpm. Lamps go between two of its wires, big motors on all three.

| | |
|---|---|
| Identifier | `three_phase_alternator` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 23, Alternating current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Industrial rotor](../materials/industrial_rotor.md), 1 [Three-phase stator](../materials/three_phase_stator.md), 1 [Slip rings](../materials/slip_rings.md), 2 [Brushes](../materials/brush_assembly.md), 1 [Steel machine frame](../materials/steel_frame.md) → 1 [Three-phase alternator](../electrical/three_phase_alternator.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
| Input ports | shaft at the back; cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | U, V, W |
| Current | makes alternating current, three phases |
| Rated voltage | 400.0 V |
| Rated power | 5000.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 92 % |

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

[Industrial rotor](../materials/industrial_rotor.md), [Three-phase stator](../materials/three_phase_stator.md), [Slip rings](../materials/slip_rings.md), [Brushes](../materials/brush_assembly.md), [Steel machine frame](../materials/steel_frame.md)

[All electrical](README.md)
