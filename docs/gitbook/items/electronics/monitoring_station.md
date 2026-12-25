# Monitoring station

Shows and records what controllers send it over the data cable, and sends them orders.

| | |
|---|---|
| Identifier | `monitoring_station` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 35, Control everywhere |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Computer case](../electronics/computer_case.md), 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 2 [Picture tube](../electronics/screen_tube.md), 1 [Computer supply](../electronics/computer_supply.md), 4 [Push button, closing](../electrical/push_button_no.md) → 1 [Monitoring station](../electronics/monitoring_station.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Computer case](../electronics/computer_case.md), 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 2 [Picture tube](../electronics/screen_tube.md), 1 [Computer supply](../electronics/computer_supply.md), 4 [Push button, closing](../electrical/push_button_no.md) → 1 [Monitoring station](../electronics/monitoring_station.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Computer case](../electronics/computer_case.md), 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 2 [Picture tube](../electronics/screen_tube.md), 1 [Computer supply](../electronics/computer_supply.md), 4 [Push button, closing](../electrical/push_button_no.md) → 1 [Monitoring station](../electronics/monitoring_station.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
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
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 80.0 W |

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

[Computer case](../electronics/computer_case.md), [Microcontroller](../chips/microcontroller.md), [Serial interface](../components/serial_interface.md), [Picture tube](../electronics/screen_tube.md), [Computer supply](../electronics/computer_supply.md), [Push button, closing](../electrical/push_button_no.md)

[All electronics and computers](README.md)
