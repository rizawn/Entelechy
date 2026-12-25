# Voltage sensor

Tells the volts at the machine behind it.

| | |
|---|---|
| Identifier | `voltage_sensor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 4 [Precision resistor](../components/precision_resistor.md), 4 [Signal diode](../components/signal_diode.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Voltage sensor](../electronics/voltage_sensor.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 4 [Precision resistor](../components/precision_resistor.md), 4 [Signal diode](../components/signal_diode.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Voltage sensor](../electronics/voltage_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 4 [Precision resistor](../components/precision_resistor.md), 4 [Signal diode](../components/signal_diode.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Voltage sensor](../electronics/voltage_sensor.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
- Scale: Voltage, 0 to 500 V or 50 V or 5000 V.
- Stands against a machine with a cable.
- Needs 8 V or more at + and -. A housing or a controller gives 10 V.

## Main uses

- Placed in the world.

## Related

[Precision resistor](../components/precision_resistor.md), [Signal diode](../components/signal_diode.md), [Operational amplifier](../components/operational_amplifier.md), [Terminal block](../materials/terminal_block.md)

[All electronics and computers](README.md)
