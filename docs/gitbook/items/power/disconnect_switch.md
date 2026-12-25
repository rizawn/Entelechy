# Disconnect switch

Cuts a heavy line off, so that it can be worked on.

| | |
|---|---|
| Identifier | `disconnect_switch` |
| Era | Era II, Industrial Revolution |
| Category | Electric |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel sheet](../materials/steel_sheet.md), 1 [Terminal block](../materials/terminal_block.md), 2 [Ceramic insulator](../materials/ceramic_insulator.md), 1 [Steel rod](../materials/steel_rod.md) → 1 [Disconnect switch](../power/disconnect_switch.md)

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

[Steel sheet](../materials/steel_sheet.md), [Terminal block](../materials/terminal_block.md), [Ceramic insulator](../materials/ceramic_insulator.md), [Steel rod](../materials/steel_rod.md)

[All power](README.md)
