# Load shedder

Drops what is behind it when the line sags below 330 V, and takes it back when 380 V have held for a while. [T] sets how long: what matters most comes back first.

| | |
|---|---|
| Identifier | `load_shedder` |
| Era | Era III, Electrical Revolution |
| Category | Switchgear |
| Required research | Stage 27, Stored energy |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Relay for 230 V](../electrical/mains_relay.md), 6 [Contact set](../materials/contact_tip.md), 1 [Time relay](../electrical/time_relay.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Load shedder](../electrical/load_shedder.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | L1, L2, L3, T1, T2, T3 |
| Current | direct and alternating |
| Rated voltage | 400.0 V |
| Rated power | 5.0 W |

### What its panel says, and what to do

- NO CURRENT
- LIVE
- OVERLOAD: the voltage drops for everyone
- TWO SOURCES: only one dynamo may feed a group of cables

## Main uses

- Placed in the world.

## Related

[Relay for 230 V](../electrical/mains_relay.md), [Contact set](../materials/contact_tip.md), [Time relay](../electrical/time_relay.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
