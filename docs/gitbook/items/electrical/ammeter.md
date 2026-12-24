# Ammeter

The current passes through it. Tie it into the line, not across.

| | |
|---|---|
| Identifier | `ammeter` |
| Era | Era III, Electrical Revolution |
| Category | Meters |
| Required research | Stage 22, Direct current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Panel ammeter](../electrical/panel_ammeter.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Ammeter](../electrical/ammeter.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | L1, N1, L2, N2 |
| Current | direct and alternating |

### What its panel says, and what to do

- NO CURRENT
- LIVE
- OVERLOAD: the voltage drops for everyone
- TWO SOURCES: only one dynamo may feed a group of cables

## Main uses

- Placed in the world.

## Related

[Panel ammeter](../electrical/panel_ammeter.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
