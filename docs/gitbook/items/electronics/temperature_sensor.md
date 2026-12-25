# Temperature sensor

A bead in a steel tube. Stands against a furnace, kiln or boiler.

| | |
|---|---|
| Identifier | `temperature_sensor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Thermistor](../components/thermistor.md), 2 [Precision resistor](../components/precision_resistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Steel tube](../materials/steel_tube.md) → 1 [Temperature sensor](../electronics/temperature_sensor.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Thermistor](../components/thermistor.md), 2 [Precision resistor](../components/precision_resistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Steel tube](../materials/steel_tube.md) → 1 [Temperature sensor](../electronics/temperature_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Thermistor](../components/thermistor.md), 2 [Precision resistor](../components/precision_resistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Steel tube](../materials/steel_tube.md) → 1 [Temperature sensor](../electronics/temperature_sensor.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
- Scale: Temperature, 0 to 1600 °C or 400 °C or 100 °C.
- Stands against a furnace, kiln or boiler.
- Needs 8 V or more at + and -. A housing or a controller gives 10 V.

## Main uses

- Placed in the world.

## Related

[Thermistor](../components/thermistor.md), [Precision resistor](../components/precision_resistor.md), [Operational amplifier](../components/operational_amplifier.md), [Steel tube](../materials/steel_tube.md)

[All electronics and computers](README.md)
