# Line pole

A crossarm with three porcelain insulators. Overhead line reaches 24 m to the next one.

| | |
|---|---|
| Identifier | `distribution_pole` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 24, Distribution |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 3 [Timber](../materials/timber.md), 3 [Porcelain insulator](../materials/porcelain.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Line pole](../electrical/distribution_pole.md)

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

[Timber](../materials/timber.md), [Porcelain insulator](../materials/porcelain.md), [Steel bolts](../materials/steel_bolt.md)

[All electrical](README.md)
