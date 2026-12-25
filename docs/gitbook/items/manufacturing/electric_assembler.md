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
- 1 [Electromagnet](../materials/electromagnet.md), 4 [Spring](../materials/steel_spring.md), 1 [Steel plate](../materials/steel_plate.md) → 3 [Motor brake](../materials/motor_brake.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Wound stator](../materials/wound_stator.md), 4 [Permanent magnet](../materials/permanent_magnet.md), 1 [Machine spindle](../materials/spindle.md), 2 [Industrial bearing](../materials/industrial_bearing.md), 1 [Position encoder](../materials/position_encoder.md) → 1 [Servo motor](../materials/servo_motor.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Magnet wire](../materials/magnet_wire.md), 2 [Electrical sheet](../materials/electrical_sheet.md), 1 [Permanent magnet](../materials/permanent_magnet.md), 1 [Machine spindle](../materials/spindle.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Stepper motor](../materials/stepper_motor.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Steel machine frame](../materials/steel_frame.md), 1 [Servo motor](../materials/servo_motor.md), 1 [Servo drive](../materials/servo_drive.md), 2 [Ball screw](../materials/ball_screw.md), 4 [Linear rail](../materials/linear_rail.md), 1 [Motor brake](../materials/motor_brake.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Servo axis](../electronics/linear_axis.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Steel machine frame](../materials/steel_frame.md), 1 [Stepper motor](../materials/stepper_motor.md), 1 [Stepper drive](../materials/stepper_drive.md), 1 [Ball screw](../materials/ball_screw.md), 2 [Linear rail](../materials/linear_rail.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Stepper axis](../electronics/stepper_axis.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Machine casing](../materials/machine_casing.md), 1 [Servo motor](../materials/servo_motor.md), 1 [Servo drive](../materials/servo_drive.md), 1 [Reduction gear](../materials/reduction_gear.md), 4 [Steel plate](../materials/steel_plate.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Indexing table](../electronics/indexing_table.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Servo motor](../materials/servo_motor.md), 1 [Reduction gear](../materials/reduction_gear.md), 1 [Motor brake](../materials/motor_brake.md), 1 [Housing casting](../materials/housing_casting.md) → 1 [Robot joint](../materials/robot_joint.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Servo motor](../materials/servo_motor.md), 2 [Reduction gear](../materials/reduction_gear.md), 1 [Motor brake](../materials/motor_brake.md), 1 [Machine casing](../materials/machine_casing.md) → 1 [Heavy joint](../materials/heavy_joint.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md), 4 [Steel bolts](../materials/steel_bolt.md), 1 [Edge connector](../materials/edge_connector.md) → 3 [Tool flange](../materials/tool_flange.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Steel girder](../materials/i_beam.md), 2 [Steel plate](../materials/steel_plate.md), 8 [Steel bolts](../materials/steel_bolt.md) → 1 [Gantry beam](../materials/gantry_beam.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Tool flange](../materials/tool_flange.md), 2 [Gripper jaw](../materials/gripper_jaw.md), 1 [Stepper motor](../materials/stepper_motor.md), 1 [Ball screw](../materials/ball_screw.md) → 1 [Electric gripper](../tools/electric_gripper.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Tool flange](../materials/tool_flange.md), 4 [Gripper jaw](../materials/gripper_jaw.md), 1 [Servo motor](../materials/servo_motor.md), 2 [Ball screw](../materials/ball_screw.md), 2 [Steel plate](../materials/steel_plate.md) → 1 [Heavy gripper](../tools/heavy_gripper.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Tool flange](../materials/tool_flange.md), 4 [Suction cup](../materials/suction_cup.md), 1 [Bench motor](../electrical/bench_motor.md), 1 [Copper tube](../materials/copper_tube.md) → 1 [Vacuum gripper](../tools/vacuum_gripper.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Robot foot](../materials/robot_foot.md), 4 [Linear rail](../materials/linear_rail.md), 3 [Ball screw](../materials/ball_screw.md), 3 [Servo motor](../materials/servo_motor.md), 1 [Cable harness](../materials/cable_harness.md), 1 [Robot controller](../materials/robot_controller.md), 1 [Teach pendant](../materials/teach_pendant.md) → 1 [Cartesian robot](../electronics/cartesian_robot.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Robot foot](../materials/robot_foot.md), 2 [Robot link](../materials/robot_link.md), 3 [Robot joint](../materials/robot_joint.md), 1 [Ball screw](../materials/ball_screw.md), 1 [Cable harness](../materials/cable_harness.md), 1 [Robot controller](../materials/robot_controller.md), 1 [Teach pendant](../materials/teach_pendant.md) → 1 [SCARA robot](../electronics/scara_robot.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Robot foot](../materials/robot_foot.md), 3 [Robot link](../materials/robot_link.md), 3 [Heavy joint](../materials/heavy_joint.md), 1 [Robot joint](../materials/robot_joint.md), 1 [Cable harness](../materials/cable_harness.md), 1 [Robot controller](../materials/robot_controller.md), 1 [Teach pendant](../materials/teach_pendant.md) → 1 [Four-axis robot](../electronics/palletizer_robot.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Robot foot](../materials/robot_foot.md), 3 [Robot link](../materials/robot_link.md), 2 [Heavy joint](../materials/heavy_joint.md), 4 [Robot joint](../materials/robot_joint.md), 2 [Cable harness](../materials/cable_harness.md), 1 [Robot controller](../materials/robot_controller.md), 1 [Teach pendant](../materials/teach_pendant.md) → 1 [Six-axis robot](../electronics/sixaxis_robot.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Robot foot](../materials/robot_foot.md), 3 [Gantry beam](../materials/gantry_beam.md), 8 [Linear rail](../materials/linear_rail.md), 4 [Servo motor](../materials/servo_motor.md), 2 [Ball screw](../materials/ball_screw.md), 2 [Cable harness](../materials/cable_harness.md), 1 [Robot controller](../materials/robot_controller.md), 1 [Teach pendant](../materials/teach_pendant.md) → 1 [Gantry robot](../electronics/gantry_robot.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Robot foot](../materials/robot_foot.md), 2 [Robot link](../materials/robot_link.md), 4 [Robot joint](../materials/robot_joint.md), 1 [Cable harness](../materials/cable_harness.md), 1 [Robot controller](../materials/robot_controller.md), 1 [Teach pendant](../materials/teach_pendant.md) → 1 [Inspection robot](../electronics/inspection_robot.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Steel machine frame](../materials/steel_frame.md), 2 [Steel plate](../materials/steel_plate.md), 2 [Gripper jaw](../materials/gripper_jaw.md), 2 [Photodiode](../components/photodiode.md) → 1 [Assembly station](../manufacturing/assembly_station.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Steel machine frame](../materials/steel_frame.md), 2 [Gripper jaw](../materials/gripper_jaw.md) → 1 [Fixture table](../logistics/fixture_table.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 6 [Planks](../materials/planks.md), 12 [Iron nails](../materials/iron_nails.md) → 1 [Pallet](../logistics/pallet.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Steel machine frame](../materials/steel_frame.md), 2 [Tool flange](../materials/tool_flange.md), 2 [Photodiode](../components/photodiode.md) → 1 [Tool rack](../logistics/tool_rack.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 6 [Rack beam](../materials/rack_beam.md), 3 [Steel sheet](../materials/steel_sheet.md) → 1 [Storage rack](../logistics/storage_rack.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Steel ingot](../materials/steel_ingot.md), 1 [Steel plate](../materials/steel_plate.md), 4 [Steel bolts](../materials/steel_bolt.md) → 3 [Crane rail](../logistics/crane_rail.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 4 [Steel tube](../materials/steel_tube.md), 4 [Linear rail](../materials/linear_rail.md), 2 [Steel plate](../materials/steel_plate.md), 8 [Steel bolts](../materials/steel_bolt.md) → 1 [Crane mast](../materials/crane_mast.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 4 [Linear rail](../materials/linear_rail.md), 1 [Ball screw](../materials/ball_screw.md), 1 [Servo motor](../materials/servo_motor.md), 2 [Steel plate](../materials/steel_plate.md) → 1 [Telescopic fork](../materials/telescopic_fork.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Crane mast](../materials/crane_mast.md), 1 [Telescopic fork](../materials/telescopic_fork.md), 2 [Servo motor](../materials/servo_motor.md), 2 [Reduction gear](../materials/reduction_gear.md), 3 [Servo drive](../materials/servo_drive.md), 1 [Processor board](../materials/core_board.md), 1 [Network board](../materials/network_board.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Cable harness](../materials/cable_harness.md) → 1 [Stacker crane](../electronics/stacker_crane.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Guide wire](../materials/guide_wire.md), 1 [Cement powder](../materials/cement.md), 1 [Gravel](../materials/gravel.md) → 3 [Vehicle lane](../logistics/agv_lane.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Refined rubber](../materials/refined_rubber.md), 1 [Servo motor](../materials/servo_motor.md), 1 [Reduction gear](../materials/reduction_gear.md), 2 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Drive wheel](../materials/drive_wheel.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 24 [Sealed cell](../electrical/battery_cell.md), 1 [Steel sheet](../materials/steel_sheet.md), 1 [Edge connector](../materials/edge_connector.md) → 1 [Vehicle battery](../materials/vehicle_battery.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Machine casing](../materials/machine_casing.md), 2 [Drive wheel](../materials/drive_wheel.md), 1 [Vehicle battery](../materials/vehicle_battery.md), 2 [Lane reader](../materials/lane_reader.md), 1 [Processor board](../materials/core_board.md), 2 [Servo drive](../materials/servo_drive.md) → 1 [Guided vehicle](../materials/guided_vehicle.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 3 [Grease](../materials/lubricant.md), 1 [Polymer feedstock](../materials/polymer_precursor.md) → 3 [Hydraulic oil](../materials/hydraulic_oil.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Reinforced rubber](../materials/reinforced_rubber.md), 2 [Steel wire](../materials/steel_wire.md), 1 [Bronze fitting](../materials/bronze_fitting.md) → 6 [Hydraulic hose](../materials/hydraulic_hose.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Honed tube](../materials/honed_tube.md), 1 [Piston rod](../materials/piston_rod.md), 1 [Industrial piston](../materials/industrial_piston.md), 2 [Industrial seal](../materials/industrial_seal.md) → 1 [Hydraulic cylinder](../materials/hydraulic_cylinder.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Housing casting](../materials/housing_casting.md), 2 [Precision gear](../materials/precision_gear.md), 2 [Industrial bearing](../materials/industrial_bearing.md), 1 [Industrial seal](../materials/industrial_seal.md) → 1 [Gear pump](../materials/gear_pump.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Glass cloth](../materials/glass_cloth.md), 1 [Steel wire](../materials/steel_wire.md) → 3 [Filter element](../materials/filter_element.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 3 [Refined rubber](../materials/refined_rubber.md), 1 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Gas bladder](../materials/gas_bladder.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 4 [Steel girder](../materials/i_beam.md), 4 [Steel plate](../materials/steel_plate.md), 16 [Steel bolts](../materials/steel_bolt.md) → 1 [Press frame](../materials/press_frame.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Steel plate](../materials/steel_plate.md), 2 [Steel bolts](../materials/steel_bolt.md), 1 [Bronze bushing](../materials/bronze_bushing.md) → 1 [Clamp arm](../materials/clamp_arm.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Gear pump](../materials/gear_pump.md), 2 [Motor kit, 230 V](../materials/motor_kit.md), 4 [Steel sheet](../materials/steel_sheet.md), 1 [Filter element](../materials/filter_element.md), 1 [Valve block](../materials/valve_block.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Hydraulic unit](../power/hydraulic_unit.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Valve block](../materials/valve_block.md), 1 [Valve spool](../materials/valve_spool.md), 1 [Spring](../materials/steel_spring.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Relief manifold](../power/relief_manifold.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Valve block](../materials/valve_block.md), 1 [Valve spool](../materials/valve_spool.md), 2 [Solenoid](../electrical/solenoid.md), 2 [Spring](../materials/steel_spring.md), 4 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Directional valve](../power/oil_valve.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Valve block](../materials/valve_block.md), 1 [Valve spool](../materials/valve_spool.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Flow regulator](../power/flow_regulator.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Valve block](../materials/valve_block.md), 6 [Bronze fitting](../materials/bronze_fitting.md) → 3 [Oil junction](../power/oil_junction.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Steel tube](../materials/steel_tube.md), 1 [Filter element](../materials/filter_element.md), 1 [Valve block](../materials/valve_block.md) → 1 [Oil filter](../power/oil_filter.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 6 [Copper tube](../materials/copper_tube.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Oil cooler](../power/oil_cooler.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Honed tube](../materials/honed_tube.md), 1 [Gas bladder](../materials/gas_bladder.md), 1 [Steel plate](../materials/steel_plate.md), 1 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Oil accumulator](../power/oil_accumulator.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Press frame](../materials/press_frame.md), 2 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 1 [Press die](../materials/press_die.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Hydraulic press](../manufacturing/hydraulic_press.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 3 [Steel plate](../materials/steel_plate.md), 2 [Linear rail](../materials/linear_rail.md), 8 [Steel bolts](../materials/steel_bolt.md) → 1 [Hydraulic lift](../power/hydraulic_lift.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Hydraulic cylinder](../materials/hydraulic_cylinder.md), 2 [Clamp arm](../materials/clamp_arm.md), 1 [Steel plate](../materials/steel_plate.md), 1 [Limit switch](../electrical/limit_switch.md) → 1 [Hydraulic clamp](../power/hydraulic_clamp.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Gear pump](../materials/gear_pump.md), 1 [Steel shaft](../power/steel_shaft.md), 1 [Steel plate](../materials/steel_plate.md) → 1 [Hydraulic motor](../power/hydraulic_motor.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Flexible polymer](../materials/flexible_polymer.md), 1 [Glass fibre](../materials/glass_fibre.md), 1 [Bronze fitting](../materials/bronze_fitting.md) → 9 [Air hose](../materials/air_hose.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Cylinder casting](../materials/cylinder_casting.md), 2 [Industrial piston](../materials/industrial_piston.md), 2 [Connecting rod](../materials/connecting_rod.md), 1 [Steel sheet](../materials/steel_sheet.md) → 1 [Compressor head](../materials/compressor_head.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Copper tube](../materials/copper_tube.md), 1 [Piston rod](../materials/piston_rod.md), 2 [Industrial seal](../materials/industrial_seal.md) → 3 [Air cylinder](../materials/air_cylinder.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Gripper jaw](../materials/gripper_jaw.md), 1 [Air cylinder](../materials/air_cylinder.md), 1 [Spring](../materials/steel_spring.md) → 1 [Air jaws](../materials/air_jaws.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Compressor head](../materials/compressor_head.md), 1 [Motor kit, 230 V](../materials/motor_kit.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Switch box](../materials/electrical_enclosure.md), 1 [Silencer](../materials/silencer.md) → 1 [Air compressor](../power/air_compressor.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 4 [Steel plate](../materials/steel_plate.md), 12 [Rivets](../materials/rivet.md), 1 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Air tank](../power/air_tank.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Filter element](../materials/filter_element.md), 1 [Valve spool](../materials/valve_spool.md), 1 [Spring](../materials/steel_spring.md), 1 [Polymer casing](../materials/polymer_casing.md), 2 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Air service unit](../power/air_service_unit.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Polymer casing](../materials/polymer_casing.md), 6 [Bronze fitting](../materials/bronze_fitting.md) → 3 [Air junction](../power/air_junction.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Polymer casing](../materials/polymer_casing.md), 1 [Valve spool](../materials/valve_spool.md), 2 [Solenoid](../electrical/solenoid.md), 2 [Silencer](../materials/silencer.md), 3 [Bronze fitting](../materials/bronze_fitting.md) → 1 [Air valve](../power/air_valve.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Air cylinder](../materials/air_cylinder.md), 1 [Steel plate](../materials/steel_plate.md), 2 [Proximity sensor](../electronics/proximity_sensor.md) → 1 [Air pusher](../power/air_pusher.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Air cylinder](../materials/air_cylinder.md), 2 [Steel sheet](../materials/steel_sheet.md), 1 [Linear rail](../materials/linear_rail.md), 2 [Proximity sensor](../electronics/proximity_sensor.md) → 1 [Air gate](../power/air_gate.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Air cylinder](../materials/air_cylinder.md), 1 [Air jaws](../materials/air_jaws.md), 2 [Linear rail](../materials/linear_rail.md), 1 [Steel machine frame](../materials/steel_frame.md), 2 [Proximity sensor](../electronics/proximity_sensor.md) → 1 [Air pick unit](../power/air_gripper.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Air cylinder](../materials/air_cylinder.md), 2 [Clamp arm](../materials/clamp_arm.md), 1 [Steel plate](../materials/steel_plate.md), 1 [Limit switch](../electrical/limit_switch.md) → 1 [Air clamp](../power/air_clamp.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Grease](../materials/lubricant.md), 1 [Cleaning fluid](../materials/cleaning_fluid.md) → 6 [Cutting fluid](../materials/cutting_fluid.md) (45.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Carbide insert](../materials/carbide_insert.md), 1 [Steel plate](../materials/steel_plate.md), 1 [Steel bolts](../materials/steel_bolt.md) → 1 [Turning tool](../tools/turning_tool.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 8 [Tool holder](../materials/tool_holder.md), 1 [Stepper motor](../materials/stepper_motor.md), 2 [Steel plate](../materials/steel_plate.md) → 1 [Tool magazine](../materials/tool_magazine.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Machine spindle](../materials/spindle.md), 2 [Bearing set](../materials/bearing_set.md), 1 [Servo motor](../materials/servo_motor.md), 1 [Encoder disc](../materials/encoder_disc.md) → 1 [Main spindle](../materials/main_spindle.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 2 [Linear rail](../materials/linear_rail.md), 1 [Ball screw](../materials/ball_screw.md), 1 [Servo motor](../materials/servo_motor.md), 1 [Steel plate](../materials/steel_plate.md) → 1 [Feed axis](../materials/feed_axis.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 3 [Gripper jaw](../materials/gripper_jaw.md), 1 [Steel plate](../materials/steel_plate.md), 1 [Air cylinder](../materials/air_cylinder.md), 1 [Limit switch](../electrical/limit_switch.md) → 1 [Power chuck](../materials/power_chuck.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Machine bed](../materials/machine_bed.md), 1 [Main spindle](../materials/main_spindle.md), 2 [Feed axis](../materials/feed_axis.md), 1 [Power chuck](../materials/power_chuck.md), 1 [Tool magazine](../materials/tool_magazine.md), 3 [Servo drive](../materials/servo_drive.md), 1 [Processor board](../materials/core_board.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [CNC lathe](../manufacturing/cnc_lathe.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Machine bed](../materials/machine_bed.md), 1 [Main spindle](../materials/main_spindle.md), 3 [Feed axis](../materials/feed_axis.md), 2 [Clamp arm](../materials/clamp_arm.md), 1 [Tool magazine](../materials/tool_magazine.md), 4 [Servo drive](../materials/servo_drive.md), 1 [Processor board](../materials/core_board.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [CNC mill](../manufacturing/cnc_mill.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 4 [Dense ceramic](../materials/dense_ceramic.md), 2 [Feed axis](../materials/feed_axis.md), 1 [Measuring probe](../materials/measuring_probe.md), 1 [Processor board](../materials/core_board.md), 1 [Switch box](../materials/electrical_enclosure.md) → 1 [Measuring station](../power/measuring_station.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 6 [Frame rail](../materials/frame_rail.md), 1 [Print head](../materials/print_head.md), 1 [Heated plate](../materials/heated_plate.md), 3 [Stepper motor](../materials/stepper_motor.md), 3 [Stepper drive](../materials/stepper_drive.md), 1 [Processor board](../materials/core_board.md) → 1 [Polymer printer](../manufacturing/polymer_printer.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Motor kit, 230 V](../materials/motor_kit.md), 1 [Pipe flange](../materials/pipe_flange.md), 1 [Contactor](../electrical/contactor.md) → 1 [Motor of a machine](../materials/drive_kit.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 6 [Frame rail](../materials/frame_rail.md), 3 [Machine plate](../materials/machine_plate.md), 12 [Steel bolts](../materials/steel_bolt.md), 1 [Crane mast](../materials/crane_mast.md) → 1 [Machine assembly bench](../manufacturing/machine_bench.md) (45.0 N·m, 2.5 runs a minute at 60 rpm)
- 1 [Steel sheet](../materials/steel_sheet.md), 1 [Industrial bearing](../materials/industrial_bearing.md), 1 [Polymer sheet](../materials/polymer_sheet.md) → 3 [Rapid conveyor](../logistics/rapid_conveyor.md) (40.0 N·m, 5.0 runs a minute at 60 rpm)
- 1 [Electromagnet](../materials/electromagnet.md), 2 [Contact set](../materials/contact_tip.md), 1 [Terminal block](../materials/terminal_block.md) → 2 [Relay](../electrical/relay.md) (30.0 N·m, 7.5 runs a minute at 60 rpm)
- 1 [Copper bar](../materials/copper_bar.md), 1 [Tin ingot](../materials/tin_ingot.md), 2 [Spring](../materials/steel_spring.md) → 6 [Contact set](../materials/contact_tip.md) (25.0 N·m, 15.0 runs a minute at 60 rpm)
- 1 [Cage rotor](../materials/cage_rotor.md), 1 [Wound stator](../materials/wound_stator.md), 1 [Housing casting](../materials/housing_casting.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Induction motor](../electrical/induction_motor.md) (45.0 N·m, 3.8 runs a minute at 60 rpm)
- 1 [Laminated core](../materials/laminated_core.md), 2 [Copper bar](../materials/copper_bar.md), 1 [Steel rod](../materials/steel_rod.md), 1 [Industrial bearing](../materials/industrial_bearing.md) → 1 [Cage rotor](../materials/cage_rotor.md) (40.0 N·m, 5.0 runs a minute at 60 rpm)
- 6 [Copper wire](../materials/copper_wire.md), 2 [Rubber sheet](../materials/rubber_sheet.md), 1 [Insulating paper](../materials/insulating_paper.md) → 6 [Three-core cable](../materials/three_core_cable.md) (25.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Lead plate](../materials/lead_plate.md), 1 [Sealed electrolyte](../materials/sealed_electrolyte.md), 1 [Terminal block](../materials/terminal_block.md) → 1 [Sealed cell](../electrical/battery_cell.md) (25.0 N·m, 7.5 runs a minute at 60 rpm)
- 2 [Steel sheet](../materials/steel_sheet.md), 1 [Industrial seal](../materials/industrial_seal.md), 1 [Steel bolts](../materials/steel_bolt.md) → 2 [Switch box](../materials/electrical_enclosure.md) (30.0 N·m, 7.5 runs a minute at 60 rpm)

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

[Industrial assembler](../manufacturing/industrial_assembler.md), [Motor kit, 400 V](../materials/heavy_motor_kit.md), [Steel bolts](../materials/steel_bolt.md)

[All manufacturing](README.md)
