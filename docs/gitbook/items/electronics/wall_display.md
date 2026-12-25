# Wall display

Three metres of screen for a whole hall. Shows what the program of a controller or control station wants shown.

| | |
|---|---|
| Identifier | `wall_display` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 53, The control room |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Steel machine frame](../materials/steel_frame.md), 3 [Large display](../materials/large_display.md), 1 [Processor board](../materials/core_board.md), 1 [Network board](../materials/network_board.md), 1 [Computer supply](../electronics/computer_supply.md) → 1 [Wall display](../electronics/wall_display.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Steel machine frame](../materials/steel_frame.md), 3 [Large display](../materials/large_display.md), 1 [Processor board](../materials/core_board.md), 1 [Network board](../materials/network_board.md), 1 [Computer supply](../electronics/computer_supply.md) → 1 [Wall display](../electronics/wall_display.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Steel machine frame](../materials/steel_frame.md), 3 [Large display](../materials/large_display.md), 1 [Processor board](../materials/core_board.md), 1 [Network board](../materials/network_board.md), 1 [Computer supply](../electronics/computer_supply.md) → 1 [Wall display](../electronics/wall_display.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

## Machine

| | |
|---|---|
| Dimensions | 1 by 3 cells (one cell is a metre) |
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
| Posts | L, N, +, - |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 200.0 W |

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

[Steel machine frame](../materials/steel_frame.md), [Large display](../materials/large_display.md), [Processor board](../materials/core_board.md), [Network board](../materials/network_board.md), [Computer supply](../electronics/computer_supply.md)

[All electronics and computers](README.md)
