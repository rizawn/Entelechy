# Stacker crane

Stands at the head of its aisle and carries up to 40 pieces from one place to another. A controller gives it jobs by number, so none is done twice.

| | |
|---|---|
| Identifier | `stacker_crane` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 54, The warehouse |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Crane mast](../materials/crane_mast.md), 1 [Telescopic fork](../materials/telescopic_fork.md), 2 [Servo motor](../materials/servo_motor.md), 2 [Reduction gear](../materials/reduction_gear.md), 3 [Servo drive](../materials/servo_drive.md), 1 [Processor board](../materials/core_board.md), 1 [Network board](../materials/network_board.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Cable harness](../materials/cable_harness.md) → 1 [Stacker crane](../electronics/stacker_crane.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 1 [Crane mast](../materials/crane_mast.md), 1 [Telescopic fork](../materials/telescopic_fork.md), 2 [Servo motor](../materials/servo_motor.md), 2 [Reduction gear](../materials/reduction_gear.md), 3 [Servo drive](../materials/servo_drive.md), 1 [Processor board](../materials/core_board.md), 1 [Network board](../materials/network_board.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Cable harness](../materials/cable_harness.md) → 1 [Stacker crane](../electronics/stacker_crane.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Crane mast](../materials/crane_mast.md), 1 [Telescopic fork](../materials/telescopic_fork.md), 2 [Servo motor](../materials/servo_motor.md), 2 [Reduction gear](../materials/reduction_gear.md), 3 [Servo drive](../materials/servo_drive.md), 1 [Processor board](../materials/core_board.md), 1 [Network board](../materials/network_board.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Cable harness](../materials/cable_harness.md) → 1 [Stacker crane](../electronics/stacker_crane.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | L, N, +, - |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 3000.0 W |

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

[Crane mast](../materials/crane_mast.md), [Telescopic fork](../materials/telescopic_fork.md), [Servo motor](../materials/servo_motor.md), [Reduction gear](../materials/reduction_gear.md), [Servo drive](../materials/servo_drive.md), [Processor board](../materials/core_board.md), [Network board](../materials/network_board.md), [Switch box](../materials/electrical_enclosure.md), [Cable harness](../materials/cable_harness.md)

[All electronics and computers](README.md)
