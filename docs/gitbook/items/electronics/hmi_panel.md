# Operator screen

Shows what the program of a controller wants shown: readings, lamps, alarms, keys and set points. In the row of its controller, or anywhere at its data cable.

| | |
|---|---|
| Identifier | `hmi_panel` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 47, The operator |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Touch glass](../materials/touch_glass.md), 2 [Character display](../components/character_display.md), 1 [Processor board](../materials/core_board.md), 1 [Backplane connector](../materials/backplane_connector.md) → 1 [Operator screen](../electronics/hmi_panel.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Touch glass](../materials/touch_glass.md), 2 [Character display](../components/character_display.md), 1 [Processor board](../materials/core_board.md), 1 [Backplane connector](../materials/backplane_connector.md) → 1 [Operator screen](../electronics/hmi_panel.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Touch glass](../materials/touch_glass.md), 2 [Character display](../components/character_display.md), 1 [Processor board](../materials/core_board.md), 1 [Backplane connector](../materials/backplane_connector.md) → 1 [Operator screen](../electronics/hmi_panel.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, - |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 2.0 W |
| Resistance | 50.0 ohm |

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

[Sealed casing](../materials/sealed_casing.md), [Touch glass](../materials/touch_glass.md), [Character display](../components/character_display.md), [Processor board](../materials/core_board.md), [Backplane connector](../materials/backplane_connector.md)

[All electronics and computers](README.md)
