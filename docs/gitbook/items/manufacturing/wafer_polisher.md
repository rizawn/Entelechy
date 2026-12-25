# Wafer polisher

Rubs wafers until they are mirrors.

| | |
|---|---|
| Identifier | `wafer_polisher` |
| Era | Era IV, Electronic and Digital Age |
| Category | Processing |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel plate](../materials/steel_plate.md), 2 [Reinforced rubber](../materials/reinforced_rubber.md), 1 [Induction motor](../electrical/induction_motor.md), 1 [Machine spindle](../materials/spindle.md), 1 [Housing casting](../materials/housing_casting.md) → 1 [Wafer polisher](../manufacturing/wafer_polisher.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | water at the right, left; cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 0.6 N·m on top |
| Buffer | 20 pieces of each material from belts and arms; 40 litres of water |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 400.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 85 % |

### Recipes

- 2 [Raw wafer](../materials/raw_wafer.md), 1 [Fine sand](../materials/fine_sand.md) → 2 [Polished wafer](../materials/polished_wafer.md) (3 litres of water a run, 12.0 N·m, 7.5 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- NEEDS WATER: lead water to its side or pour a bucket in
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Steel plate](../materials/steel_plate.md), [Reinforced rubber](../materials/reinforced_rubber.md), [Induction motor](../electrical/induction_motor.md), [Machine spindle](../materials/spindle.md), [Housing casting](../materials/housing_casting.md)

[All manufacturing](README.md)
