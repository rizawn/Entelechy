# Stepper axis

The cheap one: it only counts its steps. With more than 15 kg it loses some, stands elsewhere than it says and has to go home again.

| | |
|---|---|
| Identifier | `stepper_axis` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 48, Motion |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Stepper motor](../materials/stepper_motor.md), 1 [Stepper drive](../materials/stepper_drive.md), 1 [Ball screw](../materials/ball_screw.md), 2 [Linear rail](../materials/linear_rail.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Stepper axis](../electronics/stepper_axis.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Stepper motor](../materials/stepper_motor.md), 1 [Stepper drive](../materials/stepper_drive.md), 1 [Ball screw](../materials/ball_screw.md), 2 [Linear rail](../materials/linear_rail.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Stepper axis](../electronics/stepper_axis.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Stepper motor](../materials/stepper_motor.md), 1 [Stepper drive](../materials/stepper_drive.md), 1 [Ball screw](../materials/ball_screw.md), 2 [Linear rail](../materials/linear_rail.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Stepper axis](../electronics/stepper_axis.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 4 by 1 cells (one cell is a metre) |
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
| Posts | L, N, +, -, TARGET, ENABLE, RESET, POSITION, READY, HOMED, FAULT |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 150.0 W |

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

[Steel machine frame](../materials/steel_frame.md), [Stepper motor](../materials/stepper_motor.md), [Stepper drive](../materials/stepper_drive.md), [Ball screw](../materials/ball_screw.md), [Linear rail](../materials/linear_rail.md), [Switch box](../materials/electrical_enclosure.md)

[All electronics and computers](README.md)
