# Electric press

A flywheel and a crank press casings and brackets out of sheet in one stroke. The motor spins its flywheel up again between two strokes.

| | |
|---|---|
| Identifier | `electric_press` |
| Era | Era III, Electrical Revolution |
| Category | Processing |
| Required research | Stage 26, Electrified industry |
| Workstation | Workbench |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 1 [Industrial press](../manufacturing/industrial_press.md), 1 [Motor kit, 400 V](../materials/heavy_motor_kit.md), 2 [Steel bolts](../materials/steel_bolt.md) → 1 [Electric press](../manufacturing/electric_press.md) (needs a [Wrench](../tools/wrench.md) in the bag)

## Machine

| | |
|---|---|
| Dimensions | 2 by 2 cells (one cell is a metre) |
| Foundation | class 2: [Reinforced foundation](../construction/reinforced_foundation.md), [Heavy machine foundation](../construction/heavy_foundation.md), [Loading platform](../construction/concrete_platform.md) |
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
| Rated power | 1800.0 W |
| Rated speed | 150.0 rpm |
| Efficiency | 87 % |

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
- WAITING FOR POWER: no source reaches it, or the source stands still
- LIVE
- OVERLOAD: the voltage drops for everyone. Take a load off or add a source
- LOW VOLTAGE: a shorter or thicker cable, or a transformer nearer to it
- WRONG CURRENT: it needs direct or alternating current
- BURNT OUT: mend it with a click

## Main uses

- Placed in the world.

## Related

[Industrial press](../manufacturing/industrial_press.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
