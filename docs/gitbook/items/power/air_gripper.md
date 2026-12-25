# Air pick unit

Jaws on a sliding arm. Air in G closes them on a piece behind, the arm carries it to the front, and without air they let go, wherever that is.

| | |
|---|---|
| Identifier | `air_gripper` |
| Era | Era VII, Precision Engineering |
| Category | Fluid power |
| Required research | Stage 58, Air that works |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Air cylinder](../materials/air_cylinder.md), 1 [Air jaws](../materials/air_jaws.md), 2 [Linear rail](../materials/linear_rail.md), 1 [Steel machine frame](../materials/steel_frame.md), 2 [Proximity sensor](../electronics/proximity_sensor.md) → 1 [Air pick unit](../power/air_gripper.md) (needs a [Adjustable wrench](../tools/adjustable_wrench.md) in the bag)
- Industrial assembler: 2 [Air cylinder](../materials/air_cylinder.md), 1 [Air jaws](../materials/air_jaws.md), 2 [Linear rail](../materials/linear_rail.md), 1 [Steel machine frame](../materials/steel_frame.md), 2 [Proximity sensor](../electronics/proximity_sensor.md) → 1 [Air pick unit](../power/air_gripper.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 2 [Air cylinder](../materials/air_cylinder.md), 1 [Air jaws](../materials/air_jaws.md), 2 [Linear rail](../materials/linear_rail.md), 1 [Steel machine frame](../materials/steel_frame.md), 2 [Proximity sensor](../electronics/proximity_sensor.md) → 1 [Air pick unit](../power/air_gripper.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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

[Air cylinder](../materials/air_cylinder.md), [Air jaws](../materials/air_jaws.md), [Linear rail](../materials/linear_rail.md), [Steel machine frame](../materials/steel_frame.md), [Proximity sensor](../electronics/proximity_sensor.md)

[All power](README.md)
