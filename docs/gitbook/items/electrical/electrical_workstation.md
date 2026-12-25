# Electrical workstation

A bench for circuits: mount parts, wire their posts, switch on and measure. Also makes finer electrical parts than a workbench.

| | |
|---|---|
| Identifier | `electrical_workstation` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 22, Direct current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 4 [Planks](../materials/planks.md), 2 [Meter movement](../materials/meter_movement.md), 4 [Terminal block](../materials/terminal_block.md) → 1 [Electrical workstation](../electrical/electrical_workstation.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal |
| Output ports | as input, both ways |
| Energy | current, see below |
| Buffer | none |
| Replaced in place by | none |
| Automation | part of a line |

### Electrical

| | |
|---|---|
| Posts | 1, 2, 3, 4, 5, 6, 7, 8 |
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

[Steel machine frame](../materials/steel_frame.md), [Planks](../materials/planks.md), [Meter movement](../materials/meter_movement.md), [Terminal block](../materials/terminal_block.md)

[All electrical](README.md)
