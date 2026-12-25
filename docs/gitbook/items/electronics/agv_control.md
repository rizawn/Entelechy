# Vehicle control

Put it beside a lane: it speaks to every vehicle on the lanes joined to it. A controller tells it which vehicle goes to which stop.

| | |
|---|---|
| Identifier | `agv_control` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 55, Vehicles without drivers |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Processor board](../materials/core_board.md), 1 [Network board](../materials/network_board.md), 1 [Computer supply](../electronics/computer_supply.md), 4 [Guide wire](../materials/guide_wire.md) → 1 [Vehicle control](../electronics/agv_control.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Processor board](../materials/core_board.md), 1 [Network board](../materials/network_board.md), 1 [Computer supply](../electronics/computer_supply.md), 4 [Guide wire](../materials/guide_wire.md) → 1 [Vehicle control](../electronics/agv_control.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Processor board](../materials/core_board.md), 1 [Network board](../materials/network_board.md), 1 [Computer supply](../electronics/computer_supply.md), 4 [Guide wire](../materials/guide_wire.md) → 1 [Vehicle control](../electronics/agv_control.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | L, N, +, - |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 100.0 W |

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

[Sealed casing](../materials/sealed_casing.md), [Processor board](../materials/core_board.md), [Network board](../materials/network_board.md), [Computer supply](../electronics/computer_supply.md), [Guide wire](../materials/guide_wire.md)

[All electronics and computers](README.md)
