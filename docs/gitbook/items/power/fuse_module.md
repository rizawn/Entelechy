# Pilot fuse

Separates its cables when more than 7 A pass. Click it to set it again.

| | |
|---|---|
| Identifier | `fuse_module` |
| Era | Era 1.5, Steambridge |
| Category | Electric |
| Required research | Stage 12, Phase E: Pilot current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Copper wire](../materials/copper_wire.md), 1 [Ceramic insulator](../materials/ceramic_insulator.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Pilot fuse](../power/fuse_module.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | [Circuit breaker](../power/circuit_breaker.md) |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | 1, 2, 3 |
| Current | direct and alternating |
| Carries for good | 7.0 A |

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

[Copper wire](../materials/copper_wire.md), [Ceramic insulator](../materials/ceramic_insulator.md), [Terminal block](../materials/terminal_block.md)

[All power](README.md)
