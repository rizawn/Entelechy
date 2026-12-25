# Flow sensor

Stands against a pump or water pipe and tells how much passes.

| | |
|---|---|
| Identifier | `flow_sensor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Water meter](../instrumentation/water_meter.md), 1 [Photodiode](../components/photodiode.md), 1 [Light-emitting diode](../components/led.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Flow sensor](../electronics/flow_sensor.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Water meter](../instrumentation/water_meter.md), 1 [Photodiode](../components/photodiode.md), 1 [Light-emitting diode](../components/led.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Flow sensor](../electronics/flow_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Water meter](../instrumentation/water_meter.md), 1 [Photodiode](../components/photodiode.md), 1 [Light-emitting diode](../components/led.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Flow sensor](../electronics/flow_sensor.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
- Scale: Flow, 0 to 2.0 l/s or 10 l/s.
- Stands against a pump or a water pipe.
- Needs 8 V or more at + and -. A housing or a controller gives 10 V.

## Main uses

- Placed in the world.

## Related

[Water meter](../instrumentation/water_meter.md), [Photodiode](../components/photodiode.md), [Light-emitting diode](../components/led.md), [Operational amplifier](../components/operational_amplifier.md)

[All electronics and computers](README.md)
