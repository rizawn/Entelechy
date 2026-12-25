# Electric assembler

Puts three kinds of parts together: bearings, frames, shafts, belts, cages and rotors. The third assembler. Does the work of an industrial one half as fast again and joins electrical parts.

| | |
|---|---|
| Identifier | `electric_assembler` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Industrial assembler](../manufacturing/industrial_assembler.md), 1 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric assembler](../manufacturing/electric_assembler.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | cable terminal; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | current, see below |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | none |
| Automation | belts dock to it by themselves, arms reach it |

### Electrical

| | |
|---|---|
| Posts | U, V, W |
| Current | alternating, three phases |
| Rated voltage | 400.0 V |
| Rated power | 1200.0 W |
| Rated speed | 180.0 rpm |
| Efficiency | 87 % |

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
- 1 [Electromagnet](../materials/electromagnet.md), 2 [Contact set](../materials/contact_tip.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Relay](../electrical/relay.md) (30.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Copper bar](../materials/copper_bar.md), 1 [Tin ingot](../materials/tin_ingot.md), 2 [Spring](../materials/steel_spring.md) → 6 [Contact set](../materials/contact_tip.md) (25.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Cage rotor](../materials/cage_rotor.md), 1 [Wound stator](../materials/wound_stator.md), 1 [Housing casting](../materials/housing_casting.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Induction motor](../electrical/induction_motor.md) (45.0 N·m, 3.8 runs a minute at 60 rpm)
- 1 [Laminated core](../materials/laminated_core.md), 2 [Copper bar](../materials/copper_bar.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Cage rotor](../materials/cage_rotor.md) (40.0 N·m, 5.0 runs a minute at 60 rpm)
- 6 [Copper wire](../materials/copper_wire.md), 2 [Rubber sheet](../materials/rubber_sheet.md), 1 [Insulating paper](../materials/insulating_paper.md) → 6 [Three-core cable](../materials/three_core_cable.md) (25.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Lead plate](../materials/lead_plate.md), 1 [Sealed electrolyte](../materials/sealed_electrolyte.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Sealed cell](../electrical/battery_cell.md) (25.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Steel sheet](../materials/steel_sheet.md), 1 [Industrial seal](../materials/industrial_seal.md), 1 [Steel bolts](../materials/steel_bolt.md) → 2 [Switch box](../materials/electrical_enclosure.md) (30.0 N·m, 7.5 runs a minute at 60 rpm)

### What its panel says, and what to do

- RUNNING
- WAITING: a material is missing, it says which
- STOPPED: output full. Collect it or lead it away
- BLOCKED: what stands ahead cannot take more
- NO CURRENT: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Industrial assembler](../manufacturing/industrial_assembler.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
