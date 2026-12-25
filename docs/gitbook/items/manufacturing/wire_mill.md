# Wire mill

Draws copper and steel through a row of dies.

| | |
|---|---|
| Identifier | `wire_mill` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 17, Heat under control |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 2 [Wire die](../tools/wire_draw_die.md), 2 [Machined gear](../materials/steel_gear.md), 2 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Wire mill](../manufacturing/wire_mill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric wire drawing machine](../manufacturing/electric_wire_mill.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Steel rod](../materials/steel_rod.md) → 4 [Steel wire](../materials/steel_wire.md) (28.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Copper rod](../materials/copper_rod.md) → 5 [Copper wire](../materials/copper_wire.md) (18.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel wire](../materials/steel_wire.md) → 12 [Rebar ties](../materials/rebar_tie.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Copper rod](../materials/copper_rod.md), 1 [Insulating varnish](../materials/varnish.md) → 12 [Magnet wire](../materials/magnet_wire.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Copper rod](../materials/copper_rod.md) → 16 [Contact wire](../materials/contact_wire.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Copper wire](../materials/copper_wire.md) → 10 [Bonding wire](../materials/bonding_wire.md) (8.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Copper wire](../materials/copper_wire.md), 1 [Tin ingot](../materials/tin_ingot.md) → 32 [Component leads](../materials/component_lead.md) (10.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Clear glass](../materials/electronic_glass.md) → 4 [Glass fibre](../materials/glass_fibre.md) (8.0 N·m, 15.0 runs a minute at 60 rpm)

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

- Goes into: [Electric wire drawing machine](../manufacturing/electric_wire_mill.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Wire die](../tools/wire_draw_die.md), [Machined gear](../materials/steel_gear.md), [Industrial bearing](../materials/industrial_bearing.md), [Electric wire drawing machine](../manufacturing/electric_wire_mill.md)

[All manufacturing](README.md)
