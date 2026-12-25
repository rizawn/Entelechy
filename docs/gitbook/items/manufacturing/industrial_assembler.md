# Industrial assembler

Puts three kinds of parts together: bearings, frames, shafts, belts, cages and rotors.

| | |
|---|---|
| Identifier | `industrial_assembler` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 19, Precision manufacturing |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Steel machine frame](../materials/steel_frame.md), 2 [Machine spindle](../materials/spindle.md), 4 [Precision gear](../materials/precision_gear.md), 4 [Industrial bearing](../materials/industrial_bearing.md), 1 [Machine casing](../materials/machine_casing.md) → 1 [Industrial assembler](../manufacturing/industrial_assembler.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 2.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric assembler](../manufacturing/electric_assembler.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Housing casting](../materials/housing_casting.md), 1 [Bronze bushing](../materials/bronze_bushing.md), 1 [Grease](../materials/lubricant.md) → 1 [Industrial bearing](../materials/industrial_bearing.md) (40.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Steel girder](../materials/i_beam.md), 2 [Steel bolts](../materials/steel_bolt.md), 1 [Mounting plate](../materials/mounting_plate.md) → 1 [Steel machine frame](../materials/steel_frame.md) (45.0 N·m, 5.0 runs a minute at 60 rpm)
- 1 [Steel rod](../materials/steel_rod.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 2 [Steel shaft](../power/steel_shaft.md) (40.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel sheet](../materials/steel_sheet.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Reinforced rubber](../materials/reinforced_rubber.md) → 3 [Industrial conveyor](../logistics/fast_conveyor.md) (40.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Rebar](../materials/rebar.md), 4 [Rebar ties](../materials/rebar_tie.md) → 1 [Rebar cage](../materials/rebar_cage.md) (30.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Rebar](../materials/rebar.md), 2 [Rebar ties](../materials/rebar_tie.md) → 1 [Rebar mesh](../materials/rebar_mesh.md) (30.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Machined gear](../materials/steel_gear.md), 1 [Steel rod](../materials/steel_rod.md), 2 [Reinforced rubber](../materials/reinforced_rubber.md) → 1 [Steel pulley](../power/steel_pulley.md) (40.0 N·m, 5.0 runs a minute at 60 rpm)
- 2 [Heavy coil](../materials/heavy_coil.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Industrial rotor](../materials/industrial_rotor.md) (45.0 N·m, 3.8 runs a minute at 60 rpm)
- 2 [Planks](../materials/planks.md), 2 [Iron nails](../materials/iron_nails.md) → 3 [Formwork panel](../materials/formwork_panel.md) (30.0 N·m, 15.0 runs a minute at 60 rpm)

### What its panel says, and what to do

- RUNNING
- WAITING: a material is missing, it says which
- STOPPED: output full. Collect it or lead it away
- BLOCKED: what stands ahead cannot take more
- NO POWER: no source reaches it
- TOO SLOW: under 5 rpm
- STALLED: the load needs more torque than the source gives
- HELD: a brake is applied

## Main uses

- Goes into: [Electric assembler](../manufacturing/electric_assembler.md)

## Related

[Steel machine frame](../materials/steel_frame.md), [Machine spindle](../materials/spindle.md), [Precision gear](../materials/precision_gear.md), [Industrial bearing](../materials/industrial_bearing.md), [Machine casing](../materials/machine_casing.md), [Electric assembler](../manufacturing/electric_assembler.md)

[All manufacturing](README.md)
