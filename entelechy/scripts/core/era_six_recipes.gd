class_name EraSixRecipes
extends RefCounted
## Recipes of Era VI. What the workbenches make by hand the assemblers make as well, see share(). What an assembler
## makes a robot makes at an assembly station.

const B: String = "workbench"
const LAB: String = "electronics_workbench"

const RECIPES: Dictionary = {
	# ---- controllers
	"mounting_rail": {"in": {"steel_sheet": 1}, "out": {"mounting_rail": 4}, "at": "industrial_press", "load": 25.0},
	"module_casing": {"in": {"polymer_casing": 1, "polymer_sheet": 1}, "out": {"module_casing": 2}, "at": LAB, "needs": "precision_cutter"},
	"backplane_connector": {"in": {"connector_pins": 12, "rigid_polymer": 1}, "out": {"backplane_connector": 3}, "at": LAB, "needs": "tweezers"},
	"isolator_chip": {"in": {"led": 1, "photodiode": 1, "encapsulation_resin": 1, "component_lead": 4}, "out": {"isolator_chip": 2}, "at": LAB, "needs": "tweezers"},
	"core_board": {"in": {"clad_reinforced_board": 1, "microcontroller": 2, "ram_chip": 1, "rom_chip": 1, "clock_module": 1, "solder_paste": 1}, "out": {"core_board": 1}, "at": LAB, "needs": "fine_soldering_iron"},
	"input_board": {"in": {"copper_clad_board": 1, "isolator_chip": 4, "ic_schmitt": 2, "solder_paste": 1}, "out": {"input_board": 1}, "at": LAB, "needs": "fine_soldering_iron"},
	"output_board": {"in": {"copper_clad_board": 1, "isolator_chip": 4, "nmos_transistor": 8, "board_fuse": 2, "solder_paste": 1}, "out": {"output_board": 1}, "at": LAB, "needs": "fine_soldering_iron"},
	"converter_board": {"in": {"copper_clad_board": 1, "ic_adc": 1, "ic_dac": 1, "operational_amplifier": 2, "precision_resistor": 8, "solder_paste": 1}, "out": {"converter_board": 1}, "at": LAB, "needs": "fine_soldering_iron"},
	"plc_memory": {"in": {"module_casing": 1, "rom_chip": 2, "backplane_connector": 1}, "out": {"plc_memory": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"plc_cpu": {"in": {"module_casing": 1, "core_board": 1, "backplane_connector": 1, "mounting_rail": 1, "serial_interface": 1}, "out": {"plc_cpu": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"plc_supply": {"in": {"module_casing": 1, "computer_supply": 1, "backplane_connector": 1, "mounting_rail": 1, "cooled_regulator": 1}, "out": {"plc_supply": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"plc_inputs": {"in": {"module_casing": 1, "input_board": 1, "backplane_connector": 1, "mounting_rail": 1}, "out": {"plc_inputs": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"plc_outputs": {"in": {"module_casing": 1, "output_board": 1, "backplane_connector": 1, "mounting_rail": 1}, "out": {"plc_outputs": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"plc_relays": {"in": {"module_casing": 1, "output_board": 1, "relay_board": 1, "backplane_connector": 1, "mounting_rail": 1}, "out": {"plc_relays": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"plc_analog_in": {"in": {"module_casing": 1, "converter_board": 1, "backplane_connector": 1, "mounting_rail": 1}, "out": {"plc_analog_in": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"plc_analog_out": {"in": {"module_casing": 1, "converter_board": 1, "backplane_connector": 1, "mounting_rail": 1, "npn_transistor": 4}, "out": {"plc_analog_out": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"plc_counter": {"in": {"module_casing": 1, "input_board": 1, "ic_counter": 4, "backplane_connector": 1, "mounting_rail": 1}, "out": {"plc_counter": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"plc_link": {"in": {"module_casing": 1, "serial_interface": 1, "backplane_connector": 1, "mounting_rail": 1}, "out": {"plc_link": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"touch_glass": {"in": {"electronic_glass": 2, "insulating_film": 1, "fine_copper_foil": 1}, "out": {"touch_glass": 1}, "at": "laminator", "load": 20.0},
	"hmi_panel": {"in": {"sealed_casing": 1, "touch_glass": 1, "character_display": 2, "core_board": 1, "backplane_connector": 1}, "out": {"hmi_panel": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"load_cell": {"in": {"steel_rod": 1, "heating_wire": 1, "insulating_film": 1}, "out": {"load_cell": 2}, "at": LAB, "needs": "tweezers"},
	"load_sensor": {"in": {"load_cell": 2, "operational_amplifier": 1, "sealed_casing": 1}, "out": {"load_sensor": 1}, "at": LAB, "needs": "precision_screwdriver"},
	# ---- motion
	"encoder_disc": {"in": {"electronic_glass": 1, "circuit_mask": 1}, "out": {"encoder_disc": 4}, "at": "pattern_projector", "load": 10.0},
	"position_encoder": {"in": {"encoder_disc": 1, "photodiode": 2, "led": 1, "polymer_casing": 1}, "out": {"position_encoder": 1}, "at": LAB, "needs": "tweezers"},
	"motor_brake": {"in": {"electromagnet": 1, "steel_spring": 4, "steel_plate": 1}, "out": {"motor_brake": 2}, "at": B, "needs": "wrench"},
	"servo_motor": {"in": {"wound_stator": 1, "permanent_magnet": 4, "spindle": 1, "industrial_bearing": 2, "position_encoder": 1}, "out": {"servo_motor": 1}, "at": B, "needs": "wrench"},
	"stepper_motor": {"in": {"magnet_wire": 2, "electrical_sheet": 2, "permanent_magnet": 1, "spindle": 1, "industrial_bearing": 1}, "out": {"stepper_motor": 1}, "at": B, "needs": "wrench"},
	"ball_screw": {"in": {"steel_rod": 2, "bearing": 2}, "out": {"ball_screw": 1}, "at": "precision_lathe", "load": 40.0},
	"linear_rail": {"in": {"steel_plate": 1, "industrial_bearing": 1}, "out": {"linear_rail": 1}, "at": "milling_machine", "load": 40.0},
	"servo_drive": {"in": {"copper_clad_board": 1, "power_mosfet": 6, "microcontroller": 1, "heat_sink": 1, "polymer_casing": 1}, "out": {"servo_drive": 1}, "at": LAB, "needs": "fine_soldering_iron"},
	"stepper_drive": {"in": {"copper_clad_board": 1, "nmos_transistor": 8, "ic_counter": 1, "polymer_casing": 1}, "out": {"stepper_drive": 1}, "at": LAB, "needs": "fine_soldering_iron"},
	"reduction_gear": {"in": {"precision_gear": 3, "steel_ingot": 1, "lubricant": 1}, "out": {"reduction_gear": 1}, "at": "milling_machine", "load": 45.0, "work": 2},
	"linear_axis": {"in": {"steel_frame": 1, "servo_motor": 1, "servo_drive": 1, "ball_screw": 2, "linear_rail": 4, "motor_brake": 1, "electrical_enclosure": 1}, "out": {"linear_axis": 1}, "at": B, "needs": "adjustable_wrench"},
	"stepper_axis": {"in": {"steel_frame": 1, "stepper_motor": 1, "stepper_drive": 1, "ball_screw": 1, "linear_rail": 2, "electrical_enclosure": 1}, "out": {"stepper_axis": 1}, "at": B, "needs": "adjustable_wrench"},
	"indexing_table": {"in": {"machine_casing": 1, "servo_motor": 1, "servo_drive": 1, "reduction_gear": 1, "steel_plate": 4, "electrical_enclosure": 1}, "out": {"indexing_table": 1}, "at": B, "needs": "adjustable_wrench"},
	# ---- robots
	"robot_foot": {"in": {"cast_iron": 4, "foundry_sand": 2}, "out": {"robot_foot": 1}, "at": "foundry", "heat": 80000.0},
	"robot_link": {"in": {"steel_tube": 1, "steel_sheet": 2}, "out": {"robot_link": 1}, "at": "industrial_press", "load": 40.0},
	"robot_joint": {"in": {"servo_motor": 1, "reduction_gear": 1, "motor_brake": 1, "housing_casting": 1}, "out": {"robot_joint": 1}, "at": B, "needs": "adjustable_wrench"},
	"heavy_joint": {"in": {"servo_motor": 2, "reduction_gear": 2, "motor_brake": 1, "machine_casing": 1}, "out": {"heavy_joint": 1}, "at": B, "needs": "adjustable_wrench"},
	"cable_harness": {"in": {"three_core_cable": 4, "sensor_cable": 4, "heat_cable_jacket": 2}, "out": {"cable_harness": 1}, "at": LAB, "needs": "precision_cutter"},
	"robot_controller": {"in": {"electronics_enclosure": 1, "core_board": 1, "servo_drive": 3, "serial_interface": 1}, "out": {"robot_controller": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"tool_flange": {"in": {"steel_plate": 1, "steel_bolt": 4, "edge_connector": 1}, "out": {"tool_flange": 2}, "at": B, "needs": "wrench"},
	"gripper_jaw": {"in": {"steel_plate": 1, "refined_rubber": 1}, "out": {"gripper_jaw": 2}, "at": "milling_machine", "load": 30.0},
	"suction_cup": {"in": {"refined_rubber": 1}, "out": {"suction_cup": 4}, "at": "industrial_press", "load": 20.0},
	"teach_pendant": {"in": {"polymer_casing": 1, "touch_glass": 1, "panel_key": 4, "microcontroller": 1}, "out": {"teach_pendant": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"gantry_beam": {"in": {"i_beam": 2, "steel_plate": 2, "steel_bolt": 8}, "out": {"gantry_beam": 1}, "at": B, "needs": "adjustable_wrench"},
	"electric_gripper": {"in": {"tool_flange": 1, "gripper_jaw": 2, "stepper_motor": 1, "ball_screw": 1}, "out": {"electric_gripper": 1}, "at": B, "needs": "wrench"},
	"heavy_gripper": {"in": {"tool_flange": 1, "gripper_jaw": 4, "servo_motor": 1, "ball_screw": 2, "steel_plate": 2}, "out": {"heavy_gripper": 1}, "at": B, "needs": "wrench"},
	"vacuum_gripper": {"in": {"tool_flange": 1, "suction_cup": 4, "bench_motor": 1, "copper_tube": 1}, "out": {"vacuum_gripper": 1}, "at": B, "needs": "wrench"},
	"camera_tool": {"in": {"tool_flange": 1, "electronic_glass": 2, "photodiode": 8, "ic_adc": 1, "led_array": 1}, "out": {"camera_tool": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"assembly_tool": {"in": {"tool_flange": 1, "servo_motor": 1, "precision_screwdriver": 1, "fine_soldering_iron": 1}, "out": {"assembly_tool": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"cartesian_robot": {"in": {"robot_foot": 1, "linear_rail": 4, "ball_screw": 3, "servo_motor": 3, "cable_harness": 1, "robot_controller": 1, "teach_pendant": 1}, "out": {"cartesian_robot": 1}, "at": B, "needs": "adjustable_wrench"},
	"scara_robot": {"in": {"robot_foot": 1, "robot_link": 2, "robot_joint": 3, "ball_screw": 1, "cable_harness": 1, "robot_controller": 1, "teach_pendant": 1}, "out": {"scara_robot": 1}, "at": B, "needs": "adjustable_wrench"},
	"palletizer_robot": {"in": {"robot_foot": 2, "robot_link": 3, "heavy_joint": 3, "robot_joint": 1, "cable_harness": 1, "robot_controller": 1, "teach_pendant": 1}, "out": {"palletizer_robot": 1}, "at": B, "needs": "adjustable_wrench"},
	"sixaxis_robot": {"in": {"robot_foot": 1, "robot_link": 3, "heavy_joint": 2, "robot_joint": 4, "cable_harness": 2, "robot_controller": 1, "teach_pendant": 1}, "out": {"sixaxis_robot": 1}, "at": B, "needs": "adjustable_wrench"},
	"gantry_robot": {"in": {"robot_foot": 2, "gantry_beam": 3, "linear_rail": 8, "servo_motor": 4, "ball_screw": 2, "cable_harness": 2, "robot_controller": 1, "teach_pendant": 1}, "out": {"gantry_robot": 1}, "at": B, "needs": "adjustable_wrench"},
	"inspection_robot": {"in": {"robot_foot": 1, "robot_link": 2, "robot_joint": 4, "cable_harness": 1, "robot_controller": 1, "teach_pendant": 1}, "out": {"inspection_robot": 1}, "at": B, "needs": "adjustable_wrench"},
	# ---- the cell
	"assembly_station": {"in": {"steel_frame": 1, "steel_plate": 2, "gripper_jaw": 2, "photodiode": 2}, "out": {"assembly_station": 1}, "at": B, "needs": "wrench"},
	"fixture_table": {"in": {"steel_frame": 1, "gripper_jaw": 2}, "out": {"fixture_table": 1}, "at": B, "needs": "wrench"},
	"pallet": {"in": {"planks": 6, "iron_nails": 12}, "out": {"pallet": 1}, "at": B, "needs": "carpenter_hammer"},
	"tool_rack": {"in": {"steel_frame": 1, "tool_flange": 2, "photodiode": 2}, "out": {"tool_rack": 1}, "at": B, "needs": "wrench"},
	"zone_marker": {"in": {"sealed_casing": 1, "photodiode": 4, "led": 4, "coloured_lens": 1}, "out": {"zone_marker": 1}, "at": LAB, "needs": "precision_screwdriver"},
}


static func all() -> Dictionary:
	return share(RECIPES)


## Adds what the assemblers make of the recipes of the benches.
static func share(own: Dictionary) -> Dictionary:
	var out: Dictionary = own.duplicate()
	for id: String in own:
		var r: Dictionary = own[id]
		if not r["at"] in [LAB, B]:
			continue
		var made: String = (r["out"] as Dictionary).keys()[0]
		var many: int = int(r["out"][made])
		var whole: bool = many == 1
		out["assemble_" + id] = {"in": r["in"], "out": {made: many if whole else many * 3 / 2}, "at": "electronics_assembler" if r["at"] == LAB else "industrial_assembler", "load": 24.0 if r["at"] == LAB else 45.0, "work": 6 if whole else 2}
	return out


## Everything the two assemblers make, for the assembly station.
static func for_robots(all_: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for id: String in all_:
		var r: Dictionary = all_[id]
		if r["at"] in ["electronics_assembler", "industrial_assembler"] and not r.has("lost"):
			out["robot_" + id] = {"in": r["in"], "out": r["out"], "at": "assembly_station", "load": 0.0, "work": maxi(1, int(r.get("work", 1)) / 2)}
	return out
