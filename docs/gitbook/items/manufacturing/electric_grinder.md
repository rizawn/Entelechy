# Electric ball mill

A drum of iron balls. Grinds limestone and clay into raw mix, and clinker into cement. Grinds half as fast again as on a line shaft.

| | |
|---|---|
| Identifier | `electric_grinder` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Ball mill](../manufacturing/ball_mill.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric ball mill](../manufacturing/electric_grinder.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | current, see below |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | L, N |
| Current | alternating, one phase |
| Rated voltage | 230.0 V |
| Rated power | 600.0 W |
| Rated speed | 180.0 rpm |
| Efficiency | 87 % |

### Recipes

- 3 [Crushed limestone](../materials/crushed_limestone.md), 1 [Clay](../resources/clay.md) → 4 [Raw cement mix](../materials/raw_cement_mix.md) (18.0 N·m, 5.0 runs a minute at 60 rpm)
- 2 [Clinker](../materials/clinker.md) → 2 [Cement powder](../materials/cement.md) (22.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Clinker](../materials/clinker.md), 2 [Slag](../materials/slag.md) → 2 [Cement powder](../materials/cement.md) (22.0 N·m, 5.0 runs a minute at 60 rpm)
- 1 [Crushed limestone](../materials/crushed_limestone.md) → 1 [Limestone powder](../materials/limestone_powder.md) (16.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Washed quartz](../materials/washed_quartz.md) → 2 [Quartz powder](../materials/quartz_powder.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Ash](../materials/ash.md), 1 [Limestone powder](../materials/limestone_powder.md) → 2 [Donor material](../materials/donor_material.md) (8.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Clay](../resources/clay.md), 1 [Ash](../materials/ash.md) → 2 [Acceptor material](../materials/acceptor_material.md) (8.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Coal tar](../materials/coal_tar.md), 1 [Insulating varnish](../materials/varnish.md), 2 [Limestone powder](../materials/limestone_powder.md) → 8 [Moulding resin](../materials/moulding_resin.md) (8.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Charcoal](../materials/charcoal.md), 1 [Insulating varnish](../materials/varnish.md) → 6 [Resistor paste](../materials/resistor_paste.md) (6.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Clay](../resources/clay.md), 1 [Quartz powder](../materials/quartz_powder.md) → 4 [Ceramic powder](../materials/ceramic_powder.md) (12.0 N·m, 15.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- PROCESSING
- WAITING FOR INPUT: a material is missing, it says which
- OUTPUT BLOCKED: full. Collect it or lead it away
- OUTPUT BLOCKED: what stands ahead cannot take more
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Ball mill](../manufacturing/ball_mill.md), [Motor kit, 230 V](../materials/motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
