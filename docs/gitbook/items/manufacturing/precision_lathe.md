# Precision lathe

Turns spindles, bushings and valves to a hair.

| | |
|---|---|
| Identifier | `precision_lathe` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 4 [Cast iron](../materials/cast_iron.md), 2 [Machined gear](../materials/steel_gear.md), 2 [Industrial bearing](../materials/industrial_bearing.md), 1 [Cutting tool](../materials/cutting_tool.md) → 1 [Precision lathe](../manufacturing/precision_lathe.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric lathe](../manufacturing/electric_lathe.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Steel rod](../materials/steel_rod.md) → 1 [Machine spindle](../materials/spindle.md), 1 [Steel scrap](../materials/steel_scrap.md) (30.0 N·m, 3.8 runs a minute at 60 rpm)
- 1 [Bronze ingot](../materials/bronze_ingot.md) → 1 [Valve body](../materials/valve_body.md) (20.0 N·m, 5.0 runs a minute at 60 rpm)
- 1 [Bronze ingot](../materials/bronze_ingot.md) → 3 [Bronze bushing](../materials/bronze_bushing.md) (18.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Steel ingot](../materials/steel_ingot.md), 1 [Steel rod](../materials/steel_rod.md), 2 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Wheelset](../materials/wheelset.md) (30.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Steel rod](../materials/steel_rod.md), 2 [Bearing](../materials/bearing.md) → 1 [Ball screw](../materials/ball_screw.md) (40.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel tube](../materials/steel_tube.md) → 1 [Honed tube](../materials/honed_tube.md) (60.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Steel rod](../materials/steel_rod.md) → 1 [Piston rod](../materials/piston_rod.md) (55.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel rod](../materials/steel_rod.md) → 2 [Valve spool](../materials/valve_spool.md) (55.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Steel rod](../materials/steel_rod.md), 1 [Carbide insert](../materials/carbide_insert.md) → 1 [Twist drill set](../tools/twist_drill.md) (60.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel ingot](../materials/steel_ingot.md), 1 [Spring](../materials/steel_spring.md) → 1 [Tool holder](../materials/tool_holder.md) (60.0 N·m, 15.0 runs a minute at 60 rpm)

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

- Goes into: [Electric lathe](../manufacturing/electric_lathe.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Cast iron](../materials/cast_iron.md), [Machined gear](../materials/steel_gear.md), [Industrial bearing](../materials/industrial_bearing.md), [Cutting tool](../materials/cutting_tool.md), [Electric lathe](../manufacturing/electric_lathe.md)

[All manufacturing](README.md)
