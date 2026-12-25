# Light sensor

Measures the light where it stands.

| | |
|---|---|
| Identifier | `light_sensor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Photoresistor](../components/photoresistor.md), 1 [Precision resistor](../components/precision_resistor.md), 1 [Clear glass](../materials/electronic_glass.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Light sensor](../electronics/light_sensor.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Photoresistor](../components/photoresistor.md), 1 [Precision resistor](../components/precision_resistor.md), 1 [Clear glass](../materials/electronic_glass.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Light sensor](../electronics/light_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Photoresistor](../components/photoresistor.md), 1 [Precision resistor](../components/precision_resistor.md), 1 [Clear glass](../materials/electronic_glass.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Light sensor](../electronics/light_sensor.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, -, S |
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

### Signal

- 1 V at S means nothing, 9 V the end of the scale, 0 V a sensor without current or with a cut cable.
- Scale: Light, 0 to 100 %.
- Stands against what it measures.
- Needs 8 V or more at + and -. A housing or a controller gives 10 V.

## Main uses

- Goes into: [Laser level](../tools/laser_level.md)

## Related

[Photoresistor](../components/photoresistor.md), [Precision resistor](../components/precision_resistor.md), [Clear glass](../materials/electronic_glass.md), [Steel sheet](../materials/steel_sheet.md), [Laser level](../tools/laser_level.md)

[All electronics and computers](README.md)
