# Two-pole breaker

16 A. Lets a motor start and opens on overload. Click to switch, click again after a fault.

| | |
|---|---|
| Identifier | `line_breaker` |
| Era | Era III, Electrical Revolution |
| Category | Switchgear |
| Required research | Stage 22, Direct current |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Electromagnet](../materials/electromagnet.md), 2 [Contact set](../materials/contact_tip.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Two-pole breaker](../electrical/line_breaker.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Carries for good | 16.0 A |

### What its panel says, and what to do

- NO CURRENT
- LIVE
- OVERLOAD: the voltage drops for everyone
- TWO SOURCES: only one dynamo may feed a group of cables

## Main uses

- Placed in the world.

## Related

[Electromagnet](../materials/electromagnet.md), [Contact set](../materials/contact_tip.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
