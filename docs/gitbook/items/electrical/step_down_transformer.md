# Step-down transformer

3300 V to 400 V at the far end of a transmission line. Needs an earth rod.

| | |
|---|---|
| Identifier | `step_down_transformer` |
| Era | Era III, Electrical Revolution |
| Category | Electric |
| Required research | Stage 24, Distribution |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 6 [Laminated core](../materials/laminated_core.md), 6 [Transformer winding](../materials/transformer_coil.md), 8 [Insulating oil](../materials/insulating_oil.md), 6 [Porcelain insulator](../materials/porcelain.md), 4 [Steel plate](../materials/steel_plate.md), 2 [Copper bar](../materials/copper_bar.md) → 1 [Step-down transformer](../electrical/step_down_transformer.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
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
| Rated power | 15000.0 VA |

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

[Laminated core](../materials/laminated_core.md), [Transformer winding](../materials/transformer_coil.md), [Insulating oil](../materials/insulating_oil.md), [Porcelain insulator](../materials/porcelain.md), [Steel plate](../materials/steel_plate.md), [Copper bar](../materials/copper_bar.md)

[All electrical](README.md)
