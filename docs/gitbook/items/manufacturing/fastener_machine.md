# Fastener machine

Heads and threads bolts, nuts, rivets and nails.

| | |
|---|---|
| Identifier | `fastener_machine` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 19, Precision manufacturing |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Machined gear](../materials/steel_gear.md), 2 [Cutting tool](../materials/cutting_tool.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Fastener machine](../manufacturing/fastener_machine.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | none needed on level ground |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric fastener machine](../manufacturing/electric_fastener_machine.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Steel rod](../materials/steel_rod.md), 2 [Nuts](../materials/nut.md), 2 [Washers](../materials/washer.md) → 4 [Steel bolts](../materials/steel_bolt.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel rod](../materials/steel_rod.md) → 8 [Nuts](../materials/nut.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel sheet](../materials/steel_sheet.md) → 16 [Washers](../materials/washer.md) (16.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel rod](../materials/steel_rod.md) → 12 [Rivets](../materials/rivet.md) (18.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Iron rod](../materials/iron_rod.md) → 12 [Iron nails](../materials/iron_nails.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel rod](../materials/steel_rod.md) → 4 [Anchor bolt](../materials/anchor_bolt.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Steel wire](../materials/steel_wire.md) → 6 [Spring](../materials/steel_spring.md) (12.0 N·m, 15.0 runs a minute at 60 rpm)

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

- Goes into: [Electric fastener machine](../manufacturing/electric_fastener_machine.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Machined gear](../materials/steel_gear.md), [Cutting tool](../materials/cutting_tool.md), [Industrial bearing](../materials/industrial_bearing.md), [Electric fastener machine](../manufacturing/electric_fastener_machine.md)

[All manufacturing](README.md)
