# Pole transformer

3300 V to 400 V, 4 kVA, hung on its own pole for one far workshop. Needs an earth rod.

| | |
|---|---|
| Identifier | `pole_transformer` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 24, Distribution |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 3 [Laminated core](../materials/laminated_core.md), 3 [Transformer winding](../materials/transformer_coil.md), 3 [Insulating oil](../materials/insulating_oil.md), 3 [Porcelain insulator](../materials/porcelain.md), 3 [Timber](../materials/timber.md) → 1 [Pole transformer](../electrical/pole_transformer.md) (needs a [Wrench](../tools/wrench.md) in the bag)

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
| Posts | 1U, 1V, 1W, 2U, 2V, 2W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Takes in | 3300.0 V |
| Rated power | 4000.0 VA |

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

[Laminated core](../materials/laminated_core.md), [Transformer winding](../materials/transformer_coil.md), [Insulating oil](../materials/insulating_oil.md), [Porcelain insulator](../materials/porcelain.md), [Timber](../materials/timber.md)

[All electrical](README.md)
