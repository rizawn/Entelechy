# Milling machine

Cuts gears. Machined gears from castings, precision gears from solid steel.

| | |
|---|---|
| Identifier | `milling_machine` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 18, Industrial power |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Steel machine frame](../materials/steel_frame.md), 1 [Machine spindle](../materials/spindle.md), 4 [Cast iron](../materials/cast_iron.md), 2 [Machined gear](../materials/steel_gear.md), 2 [Cutting tool](../materials/cutting_tool.md) → 1 [Milling machine](../manufacturing/milling_machine.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 1 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 1.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric milling machine](../manufacturing/electric_milling_machine.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Gear casting](../materials/gear_casting.md) → 1 [Machined gear](../materials/steel_gear.md), 1 [Steel scrap](../materials/steel_scrap.md) (32.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel ingot](../materials/steel_ingot.md) → 1 [Precision gear](../materials/precision_gear.md), 1 [Steel scrap](../materials/steel_scrap.md) (38.0 N·m, 3.8 runs a minute at 60 rpm)
- 1 [Heat sink blank](../materials/heat_sink_blank.md) → 1 [Heat sink](../materials/heat_sink.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Linear rail](../materials/linear_rail.md) (40.0 N·m, 15.0 runs a minute at 60 rpm)
- 3 [Precision gear](../materials/precision_gear.md), 1 [Steel ingot](../materials/steel_ingot.md), 1 [Grease](../materials/lubricant.md) → 1 [Reduction gear](../materials/reduction_gear.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md), 1 [Refined rubber](../materials/refined_rubber.md) → 2 [Gripper jaw](../materials/gripper_jaw.md) (30.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Steel plate](../materials/steel_plate.md) → 1 [Valve block](../materials/valve_block.md) (60.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Steel plate](../materials/steel_plate.md), 1 [Cast iron](../materials/cast_iron.md) → 1 [Press die](../materials/press_die.md) (65.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Steel rod](../materials/steel_rod.md), 2 [Carbide insert](../materials/carbide_insert.md) → 1 [End mill set](../tools/end_mill.md) (60.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md), 3 [Carbide insert](../materials/carbide_insert.md) → 1 [Gear cutter set](../tools/gear_cutter.md) (65.0 N·m, 15.0 runs a minute at 60 rpm)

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

- Goes into: [Electric milling machine](../manufacturing/electric_milling_machine.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Machine spindle](../materials/spindle.md), [Cast iron](../materials/cast_iron.md), [Machined gear](../materials/steel_gear.md), [Cutting tool](../materials/cutting_tool.md), [Electric milling machine](../manufacturing/electric_milling_machine.md)

[All manufacturing](README.md)
