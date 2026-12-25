# Component placer

Sets every part of a design into its holes, in one run.

| | |
|---|---|
| Identifier | `component_placer` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 33, Boards and chips |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Induction motor](../electrical/induction_motor.md), 2 [Precision gear](../materials/precision_gear.md), 12 [NPN transistor](../components/npn_transistor.md), 2 [Solenoid](../electrical/solenoid.md), 1 [Steel machine frame](../materials/steel_frame.md) → 1 [Component placer](../manufacturing/component_placer.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.5 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 400.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 85 % |

### Recipes


### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Induction motor](../electrical/induction_motor.md), [Precision gear](../materials/precision_gear.md), [NPN transistor](../components/npn_transistor.md), [Solenoid](../electrical/solenoid.md), [Steel machine frame](../materials/steel_frame.md)

[All manufacturing](README.md)
