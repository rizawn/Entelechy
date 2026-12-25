# Capacitor bank

Gives motors the current that magnetises them, so that the line does not have to carry it.

| | |
|---|---|
| Identifier | `power_factor_bank` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 23, Alternating current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Paper capacitor](../electrical/capacitor.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Copper bar](../materials/copper_bar.md) → 1 [Capacitor bank](../electrical/power_factor_bank.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | L, N |
| Current | direct and alternating |
| Rated voltage | 400.0 V |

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

[Paper capacitor](../electrical/capacitor.md), [Switch box](../materials/electrical_enclosure.md), [Copper bar](../materials/copper_bar.md)

[All electrical](README.md)
