# Flow transmitter

Gives 0 to 10 V for what flows through it. [T] sets what 10 V stand for.

| | |
|---|---|
| Identifier | `flow_transmitter` |
| Era | Era VII, Precision Engineering |
| Category | Fluid power |
| Required research | Stage 57, Oil under pressure |
| Workstation | Electronics workbench, Electronics assembler, Assembly station |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Electronics workbench: 1 [Valve block](../materials/valve_block.md), 1 [Encoder disc](../materials/encoder_disc.md), 2 [Photodiode](../components/photodiode.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Flow transmitter](../power/flow_transmitter.md) (needs a [Precision screwdriver](../tools/precision_screwdriver.md) in the bag)
- Electronics assembler: 1 [Valve block](../materials/valve_block.md), 1 [Encoder disc](../materials/encoder_disc.md), 2 [Photodiode](../components/photodiode.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Flow transmitter](../power/flow_transmitter.md) (24.0 N·m, 2.5 runs a minute at 60 rpm)
- Assembly station: 1 [Valve block](../materials/valve_block.md), 1 [Encoder disc](../materials/encoder_disc.md), 2 [Photodiode](../components/photodiode.md), 1 [Operational amplifier](../components/operational_amplifier.md) → 1 [Flow transmitter](../power/flow_transmitter.md) (0.0 N·m, 5.0 runs a minute at 60 rpm)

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
| Posts | +, -, OUT |
| Current | direct and alternating |
| Rated voltage | 10.0 V |
| Rated power | 0.1 W |
| Resistance | 1000.0 ohm |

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

[Valve block](../materials/valve_block.md), [Encoder disc](../materials/encoder_disc.md), [Photodiode](../components/photodiode.md), [Operational amplifier](../components/operational_amplifier.md)

[All power](README.md)
