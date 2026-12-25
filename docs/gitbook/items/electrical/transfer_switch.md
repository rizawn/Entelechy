# Transfer switch

Takes the first source while it is alive and the second when it is not. Never both.

| | |
|---|---|
| Identifier | `transfer_switch` |
| Era | Era III, Electrical Revolution |
| Category | Switchgear |
| Required research | Stage 27, Stored energy |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Relay for 230 V](../electrical/mains_relay.md), 4 [Contact set](../materials/contact_tip.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Transfer switch](../electrical/transfer_switch.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | L1, N1, L2, N2, L, N |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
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

[Relay for 230 V](../electrical/mains_relay.md), [Contact set](../materials/contact_tip.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
