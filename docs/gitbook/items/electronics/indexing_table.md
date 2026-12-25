# Indexing table

A round table with four places. MOVE turns it, LOCK holds it. While it is locked it takes a piece from behind and hands one on in front.

| | |
|---|---|
| Identifier | `indexing_table` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 48, Motion |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Machine casing](../materials/machine_casing.md), 1 [Servo motor](../materials/servo_motor.md), 1 [Servo drive](../materials/servo_drive.md), 1 [Reduction gear](../materials/reduction_gear.md), 4 [Steel plate](../materials/steel_plate.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Indexing table](../electronics/indexing_table.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 1 [Machine casing](../materials/machine_casing.md), 1 [Servo motor](../materials/servo_motor.md), 1 [Servo drive](../materials/servo_drive.md), 1 [Reduction gear](../materials/reduction_gear.md), 4 [Steel plate](../materials/steel_plate.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Indexing table](../electronics/indexing_table.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Machine casing](../materials/machine_casing.md), 1 [Servo motor](../materials/servo_motor.md), 1 [Servo drive](../materials/servo_drive.md), 1 [Reduction gear](../materials/reduction_gear.md), 4 [Steel plate](../materials/steel_plate.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Indexing table](../electronics/indexing_table.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | L, N, +, -, MOVE, LOCK, AT_PLACE, LOCKED, LOADED |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 300.0 W |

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

[Machine casing](../materials/machine_casing.md), [Servo motor](../materials/servo_motor.md), [Servo drive](../materials/servo_drive.md), [Reduction gear](../materials/reduction_gear.md), [Steel plate](../materials/steel_plate.md), [Switch box](../materials/electrical_enclosure.md)

[All electronics and computers](README.md)
