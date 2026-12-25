# Voltmeter

Tied across a line it shows its volts.

| | |
|---|---|
| Identifier | `voltmeter` |
| Era | Era III, Electrical Revolution |
| Category | Meters |
| Required research | Stage 22, Direct current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Panel voltmeter](../electrical/panel_voltmeter.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Voltmeter](../electrical/voltmeter.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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

[Panel voltmeter](../electrical/panel_voltmeter.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
