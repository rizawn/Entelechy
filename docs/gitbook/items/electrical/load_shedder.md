# Load shedder

Drops what is behind it when the line stays below 330 V for 3 seconds, and takes it back when 360 V have held for a while. [T] sets how long: what matters most comes back first.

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

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Relay for 230 V](../electrical/mains_relay.md), [Contact set](../materials/contact_tip.md), [Time relay](../electrical/time_relay.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
