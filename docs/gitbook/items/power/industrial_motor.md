# Industrial motor

750 W at the shaft from 48 V. Sets a machine free from the line shaft.

| | |
|---|---|
| Identifier | `industrial_motor` |
| Era | Era II, Industrial Revolution |
| Category | Power |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Industrial rotor](../materials/industrial_rotor.md), 1 [Industrial stator](../materials/industrial_stator.md), 1 [Commutator](../materials/commutator.md), 1 [Brushes](../materials/brush_assembly.md), 1 [Terminal block](../materials/terminal_block.md), 1 [Mounting plate](../materials/mounting_plate.md) → 1 [Industrial motor](../power/industrial_motor.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the front; cable terminal |
| Output ports | as input, both ways |
| Energy | it is a power source, see the description |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, - |
| Current | direct |
| Rated voltage | 48.0 V |
| Rated power | 750.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 80 % |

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

[Industrial rotor](../materials/industrial_rotor.md), [Industrial stator](../materials/industrial_stator.md), [Commutator](../materials/commutator.md), [Brushes](../materials/brush_assembly.md), [Terminal block](../materials/terminal_block.md), [Mounting plate](../materials/mounting_plate.md)

[All power](README.md)
