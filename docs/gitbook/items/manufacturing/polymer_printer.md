# Polymer printer

Lays a part down out of wire, layer on layer. It needs no tools and no clamp, and more time. Half a minute without current and the part comes loose.

| | |
|---|---|
| Identifier | `polymer_printer` |
| Era | Era VII, Precision Engineering |
| Category | Processing |
| Required research | Stage 61, Printed and measured |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Frame rail](../materials/frame_rail.md), 1 [Print head](../materials/print_head.md), 1 [Heated plate](../materials/heated_plate.md), 3 [Stepper motor](../materials/stepper_motor.md), 3 [Stepper drive](../materials/stepper_drive.md), 1 [Processor board](../materials/core_board.md) → 1 [Polymer printer](../manufacturing/polymer_printer.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 6 [Frame rail](../materials/frame_rail.md), 1 [Print head](../materials/print_head.md), 1 [Heated plate](../materials/heated_plate.md), 3 [Stepper motor](../materials/stepper_motor.md), 3 [Stepper drive](../materials/stepper_drive.md), 1 [Processor board](../materials/core_board.md) → 1 [Polymer printer](../manufacturing/polymer_printer.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 6 [Frame rail](../materials/frame_rail.md), 1 [Print head](../materials/print_head.md), 1 [Heated plate](../materials/heated_plate.md), 3 [Stepper motor](../materials/stepper_motor.md), 3 [Stepper drive](../materials/stepper_drive.md), 1 [Processor board](../materials/core_board.md) → 1 [Polymer printer](../manufacturing/polymer_printer.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N, +, -, START, STOP, CLAMPED, RESET, READY, RUN, DONE, ALARM |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 1300.0 W |

### Recipes

- 7 [Printing wire](../materials/print_wire.md) → 1 [Polymer casing](../materials/polymer_casing.md)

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

[Frame rail](../materials/frame_rail.md), [Print head](../materials/print_head.md), [Heated plate](../materials/heated_plate.md), [Stepper motor](../materials/stepper_motor.md), [Stepper drive](../materials/stepper_drive.md), [Processor board](../materials/core_board.md)

[All manufacturing](README.md)
