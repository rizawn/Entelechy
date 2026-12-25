# Frequency meter

Shows how often the current turns round in a second.

| | |
|---|---|
| Identifier | `frequency_meter` |
| Era | Era III, Electrical Revolution |
| Category | Meters |
| Required research | Stage 23, Alternating current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Meter movement](../materials/meter_movement.md), 6 [Spring](../materials/steel_spring.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Frequency meter](../electrical/frequency_meter.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | 1, 2 |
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

[Meter movement](../materials/meter_movement.md), [Spring](../materials/steel_spring.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
