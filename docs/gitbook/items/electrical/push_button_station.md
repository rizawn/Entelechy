# Push buttons

One contact closes and one opens while the button is down.

| | |
|---|---|
| Identifier | `push_button_station` |
| Era | Era III, Electrical Revolution |
| Category | Automation |
| Required research | Stage 25, Electromechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Push button, closing](../electrical/push_button_no.md), 1 [Push button, opening](../electrical/push_button_nc.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Push buttons](../electrical/push_button_station.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | 13, 14, 21, 22 |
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

[Push button, closing](../electrical/push_button_no.md), [Push button, opening](../electrical/push_button_nc.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
