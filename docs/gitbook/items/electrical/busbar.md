# Busbar

Three copper bars on insulators. Sixteen cables may end on it.

| | |
|---|---|
| Identifier | `busbar` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 24, Distribution |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Copper bar](../materials/copper_bar.md), 3 [Porcelain insulator](../materials/porcelain.md), 1 [Steel plate](../materials/steel_plate.md) → 1 [Busbar](../electrical/busbar.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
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
| Posts | L1, L2, L3 |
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

[Copper bar](../materials/copper_bar.md), [Porcelain insulator](../materials/porcelain.md), [Steel plate](../materials/steel_plate.md)

[All electrical](README.md)
