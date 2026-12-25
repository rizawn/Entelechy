# Control transformer

230 V to 24 V, 200 VA: a safe voltage for buttons, relays and signal lamps.

| | |
|---|---|
| Identifier | `control_transformer` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 24, Distribution |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Laminated core](../materials/laminated_core.md), 1 [Transformer winding](../materials/transformer_coil.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Control transformer](../electrical/control_transformer.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Posts | 1U, 1V, 2U, 2V |
| Current | alternating, one phase |
| Rated voltage | 24.0 V |
| Takes in | 230.0 V |
| Rated power | 200.0 VA |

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

[Laminated core](../materials/laminated_core.md), [Transformer winding](../materials/transformer_coil.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
