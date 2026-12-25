# Hydraulic lift

Takes up to 20 pieces from behind while it is down and gives them to the front when it is up. A shut valve holds it where it is.

| | |
|---|---|
| Identifier | `hydraulic_lift` |
| Era | Era VII, Precision Engineering |
| Category | Fluid power |
| Required research | Stage 57, Oil under pressure |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 3 [Steel plate](../materials/steel_plate.md), 2 [Linear rail](../materials/linear_rail.md), 8 [Steel bolts](../materials/steel_bolt.md) → 1 [Hydraulic lift](../power/hydraulic_lift.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 2 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 3 [Steel plate](../materials/steel_plate.md), 2 [Linear rail](../materials/linear_rail.md), 8 [Steel bolts](../materials/steel_bolt.md) → 1 [Hydraulic lift](../power/hydraulic_lift.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 2 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 3 [Steel plate](../materials/steel_plate.md), 2 [Linear rail](../materials/linear_rail.md), 8 [Steel bolts](../materials/steel_bolt.md) → 1 [Hydraulic lift](../power/hydraulic_lift.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, -, HOME, END |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.2 W |
| Resistance | 500.0 ohm |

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

[Hydraulic cylinder](../materials/hydraulic_cylinder.md), [Steel plate](../materials/steel_plate.md), [Linear rail](../materials/linear_rail.md), [Steel bolts](../materials/steel_bolt.md)

[All power](README.md)
