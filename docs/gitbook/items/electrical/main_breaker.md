# Main breaker

80 A on three wires, slower than the breakers behind it, so that only the faulty branch goes dark.

| | |
|---|---|
| Identifier | `main_breaker` |
| Era | Era III, Electrical Revolution |
| Category | Switchgear |
| Required research | Stage 24, Distribution |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 3 [Electromagnet](../materials/electromagnet.md), 6 [Contact set](../materials/contact_tip.md), 3 [Copper bar](../materials/copper_bar.md), 2 [Switch box](../materials/electrical_enclosure.md) → 1 [Main breaker](../electrical/main_breaker.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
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
| Carries for good | 80.0 A |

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

[Electromagnet](../materials/electromagnet.md), [Contact set](../materials/contact_tip.md), [Copper bar](../materials/copper_bar.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
