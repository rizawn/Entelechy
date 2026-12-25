# Turbo alternator

12 kW at 400 V and 300 rpm, for the shaft of several steam turbines. The heart of a power station.

| | |
|---|---|
| Identifier | `turbo_alternator` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 28, Power for a country |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 4 [Industrial rotor](../materials/industrial_rotor.md), 3 [Three-phase stator](../materials/three_phase_stator.md), 2 [Slip rings](../materials/slip_rings.md), 4 [Brushes](../materials/brush_assembly.md), 3 [Steel machine frame](../materials/steel_frame.md), 4 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Turbo alternator](../electrical/turbo_alternator.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 3 by 1 cells (one cell is a metre) |
| Foundation | class 3: [Heavy machine foundation](../construction/heavy_foundation.md) |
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
| Rated power | 12000.0 W |
| Rated speed | 300.0 rpm |
| Efficiency | 94 % |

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

[Industrial rotor](../materials/industrial_rotor.md), [Three-phase stator](../materials/three_phase_stator.md), [Slip rings](../materials/slip_rings.md), [Brushes](../materials/brush_assembly.md), [Steel machine frame](../materials/steel_frame.md), [Industrial bearing](../materials/industrial_bearing.md)

[All electrical](README.md)
