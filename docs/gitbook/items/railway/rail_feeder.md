# Rail feeder

Faces the rail. The cable from the substation ends here: contact wire leads its plus up to a mast, a copper bond joins its minus to the rails.

| | |
|---|---|
| Identifier | `rail_feeder` |
| Era | Era III, Electrical Revolution |
| Category | Railway |
| Required research | Stage 28, Power for a country |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Switch box](../materials/electrical_enclosure.md), 2 [Terminal block](../materials/terminal_block.md), 1 [Railway insulator](../materials/railway_insulator.md), 1 [Copper bar](../materials/copper_bar.md) → 1 [Rail feeder](../railway/rail_feeder.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | +, - |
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

[Switch box](../materials/electrical_enclosure.md), [Terminal block](../materials/terminal_block.md), [Railway insulator](../materials/railway_insulator.md), [Copper bar](../materials/copper_bar.md)

[All railway](README.md)
