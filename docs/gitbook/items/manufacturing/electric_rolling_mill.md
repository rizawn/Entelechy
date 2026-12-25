# Electric rolling mill

Rolls hot ingots into plate, sheet, rod, rebar and girders. Heavy work: 35 N·m and more. Holds its speed when the ingot bites.

| | |
|---|---|
| Identifier | `electric_rolling_mill` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Rolling mill](../manufacturing/rolling_mill.md), 1 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric rolling mill](../manufacturing/electric_rolling_mill.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 1 cells (one cell is a metre) |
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
| Rated power | 1500.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 87 % |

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
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Rolling mill](../manufacturing/rolling_mill.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
