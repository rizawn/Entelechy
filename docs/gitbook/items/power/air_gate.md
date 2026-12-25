# Air gate

What comes from behind goes left while its rod is in and right while it is out. In between nothing passes.

| | |
|---|---|
| Identifier | `air_gate` |
| Era | Era VII, Precision Engineering |
| Category | Fluid power |
| Required research | Stage 58, Air that works |
| Workstation | Workbench, Industrial assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Air cylinder](../materials/air_cylinder.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Linear rail](../materials/linear_rail.md), 2 [Proximity sensor](../electronics/proximity_sensor.md) → 1 [Air gate](../power/air_gate.md) (needs a [Wrench](../tools/wrench.md) in the bag)
- Industrial assembler: 1 [Air cylinder](../materials/air_cylinder.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Linear rail](../materials/linear_rail.md), 2 [Proximity sensor](../electronics/proximity_sensor.md) → 1 [Air gate](../power/air_gate.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Air cylinder](../materials/air_cylinder.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Linear rail](../materials/linear_rail.md), 2 [Proximity sensor](../electronics/proximity_sensor.md) → 1 [Air gate](../power/air_gate.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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

[Air cylinder](../materials/air_cylinder.md), [Steel sheet](../materials/steel_sheet.md), [Linear rail](../materials/linear_rail.md), [Proximity sensor](../electronics/proximity_sensor.md)

[All power](README.md)
