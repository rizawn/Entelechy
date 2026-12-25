# Electronics housing

Takes a finished board or a breadboard out of the laboratory. 12 to 60 V at L and N; it makes 10 V for its board and for sensors at + and -. Posts 1 to 12 are the screws of the board, K1 to K4 the contacts of its relay modules.

| | |
|---|---|
| Identifier | `electronics_housing` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 33, Boards and chips |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Switch box](../materials/electrical_enclosure.md), 4 [Terminal strip](../electrical/terminal_strip.md), 4 [Rectifier diode](../components/rectifier_diode.md), 1 [Voltage regulator](../components/voltage_regulator.md), 1 [Reservoir capacitor](../components/reservoir_capacitor.md) → 1 [Electronics housing](../electronics/electronics_housing.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Switch box](../materials/electrical_enclosure.md), 4 [Terminal strip](../electrical/terminal_strip.md), 4 [Rectifier diode](../components/rectifier_diode.md), 1 [Voltage regulator](../components/voltage_regulator.md), 1 [Reservoir capacitor](../components/reservoir_capacitor.md) → 1 [Electronics housing](../electronics/electronics_housing.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Switch box](../materials/electrical_enclosure.md), 4 [Terminal strip](../electrical/terminal_strip.md), 4 [Rectifier diode](../components/rectifier_diode.md), 1 [Voltage regulator](../components/voltage_regulator.md), 1 [Reservoir capacitor](../components/reservoir_capacitor.md) → 1 [Electronics housing](../electronics/electronics_housing.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | L, N, +, -, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, K1, K1', K2, K2', K3, K3', K4, K4' |
| Current | direct and alternating |
| Rated voltage | 24.0 V |
| Takes in | 60.0 V |
| Rated power | 60.0 W |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Sensor controller](../electronics/sensor_controller.md), [Pump controller](../electronics/motor_controller.md), [Industrial controller](../electronics/industrial_controller.md), [Control rack](../electronics/control_rack.md), [Laser level](../tools/laser_level.md)

## Related

[Switch box](../materials/electrical_enclosure.md), [Terminal strip](../electrical/terminal_strip.md), [Rectifier diode](../components/rectifier_diode.md), [Voltage regulator](../components/voltage_regulator.md), [Reservoir capacitor](../components/reservoir_capacitor.md), [Sensor controller](../electronics/sensor_controller.md), [Pump controller](../electronics/motor_controller.md), [Industrial controller](../electronics/industrial_controller.md), [Control rack](../electronics/control_rack.md), [Laser level](../tools/laser_level.md)

[All electronics and computers](README.md)
