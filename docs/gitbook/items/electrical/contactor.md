# Contactor

A magnet closes three heavy contacts. The coil takes 230 V, direct or alternating, and 12 W.

| | |
|---|---|
| Identifier | `contactor` |
| Era | Era III, Electrical Revolution |
| Category | Automation |
| Required research | Stage 25, Electromechanical control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Relay for 230 V](../electrical/mains_relay.md), 6 [Contact set](../materials/contact_tip.md), 1 [Copper bar](../materials/copper_bar.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Contactor](../electrical/contactor.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | L1, L2, L3, T1, T2, T3, A1, A2, 13, 14, 21, 22 |
| Current | direct and alternating |
| Rated voltage | 230.0 V |
| Rated power | 12.0 W |

### What its panel says, and what to do

- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Goes into: [Motor of a machine](../materials/drive_kit.md)

## Related

[Relay for 230 V](../electrical/mains_relay.md), [Contact set](../materials/contact_tip.md), [Copper bar](../materials/copper_bar.md), [Switch box](../materials/electrical_enclosure.md), [Motor of a machine](../materials/drive_kit.md)

[All electrical](README.md)
