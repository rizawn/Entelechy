# SCARA robot

Two flat joints and a quick hand. The fastest for small parts: 2.1 m around, from above, up to 6 kg.

| | |
|---|---|
| Identifier | `scara_robot` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 50, Arms for every task |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Robot foot](../materials/robot_foot.md), 2 [Robot link](../materials/robot_link.md), 3 [Robot joint](../materials/robot_joint.md), 1 [Ball screw](../materials/ball_screw.md), 1 [Cable harness](../materials/cable_harness.md), 1 [Robot controller](../materials/robot_controller.md), 1 [Teach pendant](../materials/teach_pendant.md) → 1 [SCARA robot](../electronics/scara_robot.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 1 [Robot foot](../materials/robot_foot.md), 2 [Robot link](../materials/robot_link.md), 3 [Robot joint](../materials/robot_joint.md), 1 [Ball screw](../materials/ball_screw.md), 1 [Cable harness](../materials/cable_harness.md), 1 [Robot controller](../materials/robot_controller.md), 1 [Teach pendant](../materials/teach_pendant.md) → 1 [SCARA robot](../electronics/scara_robot.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Robot foot](../materials/robot_foot.md), 2 [Robot link](../materials/robot_link.md), 3 [Robot joint](../materials/robot_joint.md), 1 [Ball screw](../materials/ball_screw.md), 1 [Cable harness](../materials/cable_harness.md), 1 [Robot controller](../materials/robot_controller.md), 1 [Teach pendant](../materials/teach_pendant.md) → 1 [SCARA robot](../electronics/scara_robot.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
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
| Posts | L, N, +, -, IN1, IN2, IN3, IN4, IN5, IN6, OUT1, OUT2, OUT3, OUT4, OUT5, OUT6 |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 800.0 W |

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

[Robot foot](../materials/robot_foot.md), [Robot link](../materials/robot_link.md), [Robot joint](../materials/robot_joint.md), [Ball screw](../materials/ball_screw.md), [Cable harness](../materials/cable_harness.md), [Robot controller](../materials/robot_controller.md), [Teach pendant](../materials/teach_pendant.md)

[All electronics and computers](README.md)
