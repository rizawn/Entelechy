class_name EraEightRecipes
extends RefCounted
## Recipes of what EraEight has. Those of the hydraulic press say how hard (kn) and how far (mm) it has to push.

const B: String = "workbench"
const LAB: String = "electronics_workbench"
const LATHE: String = "precision_lathe"
const MILL: String = "milling_machine"
const PRESS: String = "hydraulic_press"

const RECIPES: Dictionary = {
	# ---- oil
	"hydraulic_oil": {"in": {"lubricant": 3, "polymer_precursor": 1}, "out": {"hydraulic_oil": 2}, "at": B},
	"hydraulic_hose": {"in": {"reinforced_rubber": 1, "steel_wire": 2, "bronze_fitting": 1}, "out": {"hydraulic_hose": 4}, "at": B, "needs": "wrench"},
	"honed_tube": {"in": {"steel_tube": 1}, "out": {"honed_tube": 1}, "at": LATHE, "load": 60.0},
	"piston_rod": {"in": {"steel_rod": 2}, "out": {"piston_rod": 1}, "at": LATHE, "load": 55.0},
	"hydraulic_cylinder": {"in": {"honed_tube": 1, "piston_rod": 1, "industrial_piston": 1, "industrial_seal": 2}, "out": {"hydraulic_cylinder": 1}, "at": B, "needs": "adjustable_wrench"},
	"gear_pump": {"in": {"housing_casting": 1, "precision_gear": 2, "industrial_bearing": 2, "industrial_seal": 1}, "out": {"gear_pump": 1}, "at": B, "needs": "wrench"},
	"valve_spool": {"in": {"steel_rod": 1}, "out": {"valve_spool": 2}, "at": LATHE, "load": 55.0},
	"valve_block": {"in": {"steel_plate": 2}, "out": {"valve_block": 1}, "at": MILL, "load": 60.0},
	"filter_element": {"in": {"glass_cloth": 1, "steel_wire": 1}, "out": {"filter_element": 2}, "at": B, "needs": "pliers"},
	"gas_bladder": {"in": {"refined_rubber": 3, "bronze_fitting": 1}, "out": {"gas_bladder": 1}, "at": B, "needs": "wrench"},
	"press_frame": {"in": {"i_beam": 4, "steel_plate": 4, "steel_bolt": 16}, "out": {"press_frame": 1}, "at": B, "needs": "adjustable_wrench"},
	"press_die": {"in": {"steel_plate": 2, "cast_iron": 1}, "out": {"press_die": 1}, "at": MILL, "load": 65.0},
	"clamp_arm": {"in": {"steel_plate": 1, "steel_bolt": 2, "bronze_bushing": 1}, "out": {"clamp_arm": 1}, "at": B, "needs": "wrench"},
	"hydraulic_unit": {"in": {"gear_pump": 1, "motor_kit": 2, "steel_sheet": 4, "filter_element": 1, "valve_block": 1, "electrical_enclosure": 1}, "out": {"hydraulic_unit": 1}, "at": B, "needs": "adjustable_wrench"},
	"relief_manifold": {"in": {"valve_block": 1, "valve_spool": 1, "steel_spring": 1, "bronze_fitting": 2}, "out": {"relief_manifold": 1}, "at": B, "needs": "wrench"},
	"oil_valve": {"in": {"valve_block": 1, "valve_spool": 1, "solenoid": 2, "steel_spring": 2, "bronze_fitting": 4}, "out": {"oil_valve": 1}, "at": B, "needs": "wrench"},
	"flow_regulator": {"in": {"valve_block": 1, "valve_spool": 1, "bronze_fitting": 2}, "out": {"flow_regulator": 1}, "at": B, "needs": "wrench"},
	"oil_junction": {"in": {"valve_block": 1, "bronze_fitting": 6}, "out": {"oil_junction": 2}, "at": B, "needs": "wrench"},
	"oil_filter": {"in": {"steel_tube": 1, "filter_element": 1, "valve_block": 1}, "out": {"oil_filter": 1}, "at": B, "needs": "wrench"},
	"oil_cooler": {"in": {"copper_tube": 6, "steel_sheet": 2, "motor_kit": 1, "bronze_fitting": 2}, "out": {"oil_cooler": 1}, "at": B, "needs": "wrench"},
	"oil_accumulator": {"in": {"honed_tube": 2, "gas_bladder": 1, "steel_plate": 1, "bronze_fitting": 1}, "out": {"oil_accumulator": 1}, "at": B, "needs": "adjustable_wrench"},
	"hydraulic_press": {"in": {"press_frame": 1, "hydraulic_cylinder": 2, "press_die": 1, "bronze_fitting": 2}, "out": {"hydraulic_press": 1}, "at": B, "needs": "adjustable_wrench"},
	"hydraulic_lift": {"in": {"hydraulic_cylinder": 2, "steel_plate": 3, "linear_rail": 2, "steel_bolt": 8}, "out": {"hydraulic_lift": 1}, "at": B, "needs": "adjustable_wrench"},
	"hydraulic_clamp": {"in": {"hydraulic_cylinder": 1, "clamp_arm": 2, "steel_plate": 1, "limit_switch": 1}, "out": {"hydraulic_clamp": 1}, "at": B, "needs": "wrench"},
	"hydraulic_motor": {"in": {"gear_pump": 1, "steel_shaft": 1, "steel_plate": 1}, "out": {"hydraulic_motor": 1}, "at": B, "needs": "wrench"},
	"pressure_transmitter": {"in": {"load_cell": 1, "operational_amplifier": 1, "bronze_fitting": 1, "polymer_casing": 1}, "out": {"pressure_transmitter": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"flow_transmitter": {"in": {"valve_block": 1, "encoder_disc": 1, "photodiode": 2, "operational_amplifier": 1}, "out": {"flow_transmitter": 1}, "at": LAB, "needs": "precision_screwdriver"},
	# ---- air
	"air_hose": {"in": {"flexible_polymer": 1, "glass_fibre": 1, "bronze_fitting": 1}, "out": {"air_hose": 6}, "at": B, "needs": "pliers"},
	"compressor_head": {"in": {"cylinder_casting": 1, "industrial_piston": 2, "connecting_rod": 2, "steel_sheet": 1}, "out": {"compressor_head": 1}, "at": B, "needs": "wrench"},
	"air_cylinder": {"in": {"copper_tube": 1, "piston_rod": 1, "industrial_seal": 2}, "out": {"air_cylinder": 2}, "at": B, "needs": "wrench"},
	"air_jaws": {"in": {"gripper_jaw": 2, "air_cylinder": 1, "steel_spring": 1}, "out": {"air_jaws": 1}, "at": B, "needs": "wrench"},
	"silencer": {"in": {"bronze_ingot": 1}, "out": {"silencer": 4}, "at": "industrial_press", "load": 60.0},
	"air_compressor": {"in": {"compressor_head": 1, "motor_kit": 1, "steel_sheet": 2, "electrical_enclosure": 1, "silencer": 1}, "out": {"air_compressor": 1}, "at": B, "needs": "adjustable_wrench"},
	"air_tank": {"in": {"steel_plate": 4, "rivet": 12, "bronze_fitting": 1}, "out": {"air_tank": 1}, "at": B, "needs": "hammer"},
	"air_service_unit": {"in": {"filter_element": 1, "valve_spool": 1, "steel_spring": 1, "polymer_casing": 1, "bronze_fitting": 2}, "out": {"air_service_unit": 1}, "at": B, "needs": "wrench"},
	"air_junction": {"in": {"polymer_casing": 1, "bronze_fitting": 6}, "out": {"air_junction": 2}, "at": B, "needs": "wrench"},
	"air_valve": {"in": {"polymer_casing": 1, "valve_spool": 1, "solenoid": 2, "silencer": 2, "bronze_fitting": 3}, "out": {"air_valve": 1}, "at": B, "needs": "wrench"},
	"air_pusher": {"in": {"air_cylinder": 1, "steel_plate": 1, "proximity_sensor": 2}, "out": {"air_pusher": 1}, "at": B, "needs": "wrench"},
	"air_gate": {"in": {"air_cylinder": 1, "steel_sheet": 2, "linear_rail": 1, "proximity_sensor": 2}, "out": {"air_gate": 1}, "at": B, "needs": "wrench"},
	"air_gripper": {"in": {"air_cylinder": 2, "air_jaws": 1, "linear_rail": 2, "steel_frame": 1, "proximity_sensor": 2}, "out": {"air_gripper": 1}, "at": B, "needs": "adjustable_wrench"},
	"air_clamp": {"in": {"air_cylinder": 2, "clamp_arm": 2, "steel_plate": 1, "limit_switch": 1}, "out": {"air_clamp": 1}, "at": B, "needs": "wrench"},
	# ---- what the press makes
	"pressed_panel": {"in": {"steel_sheet": 1}, "out": {"pressed_panel": 1}, "at": PRESS, "kn": 90.0, "mm": 6.0},
	"pressed_shell": {"in": {"steel_plate": 1}, "out": {"pressed_shell": 1}, "at": PRESS, "kn": 220.0, "mm": 40.0},
	"bearing_set": {"in": {"industrial_bearing": 2, "steel_rod": 1}, "out": {"bearing_set": 1}, "at": PRESS, "kn": 45.0, "mm": 20.0},
	"coined_contact": {"in": {"copper_plate": 1}, "out": {"coined_contact": 4}, "at": PRESS, "kn": 140.0, "mm": 2.0},
	"press_machine_casing": {"in": {"pressed_shell": 2, "steel_bolt": 4}, "out": {"machine_casing": 2}, "at": PRESS, "kn": 60.0, "mm": 4.0},
	"press_electrical_enclosure": {"in": {"pressed_panel": 4, "terminal_block": 1}, "out": {"electrical_enclosure": 2}, "at": PRESS, "kn": 80.0, "mm": 5.0},
	# ---- machine tools
	"steel_stock": {"in": {"steel_ingot": 1}, "out": {"steel_stock": 4}, "at": "rolling_mill", "load": 50.0},
	"bronze_stock": {"in": {"bronze_ingot": 1}, "out": {"bronze_stock": 4}, "at": "rolling_mill", "load": 40.0},
	"polymer_stock": {"in": {"rigid_polymer": 2}, "out": {"polymer_stock": 3}, "at": "polymer_processor", "load": 30.0},
	"cutting_fluid": {"in": {"lubricant": 1, "cleaning_fluid": 1}, "out": {"cutting_fluid": 4}, "at": B},
	"carbide_insert": {"in": {"dense_ceramic": 1, "coke": 1, "steel_ingot": 1}, "out": {"carbide_insert": 6}, "at": "industrial_press", "load": 70.0},
	"turning_tool": {"in": {"carbide_insert": 1, "steel_plate": 1, "steel_bolt": 1}, "out": {"turning_tool": 1}, "at": B, "needs": "screwdriver"},
	"twist_drill": {"in": {"steel_rod": 2, "carbide_insert": 1}, "out": {"twist_drill": 1}, "at": LATHE, "load": 60.0},
	"end_mill": {"in": {"steel_rod": 2, "carbide_insert": 2}, "out": {"end_mill": 1}, "at": MILL, "load": 60.0},
	"gear_cutter": {"in": {"steel_plate": 1, "carbide_insert": 3}, "out": {"gear_cutter": 1}, "at": MILL, "load": 65.0},
	"tool_holder": {"in": {"steel_ingot": 1, "steel_spring": 1}, "out": {"tool_holder": 1}, "at": LATHE, "load": 60.0},
	"tool_magazine": {"in": {"tool_holder": 8, "stepper_motor": 1, "steel_plate": 2}, "out": {"tool_magazine": 1}, "at": B, "needs": "wrench"},
	"main_spindle": {"in": {"spindle": 1, "industrial_bearing": 4, "servo_motor": 1, "encoder_disc": 1}, "out": {"main_spindle": 1}, "at": B, "needs": "adjustable_wrench"},
	"machine_bed": {"in": {"cast_iron": 12, "foundry_sand": 4}, "out": {"machine_bed": 1}, "at": "foundry", "heat": 120000.0},
	"feed_axis": {"in": {"linear_rail": 2, "ball_screw": 1, "servo_motor": 1, "steel_plate": 1}, "out": {"feed_axis": 1}, "at": B, "needs": "wrench"},
	"power_chuck": {"in": {"gripper_jaw": 3, "steel_plate": 1, "air_cylinder": 1, "limit_switch": 1}, "out": {"power_chuck": 1}, "at": B, "needs": "adjustable_wrench"},
	"measuring_probe": {"in": {"load_cell": 1, "ceramic_powder": 1, "steel_spring": 1, "encoder_disc": 1}, "out": {"measuring_probe": 1}, "at": LAB, "needs": "tweezers"},
	"cnc_lathe": {"in": {"machine_bed": 1, "main_spindle": 1, "feed_axis": 2, "power_chuck": 1, "tool_magazine": 1, "servo_drive": 3, "core_board": 1, "electrical_enclosure": 1}, "out": {"cnc_lathe": 1}, "at": B, "needs": "adjustable_wrench"},
	"cnc_mill": {"in": {"machine_bed": 1, "main_spindle": 1, "feed_axis": 3, "clamp_arm": 2, "tool_magazine": 1, "servo_drive": 4, "core_board": 1, "electrical_enclosure": 1}, "out": {"cnc_mill": 1}, "at": B, "needs": "adjustable_wrench"},
	"measuring_station": {"in": {"dense_ceramic": 4, "feed_axis": 2, "measuring_probe": 1, "core_board": 1, "electrical_enclosure": 1}, "out": {"measuring_station": 1}, "at": B, "needs": "adjustable_wrench"},
	# ---- printing
	"print_wire": {"in": {"rigid_polymer": 1}, "out": {"print_wire": 6}, "at": "polymer_processor", "load": 25.0},
	"print_head": {"in": {"heating_wire": 1, "bronze_fitting": 1, "stepper_motor": 1, "thermistor": 1}, "out": {"print_head": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"heated_plate": {"in": {"glass_pane": 1, "heating_wire": 2, "steel_sheet": 1, "thermistor": 1}, "out": {"heated_plate": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"polymer_printer": {"in": {"frame_rail": 6, "print_head": 1, "heated_plate": 1, "stepper_motor": 3, "stepper_drive": 3, "core_board": 1}, "out": {"polymer_printer": 1}, "at": B, "needs": "adjustable_wrench"},
	# ---- machines of one's own
	"frame_rail": {"in": {"steel_ingot": 1}, "out": {"frame_rail": 3}, "at": "rolling_mill", "load": 55.0},
	"machine_plate": {"in": {"steel_plate": 1}, "out": {"machine_plate": 1}, "at": "drill_press", "load": 45.0},
	"drive_kit": {"in": {"motor_kit": 1, "pipe_flange": 1, "contactor": 1}, "out": {"drive_kit": 1}, "at": B, "needs": "wrench"},
	"machine_stand": {"in": {"frame_rail": 8, "machine_plate": 2, "electrical_enclosure": 1, "steel_bolt": 16}, "out": {"machine_stand": 1}, "at": B, "needs": "adjustable_wrench"},
	"machine_bench": {"in": {"frame_rail": 6, "machine_plate": 3, "steel_bolt": 12, "crane_mast": 1}, "out": {"machine_bench": 1}, "at": B, "needs": "adjustable_wrench"},
}
