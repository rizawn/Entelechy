# Industrial controller

Four sensors at 1 to 4, two switched inputs at 5 and 6, four relay contacts K1 to K4 and a data cable. For a whole machine hall.

| | |
|---|---|
| Identifier | `industrial_controller` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electronics |
| Required research | Stage 35, Control everywhere |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 4 [Relay module](../components/relay_board.md), 2 [Copper-clad board](../materials/copper_clad_board.md), 1 [Electronics housing](../electronics/electronics_housing.md) → 1 [Industrial controller](../electronics/industrial_controller.md) (needs a [Fine soldering iron](../tools/fine_soldering_iron.md) in the bag)
- Electronics assembler: 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 4 [Relay module](../components/relay_board.md), 2 [Copper-clad board](../materials/copper_clad_board.md), 1 [Electronics housing](../electronics/electronics_housing.md) → 1 [Industrial controller](../electronics/industrial_controller.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Microcontroller](../chips/microcontroller.md), 1 [Serial interface](../components/serial_interface.md), 4 [Relay module](../components/relay_board.md), 2 [Copper-clad board](../materials/copper_clad_board.md), 1 [Electronics housing](../electronics/electronics_housing.md) → 1 [Industrial controller](../electronics/industrial_controller.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Rated power | 40.0 W |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

### Posts and pins

- Posts: 1 A0   2 A1   3 A2   4 A3   5 P4   6 P5   7 P6   8 P7   K1 P0   K2 P1   K3 P2   K4 P3.
- Leaves the works with the program "Four limits": Four sensors, four relays: each relay is on while its sensor is above a quarter of its scale. Orders 1 and 0 over the data cable release and stop all.

## Main uses

- Placed in the world.

## Related

[Microcontroller](../chips/microcontroller.md), [Serial interface](../components/serial_interface.md), [Relay module](../components/relay_board.md), [Copper-clad board](../materials/copper_clad_board.md), [Electronics housing](../electronics/electronics_housing.md)

[All electronics and computers](README.md)
