# Small motor

Turns a shaft from 48 V. 45 W at best, from 60 W of current.

| | |
|---|---|
| Identifier | `small_motor` |
| Era | Era 1.5, Steambridge |
| Category | Power |
| Required research | Stage 12, Phase E: Pilot current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Generator rotor](../materials/generator_rotor.md), 1 [Generator stator](../materials/generator_stator.md), 1 [Commutator](../materials/commutator.md), 1 [Brushes](../materials/brush_assembly.md), 1 [Terminal block](../materials/terminal_block.md), 1 [Coupling](../materials/coupling.md) → 1 [Small motor](../power/small_motor.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front; cable terminal |
| Output ports | as input, both ways |
| Energy | it is a power source, see the description |
| Buffer | none |
| Replaced in place by | [Industrial motor](../power/industrial_motor.md), [Direct current motor](../electrical/dc_motor.md), [Heavy direct current motor](../electrical/heavy_dc_motor.md), [Induction motor](../electrical/induction_motor.md), [Three-phase motor](../electrical/three_phase_motor.md), [Great three-phase motor](../electrical/great_motor.md) |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, - |
| Current | direct |
| Rated voltage | 48.0 V |
| Rated power | 45.0 W |
| Rated speed | 120.0 rpm |
| Efficiency | 75 % |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Generator rotor](../materials/generator_rotor.md), [Generator stator](../materials/generator_stator.md), [Commutator](../materials/commutator.md), [Brushes](../materials/brush_assembly.md), [Terminal block](../materials/terminal_block.md), [Coupling](../materials/coupling.md)

[All power](README.md)
