# Sensor controller

A small controller for four sensors at posts 1 to 4 with a data cable to tell others about them. No relays.

| | |
|---|---|
| Identifier | `sensor_controller` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 35, Control everywhere |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 1 [Copper-clad board](../materials/copper_clad_board.md), 1 [Electronics housing](../electronics/electronics_housing.md) → 1 [Sensor controller](../electronics/sensor_controller.md) (needs a [Fine soldering iron](../tools/fine_soldering_iron.md) in the bag)
- Electronics assembler: 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 1 [Copper-clad board](../materials/copper_clad_board.md), 1 [Electronics housing](../electronics/electronics_housing.md) → 1 [Sensor controller](../electronics/sensor_controller.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 1 [Copper-clad board](../materials/copper_clad_board.md), 1 [Electronics housing](../electronics/electronics_housing.md) → 1 [Sensor controller](../electronics/sensor_controller.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | L, N, +, -, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 |
| Current | direct and alternating |
| Rated voltage | 24.0 V |
| Takes in | 60.0 V |
| Rated power | 20.0 W |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

### Posts and pins

- Posts: 1 A0   2 A1   3 A2   4 A3   5 P0   6 P1   7 P2   8 P3   9 P4   10 P5   11 P6   12 P7.
- Leaves the works with the program "Tell the readings": Sends what stands at A0 to A3 to everyone on the data cable, once a second.

## Main uses

- Goes into: [Precision drill](../mining/precision_drill.md)

## Related

[Microcontroller](../chips/microcontroller.md), [Serial interface](../components/serial_interface.md), [Copper-clad board](../materials/copper_clad_board.md), [Electronics housing](../electronics/electronics_housing.md), [Precision drill](../mining/precision_drill.md)

[All electronics and computers](README.md)
