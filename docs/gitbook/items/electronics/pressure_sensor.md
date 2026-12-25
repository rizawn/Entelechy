# Pressure sensor

A skin of steel that bends. Stands against a boiler or steam line.

| | |
|---|---|
| Identifier | `pressure_sensor` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 30, Analog electronics |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 4 [Precision resistor](../components/precision_resistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Industrial seal](../materials/industrial_seal.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Pressure sensor](../electronics/pressure_sensor.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 4 [Precision resistor](../components/precision_resistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Industrial seal](../materials/industrial_seal.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Pressure sensor](../electronics/pressure_sensor.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 4 [Precision resistor](../components/precision_resistor.md), 1 [Operational amplifier](../components/operational_amplifier.md), 1 [Industrial seal](../materials/industrial_seal.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Pressure sensor](../electronics/pressure_sensor.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
- Scale: Pressure, 0 to 100 %.
- Stands against a boiler or steam line.
- Needs 8 V or more at + and -. A housing or a controller gives 10 V.

## Main uses

- Placed in the world.

## Related

[Precision resistor](../components/precision_resistor.md), [Operational amplifier](../components/operational_amplifier.md), [Industrial seal](../materials/industrial_seal.md), [Steel sheet](../materials/steel_sheet.md)

[All electronics and computers](README.md)
