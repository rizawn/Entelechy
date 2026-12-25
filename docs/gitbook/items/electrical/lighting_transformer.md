# Lighting transformer

Takes two wires of a 400 V line and gives 230 V for lamps and small motors, 3 kVA.

| | |
|---|---|
| Identifier | `lighting_transformer` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 24, Distribution |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Laminated core](../materials/laminated_core.md), 2 [Transformer winding](../materials/transformer_coil.md), 2 [Insulating oil](../materials/insulating_oil.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Lighting transformer](../electrical/lighting_transformer.md) (needs a [Screwdriver](../tools/screwdriver.md) in the bag)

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
| Rated voltage | 230.0 V |
| Takes in | 400.0 V |
| Rated power | 3000.0 VA |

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

[Laminated core](../materials/laminated_core.md), [Transformer winding](../materials/transformer_coil.md), [Insulating oil](../materials/insulating_oil.md), [Switch box](../materials/electrical_enclosure.md)

[All electrical](README.md)
