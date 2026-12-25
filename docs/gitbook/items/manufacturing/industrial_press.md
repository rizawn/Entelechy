# Industrial press

A flywheel and a crank press casings and brackets out of sheet in one stroke.

| | |
|---|---|
| Identifier | `industrial_press` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 19, Precision manufacturing |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 6 [Cast iron](../materials/cast_iron.md), 1 [Flywheel rim](../materials/flywheel_rim.md), 1 [Connecting rod](../materials/connecting_rod.md), 2 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Industrial press](../manufacturing/industrial_press.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 3.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric press](../manufacturing/electric_press.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 3 [Steel sheet](../materials/steel_sheet.md) → 1 [Machine casing](../materials/machine_casing.md) (70.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel sheet](../materials/steel_sheet.md) → 8 [Bracket](../materials/bracket.md) (50.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Refined iron](../materials/refined_iron.md) → 2 [Iron plate](../materials/iron_plate.md) (55.0 N·m, 15.0 runs a minute at 60 rpm)
- 4 [Electrical sheet](../materials/electrical_sheet.md), 2 [Rivets](../materials/rivet.md) → 1 [Laminated core](../materials/laminated_core.md) (55.0 N·m, 15.0 runs a minute at 60 rpm)
- 3 [Steel sheet](../materials/steel_sheet.md), 1 [Industrial seal](../materials/industrial_seal.md) → 2 [Switch box](../materials/electrical_enclosure.md) (50.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Copper strip](../materials/copper_strip.md), 1 [Tin ingot](../materials/tin_ingot.md) → 8 [Lead frame](../materials/lead_frame.md) (40.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Copper bar](../materials/copper_bar.md) → 4 [Cooling plate](../materials/heat_plate.md) (35.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Refined rubber](../materials/refined_rubber.md) → 4 [Sealing gasket](../materials/sealing_gasket.md) (25.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Copper bar](../materials/copper_bar.md) → 3 [Heat sink blank](../materials/heat_sink_blank.md) (40.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Copper strip](../materials/copper_strip.md), 1 [Refined tin](../materials/refined_tin.md) → 24 [Connector pins](../materials/connector_pins.md) (25.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel sheet](../materials/steel_sheet.md) → 4 [Mounting rail](../materials/mounting_rail.md) (25.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel tube](../materials/steel_tube.md), 2 [Steel sheet](../materials/steel_sheet.md) → 1 [Robot link](../materials/robot_link.md) (40.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Refined rubber](../materials/refined_rubber.md) → 4 [Suction cup](../materials/suction_cup.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Bronze ingot](../materials/bronze_ingot.md) → 4 [Silencer](../materials/silencer.md) (60.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Dense ceramic](../materials/dense_ceramic.md), 1 [Coke](../materials/coke.md), 1 [Steel ingot](../materials/steel_ingot.md) → 6 [Carbide insert](../materials/carbide_insert.md) (70.0 N·m, 15.0 runs a minute at 60 rpm)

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

- Goes into: [Electric press](../manufacturing/electric_press.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Cast iron](../materials/cast_iron.md), [Flywheel rim](../materials/flywheel_rim.md), [Connecting rod](../materials/connecting_rod.md), [Industrial bearing](../materials/industrial_bearing.md), [Electric press](../manufacturing/electric_press.md)

[All manufacturing](README.md)
