# Signal terminal

Eight screws that join what is led to them. Splits a bus cable into its lines and brings lines together. For signals, not for power.

| | |
|---|---|
| Identifier | `signal_terminal` |
| Era | Era V, Advanced Materials and Circuit Design |
| Category | Electronics |
| Required research | Stage 39, Board engineering |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Polymer casing](../materials/polymer_casing.md), 1 [Cured resin](../materials/cured_resin.md), 12 [Connector pins](../materials/connector_pins.md) → 2 [Signal terminal](../electronics/signal_terminal.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Polymer casing](../materials/polymer_casing.md), 1 [Cured resin](../materials/cured_resin.md), 12 [Connector pins](../materials/connector_pins.md) → 2 [Signal terminal](../electronics/signal_terminal.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Polymer casing](../materials/polymer_casing.md), 1 [Cured resin](../materials/cured_resin.md), 12 [Connector pins](../materials/connector_pins.md) → 2 [Signal terminal](../electronics/signal_terminal.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, -, 1, 2, 3, 4, 5, 6, 7, 8 |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.02 W |
| Resistance | 5000.0 ohm |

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

[Polymer casing](../materials/polymer_casing.md), [Cured resin](../materials/cured_resin.md), [Connector pins](../materials/connector_pins.md)

[All electronics and computers](README.md)
