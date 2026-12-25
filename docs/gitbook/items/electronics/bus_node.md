# Fieldbus node

Four inputs and four outputs at the end of a data cable, far from any controller. When nobody speaks to it any more it switches its outputs off by itself.

| | |
|---|---|
| Identifier | `bus_node` |
| Era | Era VI, Automation |
| Category | Electronics |
| Required research | Stage 52, One cable for all |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Network board](../materials/network_board.md), 1 [Input board](../materials/input_board.md), 1 [Output board](../materials/output_board.md) → 1 [Fieldbus node](../electronics/bus_node.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Network board](../materials/network_board.md), 1 [Input board](../materials/input_board.md), 1 [Output board](../materials/output_board.md) → 1 [Fieldbus node](../electronics/bus_node.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Sealed casing](../materials/sealed_casing.md), 1 [Network board](../materials/network_board.md), 1 [Input board](../materials/input_board.md), 1 [Output board](../materials/output_board.md) → 1 [Fieldbus node](../electronics/bus_node.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, -, IN1, IN2, IN3, IN4, OUT1, OUT2, OUT3, OUT4 |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.6 W |
| Resistance | 160.0 ohm |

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

[Sealed casing](../materials/sealed_casing.md), [Network board](../materials/network_board.md), [Input board](../materials/input_board.md), [Output board](../materials/output_board.md)

[All electronics and computers](README.md)
