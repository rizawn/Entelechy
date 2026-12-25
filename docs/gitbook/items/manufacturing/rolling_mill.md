# Rolling mill

Rolls hot ingots into plate, sheet, rod, rebar and girders. Heavy work: 35 N·m and more.

| | |
|---|---|
| Identifier | `rolling_mill` |
| Era | Era II, Industrial Revolution |
| Category | Processing |
| Required research | Stage 16, Iron and steel |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Machine frame](../materials/frame.md), 8 [Cast iron](../materials/cast_iron.md), 4 [Iron gear](../materials/iron_gear.md), 4 [Bearing](../materials/bearing.md), 4 [Anchor bolt](../materials/anchor_bolt.md) → 1 [Rolling mill](../manufacturing/rolling_mill.md)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
| Foundation | class 1: [Concrete foundation](../construction/concrete_foundation.md), [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Concrete floor](../construction/concrete_floor.md), [Loading platform](../construction/concrete_platform.md), [Concrete road](../construction/concrete_road.md), [Precast slab](../construction/precast_slab.md), [Steel grating](../construction/steel_floor.md) |
| Input ports | shaft at the back; goods from belts and arms at every side but the front |
| Output ports | goods at the front |
| Energy | shaft: every recipe below says its torque; friction 3.0 N·m on top |
| Buffer | 20 pieces of each material from belts and arms |
| Replaced in place by | [Electric rolling mill](../manufacturing/electric_rolling_mill.md) |
| Automation | belts dock to it by themselves, arms reach it |

### Recipes

- 1 [Steel ingot](../materials/steel_ingot.md) → 1 [Steel plate](../materials/steel_plate.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md) → 2 [Steel sheet](../materials/steel_sheet.md) (40.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel ingot](../materials/steel_ingot.md) → 2 [Steel rod](../materials/steel_rod.md) (35.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Steel ingot](../materials/steel_ingot.md) → 1 [Steel girder](../materials/i_beam.md) (55.0 N·m, 5.0 runs a minute at 60 rpm)
- 1 [Steel ingot](../materials/steel_ingot.md) → 4 [Rebar](../materials/rebar.md) (35.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Refined iron](../materials/refined_iron.md) → 1 [Iron plate](../materials/iron_plate.md) (30.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Refined copper](../materials/refined_copper.md) → 1 [Copper plate](../materials/copper_plate.md) (20.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Lead ingot](../materials/lead_ingot.md) → 3 [Lead plate](../materials/lead_plate.md) (15.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md), 1 [Insulating varnish](../materials/varnish.md) → 6 [Electrical sheet](../materials/electrical_sheet.md) (42.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Refined copper](../materials/refined_copper.md) → 3 [Copper bar](../materials/copper_bar.md) (22.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel ingot](../materials/steel_ingot.md), 2 [Planks](../materials/planks.md), 2 [Gravel](../materials/gravel.md) → 5 [Rail](../railway/rail.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Tin ingot](../materials/tin_ingot.md) → 6 [Tin foil](../materials/tin_foil.md) (15.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Copper strip](../materials/copper_strip.md) → 4 [Copper foil](../materials/copper_foil.md) (18.0 N·m, 15.0 runs a minute at 60 rpm)
- 2 [Steel sheet](../materials/steel_sheet.md) → 3 [Rack beam](../materials/rack_beam.md) (40.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel ingot](../materials/steel_ingot.md) → 4 [Steel stock](../materials/steel_stock.md) (50.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Bronze ingot](../materials/bronze_ingot.md) → 4 [Bronze stock](../materials/bronze_stock.md) (40.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Steel ingot](../materials/steel_ingot.md) → 3 [Frame rail](../materials/frame_rail.md) (55.0 N·m, 15.0 runs a minute at 60 rpm)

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

- Goes into: [Electric rolling mill](../manufacturing/electric_rolling_mill.md)

## Related

[Machine frame](../materials/frame.md), [Cast iron](../materials/cast_iron.md), [Iron gear](../materials/iron_gear.md), [Bearing](../materials/bearing.md), [Anchor bolt](../materials/anchor_bolt.md), [Electric rolling mill](../manufacturing/electric_rolling_mill.md)

[All manufacturing](README.md)
