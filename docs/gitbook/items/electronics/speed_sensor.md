# Speed sensor

Counts the teeth that pass by. Stands against a turning machine.

| | |
|---|---|
| Identifier | `speed_sensor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Permanent magnet](../materials/permanent_magnet.md), 1 [Signal inductor](../components/signal_inductor.md), 2 [Signal diode](../components/signal_diode.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Speed sensor](../electronics/speed_sensor.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Permanent magnet](../materials/permanent_magnet.md), 1 [Signal inductor](../components/signal_inductor.md), 2 [Signal diode](../components/signal_diode.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Speed sensor](../electronics/speed_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Permanent magnet](../materials/permanent_magnet.md), 1 [Signal inductor](../components/signal_inductor.md), 2 [Signal diode](../components/signal_diode.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Speed sensor](../electronics/speed_sensor.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
- Scale: Speed, 0 to 300 rpm or 1200 rpm.
- Stands against a turning machine.
- Needs 8 V or more at + and -. A housing or a controller gives 10 V.

## Main uses

- Goes into: [Precision drill](../mining/precision_drill.md)

## Related

[Permanent magnet](../materials/permanent_magnet.md), [Signal inductor](../components/signal_inductor.md), [Signal diode](../components/signal_diode.md), [Operational amplifier](../components/operational_amplifier.md), [Precision drill](../mining/precision_drill.md)

[All electronics and computers](README.md)
