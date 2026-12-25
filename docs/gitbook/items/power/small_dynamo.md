# Small dynamo

Turns shaft power into 48 V, at most 320 W. It wants 120 rpm and gives back three quarters.

| | |
|---|---|
| Identifier | `small_dynamo` |
| Era | Era 1.5, Steambridge |
| Category | Electric |
| Required research | Stage 12, Phase E: Pilot current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Generator rotor](../materials/generator_rotor.md), 1 [Generator stator](../materials/generator_stator.md), 1 [Commutator](../materials/commutator.md), 1 [Brushes](../materials/brush_assembly.md), 1 [Terminal block](../materials/terminal_block.md), 1 [Machine frame](../materials/frame.md) → 1 [Small dynamo](../power/small_dynamo.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; cable terminal |
| Output ports | as input, both ways |
| Energy | passes the shaft on, friction 0.4 N·m |
| Buffer | none |
| Replaced in place by | [Industrial dynamo](../power/industrial_dynamo.md), [Direct current generator](../electrical/dc_generator.md), [Single-phase alternator](../electrical/alternator.md), [Three-phase alternator](../electrical/three_phase_alternator.md), [Turbo alternator](../electrical/turbo_alternator.md) |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | +, - |
| Current | makes direct current |
| Rated voltage | 48.0 V |
| Rated power | 320.0 W |
| Rated speed | 120.0 rpm |
| Efficiency | 85 % |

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

- Goes into: [Steam-electric converter](../power/steam_converter.md), [Battery charger](../electrical/battery_charger.md)

## Related

[Generator rotor](../materials/generator_rotor.md), [Generator stator](../materials/generator_stator.md), [Commutator](../materials/commutator.md), [Brushes](../materials/brush_assembly.md), [Terminal block](../materials/terminal_block.md), [Machine frame](../materials/frame.md), [Steam-electric converter](../power/steam_converter.md), [Battery charger](../electrical/battery_charger.md)

[All power](README.md)
