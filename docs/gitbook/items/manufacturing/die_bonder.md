# Die bonder

Glues a die onto its frame and sews it to the leads with wire as thin as a hair.

| | |
|---|---|
| Identifier | `die_bonder` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 33, Boards and chips |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Induction motor](../electrical/induction_motor.md), 2 [Precision gear](../materials/precision_gear.md), 2 [Solenoid](../electrical/solenoid.md), 1 [Clear glass](../materials/electronic_glass.md), 8 [NPN transistor](../components/npn_transistor.md) → 1 [Die bonder](../manufacturing/die_bonder.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.3 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 250.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 82 % |

### Recipes

- 2 [Logic die](../materials/logic_die.md), 1 [Lead frame](../materials/lead_frame.md), 2 [Bonding wire](../materials/bonding_wire.md) → 2 [Mounted logic die](../materials/mounted_logic_die.md) (4.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Memory die](../materials/memory_die.md), 1 [Lead frame](../materials/lead_frame.md), 2 [Bonding wire](../materials/bonding_wire.md) → 1 [Mounted memory die](../materials/mounted_memory_die.md) (4.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Processor die](../materials/processor_die.md), 1 [Lead frame](../materials/lead_frame.md), 4 [Bonding wire](../materials/bonding_wire.md) → 1 [Mounted processor die](../materials/mounted_processor_die.md) (4.0 N·m, 7.5 runs a minute at 60 rpm)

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

[Induction motor](../electrical/induction_motor.md), [Precision gear](../materials/precision_gear.md), [Solenoid](../electrical/solenoid.md), [Clear glass](../materials/electronic_glass.md), [NPN transistor](../components/npn_transistor.md)

[All manufacturing](README.md)
