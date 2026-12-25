# Ball mill

A drum of iron balls. Grinds limestone and clay into raw mix, and clinker into cement.

| | |
|---|---|
| Identifier | `ball_mill` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 14, Ground and cement |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Machine frame](../materials/frame.md), 4 [Iron plate](../materials/iron_plate.md), 2 [Iron gear](../materials/iron_gear.md), 2 [Bearing](../materials/bearing.md), 1 [Fastener pack](../materials/iron_fastener_pack.md) → 1 [Ball mill](../manufacturing/ball_mill.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.2 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric ball mill](../manufacturing/electric_grinder.md) |
| Automation | belts dock to it by themselves, arms reach it |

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
- WAITING FOR POWER: no source reaches it
- INSUFFICIENT TORQUE: too slow, under 5 rpm
- INSUFFICIENT TORQUE: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Goes into: [Electric ball mill](../manufacturing/electric_grinder.md)

## Related

[Machine frame](../materials/frame.md), [Iron plate](../materials/iron_plate.md), [Iron gear](../materials/iron_gear.md), [Bearing](../materials/bearing.md), [Fastener pack](../materials/iron_fastener_pack.md), [Electric ball mill](../manufacturing/electric_grinder.md)

[All manufacturing](README.md)
