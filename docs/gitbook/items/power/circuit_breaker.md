# Circuit breaker

Opens by itself above 40 A. Click it to set it again.

| | |
|---|---|
| Identifier | `circuit_breaker` |
| Era | Era II, Industrial Revolution |
| Category | Electric |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel sheet](../materials/steel_sheet.md), 1 [Copper coil](../materials/coil.md), 1 [Terminal block](../materials/terminal_block.md), 1 [Steel wire](../materials/steel_wire.md) → 1 [Circuit breaker](../power/circuit_breaker.md)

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
| Posts | 1, 2, 3 |
| Current | direct and alternating |
| Carries for good | 40.0 A |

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

[Steel sheet](../materials/steel_sheet.md), [Copper coil](../materials/coil.md), [Terminal block](../materials/terminal_block.md), [Steel wire](../materials/steel_wire.md)

[All power](README.md)
