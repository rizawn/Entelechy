# Railway mast

Faces the rail and holds the contact wire over its middle. Up to 12 m to the next mast, closer in a curve. Where no wire hangs between two masts, a section ends.

| | |
|---|---|
| Identifier | `catenary_mast` |
| Era | Era III, Electrical Revolution |
| Category | Railway |
| Required research | Stage 28, Power for a country |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel plate](../materials/steel_plate.md), 1 [Steel tube](../materials/steel_tube.md), 1 [Railway insulator](../materials/railway_insulator.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Railway mast](../railway/catenary_mast.md) (needs a [Wrench](../tools/wrench.md) in the bag)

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
| Posts | + |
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

[Steel plate](../materials/steel_plate.md), [Steel tube](../materials/steel_tube.md), [Railway insulator](../materials/railway_insulator.md), [Steel bolts](../materials/steel_bolt.md)

[All railway](README.md)
