# Board tester

A bed of needles. Compares every connection of a soldered board with its design before it is called finished.

| | |
|---|---|
| Identifier | `board_tester` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 33, Boards and chips |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 24 [Spring](../materials/steel_spring.md), 1 [Induction motor](../electrical/induction_motor.md), 1 [Lamp row](../components/led_array.md), 2 [Comparator chip](../chips/ic_comparator.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Board tester](../manufacturing/board_tester.md) (needs a [Wrench](../tools/wrench.md) in the bag)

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

[Spring](../materials/steel_spring.md), [Induction motor](../electrical/induction_motor.md), [Lamp row](../components/led_array.md), [Comparator chip](../chips/ic_comparator.md), [Switch box](../materials/electrical_enclosure.md)

[All manufacturing](README.md)
