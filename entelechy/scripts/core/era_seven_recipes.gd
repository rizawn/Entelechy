class_name EraSevenRecipes
extends RefCounted
## Recipes of what EraSeven has.

const B: String = "workbench"
const LAB: String = "electronics_workbench"

const RECIPES: Dictionary = {
	"network_board": {"in": {"copper_clad_board": 1, "serial_interface": 1, "microcontroller": 1, "isolator_chip": 2, "solder_paste": 1}, "out": {"network_board": 1}, "at": LAB, "needs": "fine_soldering_iron"},
	"bus_node": {"in": {"sealed_casing": 1, "network_board": 1, "input_board": 1, "output_board": 1}, "out": {"bus_node": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"plc_port": {"in": {"module_casing": 1, "network_board": 1, "backplane_connector": 1, "mounting_rail": 1}, "out": {"plc_port": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"large_display": {"in": {"electronic_glass": 4, "led_array": 6, "insulating_film": 2, "ic_counter": 4}, "out": {"large_display": 1}, "at": "laminator", "load": 25.0},
	"control_station": {"in": {"computer_case": 1, "core_board": 2, "network_board": 1, "plc_memory": 2, "computer_supply": 1, "large_display": 1, "panel_key": 8}, "out": {"control_station": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"wall_display": {"in": {"steel_frame": 1, "large_display": 3, "core_board": 1, "network_board": 1, "computer_supply": 1}, "out": {"wall_display": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"rack_beam": {"in": {"steel_sheet": 2}, "out": {"rack_beam": 3}, "at": "rolling_mill", "load": 40.0},
	"storage_rack": {"in": {"rack_beam": 6, "steel_sheet": 3}, "out": {"storage_rack": 1}, "at": B, "needs": "hammer"},
	"crane_rail": {"in": {"steel_ingot": 1, "steel_plate": 1, "steel_bolt": 4}, "out": {"crane_rail": 2}, "at": B, "needs": "wrench"},
	"crane_mast": {"in": {"steel_tube": 4, "linear_rail": 4, "steel_plate": 2, "steel_bolt": 8}, "out": {"crane_mast": 1}, "at": B, "needs": "adjustable_wrench"},
	"telescopic_fork": {"in": {"linear_rail": 4, "ball_screw": 1, "servo_motor": 1, "steel_plate": 2}, "out": {"telescopic_fork": 1}, "at": B, "needs": "wrench"},
	"stacker_crane": {"in": {"crane_mast": 1, "telescopic_fork": 1, "servo_motor": 2, "reduction_gear": 2, "servo_drive": 3, "core_board": 1, "network_board": 1, "electrical_enclosure": 1, "cable_harness": 1}, "out": {"stacker_crane": 1}, "at": B, "needs": "adjustable_wrench"},
	"guide_wire": {"in": {"magnet_wire": 1, "refined_rubber": 1}, "out": {"guide_wire": 8}, "at": LAB, "needs": "precision_cutter"},
	"agv_lane": {"in": {"guide_wire": 1, "cement": 1, "gravel": 1}, "out": {"agv_lane": 2}, "at": B, "needs": "hammer"},
	"agv_stop": {"in": {"agv_lane": 1, "photodiode": 1, "polymer_casing": 1}, "out": {"agv_stop": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"drive_wheel": {"in": {"refined_rubber": 2, "servo_motor": 1, "reduction_gear": 1, "industrial_bearing": 2}, "out": {"drive_wheel": 1}, "at": B, "needs": "wrench"},
	"vehicle_battery": {"in": {"battery_cell": 24, "steel_sheet": 1, "edge_connector": 1}, "out": {"vehicle_battery": 1}, "at": B, "needs": "wrench"},
	"lane_reader": {"in": {"magnet_wire": 1, "operational_amplifier": 2, "photodiode": 2, "led": 2, "sealed_casing": 1}, "out": {"lane_reader": 1}, "at": LAB, "needs": "tweezers"},
	"guided_vehicle": {"in": {"machine_casing": 1, "drive_wheel": 2, "vehicle_battery": 1, "lane_reader": 2, "core_board": 1, "servo_drive": 2}, "out": {"guided_vehicle": 1}, "at": B, "needs": "adjustable_wrench"},
	"agv_charger": {"in": {"electrical_enclosure": 1, "power_mosfet": 8, "heat_sink": 2, "edge_connector": 2, "microcontroller": 1}, "out": {"agv_charger": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"agv_control": {"in": {"sealed_casing": 1, "core_board": 1, "network_board": 1, "computer_supply": 1, "guide_wire": 4}, "out": {"agv_control": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"freight_port": {"in": {"sealed_casing": 1, "network_board": 1, "load_cell": 2, "photodiode": 4}, "out": {"freight_port": 1}, "at": LAB, "needs": "precision_screwdriver"},
}
