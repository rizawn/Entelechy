# Pilot power meter

Shows what the source can give, what is asked for, what arrives and what the cables lose.

| | |
|---|---|
| Identifier | `electric_meter` |
| Era | Era 1.5, Steambridge |
| Category | Electric |
| Required research | Stage 12, Phase E: Pilot current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Copper coil](../materials/coil.md), 1 [Copper plate](../materials/copper_plate.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Pilot power meter](../instrumentation/electric_meter.md)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | none |
| Buffer | none |
| Replaced in place by | [Distribution panel](../power/distribution_panel.md) |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | 1, 2, 3 |
| Current | direct and alternating |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Distribution panel](../power/distribution_panel.md)

## Related

[Copper coil](../materials/coil.md), [Copper plate](../materials/copper_plate.md), [Terminal block](../materials/terminal_block.md), [Distribution panel](../power/distribution_panel.md)

[All instrumentation](README.md)
