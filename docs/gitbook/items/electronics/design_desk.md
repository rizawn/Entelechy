# Design desk

Draw circuits, test them, keep them as modules and lay out boards. Paper costs nothing: components are only needed for what is built.

| | |
|---|---|
| Identifier | `design_desk` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Electronics |
| Required research | Stage 37, Logic from one gate |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 4 [Planks](../materials/planks.md), 1 [Steel machine frame](../materials/steel_frame.md), 1 [Picture tube](../electronics/screen_tube.md), 1 [Computer supply](../electronics/computer_supply.md), 1 [Keyboard](../electronics/keyboard.md), 1 [Memory chip, 16 by 4](../chips/ic_memory.md) → 1 [Design desk](../electronics/design_desk.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 4 [Planks](../materials/planks.md), 1 [Steel machine frame](../materials/steel_frame.md), 1 [Picture tube](../electronics/screen_tube.md), 1 [Computer supply](../electronics/computer_supply.md), 1 [Keyboard](../electronics/keyboard.md), 1 [Memory chip, 16 by 4](../chips/ic_memory.md) → 1 [Design desk](../electronics/design_desk.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 4 [Planks](../materials/planks.md), 1 [Steel machine frame](../materials/steel_frame.md), 1 [Picture tube](../electronics/screen_tube.md), 1 [Computer supply](../electronics/computer_supply.md), 1 [Keyboard](../electronics/keyboard.md), 1 [Memory chip, 16 by 4](../chips/ic_memory.md) → 1 [Design desk](../electronics/design_desk.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Rated power | 60.0 W |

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

[Planks](../materials/planks.md), [Steel machine frame](../materials/steel_frame.md), [Picture tube](../electronics/screen_tube.md), [Computer supply](../electronics/computer_supply.md), [Keyboard](../electronics/keyboard.md), [Memory chip, 16 by 4](../chips/ic_memory.md)

[All electronics and computers](README.md)
