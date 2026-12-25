class_name EraFiveRecipes
extends RefCounted
## Recipes of Era V, in the form RecipeDB describes. Every material is made by a closed machine and has a use.
## What is made at the electronics workbench by hand the electronics assembler makes as well, see all().

const B: String = "workbench"
const LAB: String = "electronics_workbench"
const POLYMER: String = "polymer_processor"
const RESIN: String = "resin_reactor"
const PRESS: String = "composite_press"
const FOIL: String = "foil_mill"
const SOLDER: String = "solder_station"
const CURE: String = "curing_chamber"

const RECIPES: Dictionary = {
	# ---- polymers
	"polymer_precursor": {"in": {"coal_tar": 1, "charcoal": 1}, "out": {"polymer_precursor": 3}, "at": POLYMER, "heat": 40000.0, "litres": 2.0},
	"polymer_pellets": {"in": {"polymer_precursor": 2}, "out": {"polymer_pellets": 4}, "at": POLYMER, "heat": 30000.0, "litres": 2.0},
	"flexible_polymer": {"in": {"polymer_pellets": 2, "rubber_gel": 1}, "out": {"flexible_polymer": 3}, "at": POLYMER, "heat": 20000.0},
	"rigid_polymer": {"in": {"polymer_pellets": 2, "limestone_powder": 1}, "out": {"rigid_polymer": 3}, "at": POLYMER, "heat": 20000.0},
	"insulation_polymer": {"in": {"polymer_pellets": 2, "ceramic_powder": 1}, "out": {"insulation_polymer": 3}, "at": POLYMER, "heat": 20000.0},
	"heat_polymer": {"in": {"polymer_pellets": 2, "glass_fibre": 1, "industrial_resin": 1}, "out": {"heat_polymer": 3}, "at": CURE, "heat": 30000.0},
	"polymer_sheet": {"in": {"rigid_polymer": 1}, "out": {"polymer_sheet": 3}, "at": FOIL, "load": 30.0},
	"polymer_casing": {"in": {"rigid_polymer": 2}, "out": {"polymer_casing": 2}, "at": CURE, "heat": 20000.0},
	"refined_rubber": {"in": {"rubber_gel": 2, "ash": 1}, "out": {"refined_rubber": 3}, "at": POLYMER, "heat": 20000.0, "litres": 1.0},
	"electrical_rubber": {"in": {"refined_rubber": 2, "insulation_polymer": 1}, "out": {"electrical_rubber": 3}, "at": POLYMER, "heat": 20000.0},
	"reinforced_insulation": {"in": {"electrical_rubber": 1, "glass_cloth": 1}, "out": {"reinforced_insulation": 3}, "at": PRESS, "heat": 20000.0},
	"cable_jacket": {"in": {"flexible_polymer": 1}, "out": {"cable_jacket": 4}, "at": POLYMER, "heat": 10000.0, "litres": 1.0},
	"heat_cable_jacket": {"in": {"heat_polymer": 1, "reinforced_insulation": 1}, "out": {"heat_cable_jacket": 6}, "at": POLYMER, "heat": 15000.0, "litres": 1.0},
	"insulating_sleeve": {"in": {"cable_jacket": 1}, "out": {"insulating_sleeve": 8}, "at": LAB, "needs": "precision_cutter"},
	"sealing_gasket": {"in": {"refined_rubber": 1}, "out": {"sealing_gasket": 4}, "at": "industrial_press", "load": 25.0},
	# ---- resin
	"resin_precursor": {"in": {"coal_tar": 1, "varnish": 1}, "out": {"resin_precursor": 3}, "at": RESIN, "heat": 30000.0, "litres": 2.0},
	"industrial_resin": {"in": {"resin_precursor": 2}, "out": {"industrial_resin": 3}, "at": RESIN, "heat": 30000.0, "litres": 2.0},
	"cured_resin": {"in": {"industrial_resin": 1, "limestone_powder": 1}, "out": {"cured_resin": 4}, "at": CURE, "heat": 25000.0},
	"encapsulation_resin": {"in": {"industrial_resin": 2, "ceramic_powder": 1}, "out": {"encapsulation_resin": 6}, "at": RESIN, "heat": 20000.0},
	"substrate_resin": {"in": {"industrial_resin": 2, "quartz_powder": 1}, "out": {"substrate_resin": 4}, "at": RESIN, "heat": 20000.0},
	"cleaning_fluid": {"in": {"resin_precursor": 1, "ash": 1}, "out": {"cleaning_fluid": 6}, "at": RESIN, "heat": 15000.0, "litres": 4.0},
	"protective_coating": {"in": {"industrial_resin": 1, "cleaning_fluid": 1}, "out": {"protective_coating": 6}, "at": RESIN, "heat": 15000.0},
	"stir_solder_mask": {"in": {"industrial_resin": 1, "copper_grit": 1}, "out": {"solder_mask": 12}, "at": RESIN, "heat": 15000.0},
	"stir_etch_resist": {"in": {"industrial_resin": 1, "charcoal": 1}, "out": {"etch_resist": 12}, "at": RESIN, "heat": 15000.0},
	# ---- fibre and ceramic
	"spin_glass_fibre": {"in": {"electronic_glass": 1}, "out": {"glass_fibre": 6}, "at": "fibre_loom", "load": 10.0},
	"glass_cloth": {"in": {"glass_fibre": 2}, "out": {"glass_cloth": 2}, "at": "fibre_loom", "load": 14.0},
	"ceramic_powder": {"in": {"clay": 2, "quartz_powder": 1}, "out": {"ceramic_powder": 4}, "at": "ball_mill", "load": 12.0},
	"dense_ceramic": {"in": {"ceramic_powder": 2}, "out": {"dense_ceramic": 2}, "at": "industrial_kiln", "heat": 80000.0},
	"cut_ceramic_substrate": {"in": {"dense_ceramic": 1}, "out": {"ceramic_substrate": 8}, "at": "industrial_saw", "load": 12.0},
	# ---- boards
	"paper_board": {"in": {"insulating_paper": 2, "industrial_resin": 1}, "out": {"paper_board": 4}, "at": PRESS, "heat": 20000.0},
	"press_fibreglass_board": {"in": {"glass_cloth": 1, "substrate_resin": 1}, "out": {"fibreglass_board": 4}, "at": PRESS, "heat": 25000.0},
	"reinforced_substrate": {"in": {"glass_cloth": 3, "substrate_resin": 2}, "out": {"reinforced_substrate": 3}, "at": PRESS, "heat": 35000.0},
	"heat_substrate": {"in": {"glass_cloth": 1, "heat_polymer": 1, "dense_ceramic": 1}, "out": {"heat_substrate": 2}, "at": PRESS, "heat": 40000.0},
	"metal_substrate": {"in": {"heat_plate": 2, "insulating_film": 1, "thermal_pad": 1}, "out": {"metal_substrate": 1}, "at": PRESS, "heat": 30000.0},
	"clad_paper_board": {"in": {"paper_board": 2, "fine_copper_foil": 1}, "out": {"clad_paper_board": 2}, "at": PRESS, "heat": 20000.0},
	"press_copper_clad_board": {"in": {"fibreglass_board": 2, "fine_copper_foil": 3}, "out": {"copper_clad_board": 2}, "at": PRESS, "heat": 25000.0},
	"clad_reinforced_board": {"in": {"reinforced_substrate": 1, "fine_copper_foil": 2}, "out": {"clad_reinforced_board": 1}, "at": PRESS, "heat": 25000.0},
	"clad_heat_board": {"in": {"heat_substrate": 1, "fine_copper_foil": 2}, "out": {"clad_heat_board": 1}, "at": PRESS, "heat": 25000.0},
	"clad_metal_board": {"in": {"metal_substrate": 1, "fine_copper_foil": 1}, "out": {"clad_metal_board": 1}, "at": PRESS, "heat": 25000.0},
	# ---- foil, film, heat
	"fine_copper_foil": {"in": {"copper_strip": 1}, "out": {"fine_copper_foil": 6}, "at": FOIL, "load": 45.0},
	"insulating_film": {"in": {"insulation_polymer": 1}, "out": {"insulating_film": 6}, "at": FOIL, "load": 25.0},
	"thermal_pad": {"in": {"refined_rubber": 1, "ceramic_powder": 1}, "out": {"thermal_pad": 6}, "at": PRESS, "heat": 15000.0},
	"heat_sink_blank": {"in": {"copper_bar": 1}, "out": {"heat_sink_blank": 3}, "at": "industrial_press", "load": 40.0},
	"heat_sink": {"in": {"heat_sink_blank": 1}, "out": {"heat_sink": 1}, "at": "milling_machine", "load": 20.0},
	"file_heat_sink": {"in": {"heat_sink_blank": 1}, "out": {"heat_sink": 1}, "at": B, "needs": "hand_saw"},
	# ---- solder
	"refined_tin": {"in": {"tin_ingot": 2, "charcoal": 1}, "out": {"refined_tin": 2, "slag": 1}, "at": SOLDER, "heat": 20000.0},
	"solder_alloy": {"in": {"refined_tin": 2, "copper_grit": 1}, "out": {"solder_alloy": 3}, "at": SOLDER, "heat": 15000.0},
	"cast_solder_wire": {"in": {"solder_alloy": 1, "flux": 1}, "out": {"solder_wire": 16}, "at": SOLDER, "heat": 10000.0},
	"cast_solder_paste": {"in": {"solder_alloy": 1, "flux": 1, "cleaning_fluid": 1}, "out": {"solder_paste": 18}, "at": SOLDER, "heat": 10000.0},
	"cook_flux": {"in": {"resin_precursor": 1}, "out": {"flux": 8}, "at": SOLDER, "heat": 8000.0},
	# ---- old things out of new materials
	"mould_ic_package": {"in": {"encapsulation_resin": 1, "lead_frame": 1}, "out": {"ic_package": 3}, "at": CURE, "heat": 15000.0},
	"jacket_sensor_cable": {"in": {"copper_wire": 2, "cable_jacket": 1}, "out": {"sensor_cable": 12}, "at": LAB, "needs": "precision_cutter"},
	"jacket_data_cable": {"in": {"copper_wire": 2, "cable_jacket": 1, "tin_foil": 1}, "out": {"data_cable": 18}, "at": LAB, "needs": "precision_cutter"},
	"film_capacitor_polymer": {"in": {"insulating_film": 1, "tin_foil": 1, "component_lead": 6}, "out": {"film_capacitor": 6}, "at": LAB, "needs": "precision_cutter"},
	"feeder_cable_heat": {"in": {"copper_bar": 3, "heat_cable_jacket": 1}, "out": {"feeder_cable": 4}, "at": B, "needs": "crimping_tool"},
	# ---- connectors, cases, controls
	"connector_pins": {"in": {"copper_strip": 1, "refined_tin": 1}, "out": {"connector_pins": 24}, "at": "industrial_press", "load": 25.0},
	"edge_connector": {"in": {"connector_pins": 12, "cured_resin": 1}, "out": {"edge_connector": 2}, "at": LAB, "needs": "tweezers"},
	"backplane": {"in": {"clad_reinforced_board": 1, "edge_connector": 4, "solder_wire": 2}, "out": {"backplane": 1}, "at": LAB, "needs": "fine_soldering_iron"},
	"sealed_casing": {"in": {"polymer_casing": 1, "sealing_gasket": 1}, "out": {"sealed_casing": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"electronics_enclosure": {"in": {"sealed_casing": 2, "heat_sink": 1, "thermal_pad": 1}, "out": {"electronics_enclosure": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"panel_key": {"in": {"contact_tip": 2, "steel_spring": 2, "rigid_polymer": 1}, "out": {"panel_key": 4}, "at": LAB, "needs": "tweezers"},
	"coloured_lens": {"in": {"polymer_sheet": 1}, "out": {"coloured_lens": 3}, "at": LAB, "needs": "precision_cutter"},
	"bus_cable": {"in": {"copper_wire": 3, "cable_jacket": 1, "insulating_film": 1}, "out": {"bus_cable": 12}, "at": LAB, "needs": "precision_cutter"},
	# ---- components
	"cooled_transistor": {"in": {"power_transistor": 1, "heat_sink": 1, "thermal_pad": 1}, "out": {"cooled_transistor": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"cooled_mosfet": {"in": {"power_mosfet": 1, "heat_sink": 1, "thermal_pad": 1}, "out": {"cooled_mosfet": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"cooled_regulator": {"in": {"voltage_regulator": 2, "heat_sink": 1, "thermal_pad": 1}, "out": {"cooled_regulator": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"schottky_diode": {"in": {"junction_die": 2, "tin_foil": 1, "component_lead": 4, "encapsulation_resin": 1}, "out": {"schottky_diode": 4}, "at": LAB, "needs": "tweezers"},
	"surge_diode": {"in": {"junction_die": 4, "donor_material": 1, "component_lead": 4, "encapsulation_resin": 1}, "out": {"surge_diode": 4}, "at": LAB, "needs": "tweezers"},
	"board_fuse": {"in": {"component_lead": 2, "refined_tin": 1, "insulating_sleeve": 1, "electronic_glass": 1}, "out": {"board_fuse": 6}, "at": LAB, "needs": "tweezers"},
	# ---- machines
	"polymer_processor": {"in": {"steel_frame": 1, "steel_plate": 4, "heating_wire": 4, "induction_motor": 1, "copper_tube": 3, "electrical_enclosure": 1}, "out": {"polymer_processor": 1}, "at": B, "needs": "wrench"},
	"resin_reactor": {"in": {"steel_plate": 4, "heating_wire": 4, "valve_body": 2, "induction_motor": 1, "copper_tube": 3, "thermistor": 1}, "out": {"resin_reactor": 1}, "at": B, "needs": "wrench"},
	"curing_chamber": {"in": {"heating_wire": 5, "steel_sheet": 6, "insulation_panel": 2, "thermistor": 1, "electrical_enclosure": 1}, "out": {"curing_chamber": 1}, "at": B, "needs": "wrench"},
	"fibre_loom": {"in": {"steel_frame": 1, "induction_motor": 1, "steel_rod": 6, "spindle": 2, "steel_gear": 2}, "out": {"fibre_loom": 1}, "at": B, "needs": "wrench"},
	"foil_mill": {"in": {"steel_frame": 2, "three_phase_motor": 1, "steel_rod": 6, "precision_gear": 4, "industrial_bearing": 4}, "out": {"foil_mill": 1}, "at": B, "needs": "adjustable_wrench"},
	"composite_press": {"in": {"steel_frame": 2, "steel_plate": 6, "heating_wire": 6, "industrial_piston": 1, "electrical_enclosure": 1}, "out": {"composite_press": 1}, "at": B, "needs": "adjustable_wrench"},
	"solder_station": {"in": {"steel_sheet": 4, "heating_wire": 3, "crucible": 1, "thermistor": 1, "electrical_enclosure": 1}, "out": {"solder_station": 1}, "at": B, "needs": "wrench"},
	"design_desk": {"in": {"planks": 4, "steel_frame": 1, "screen_tube": 1, "computer_supply": 1, "keyboard": 1, "ic_memory": 1}, "out": {"design_desk": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"industrial_electronics_assembler": {"in": {"steel_frame": 2, "three_phase_motor": 1, "precision_gear": 6, "microcontroller": 1, "heating_wire": 4, "sealed_casing": 4, "solenoid": 4}, "out": {"industrial_electronics_assembler": 1}, "at": B, "needs": "adjustable_wrench"},
	"component_feeder": {"in": {"steel_sheet": 4, "polymer_casing": 6, "solenoid": 1, "steel_spring": 4}, "out": {"component_feeder": 1}, "at": B, "needs": "wrench"},
	"control_rack": {"in": {"electronics_enclosure": 2, "backplane": 1, "electronics_housing": 1, "cooled_regulator": 1}, "out": {"control_rack": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"machine_interface": {"in": {"sealed_casing": 1, "edge_connector": 1, "npn_transistor": 4, "photodiode": 2, "led": 5}, "out": {"machine_interface": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"item_reader": {"in": {"sealed_casing": 1, "photodiode": 4, "led": 4, "ic_comparator": 1, "electronic_glass": 1}, "out": {"item_reader": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"route_gate": {"in": {"steel_sheet": 3, "solenoid": 2, "photodiode": 3, "sealed_casing": 1}, "out": {"route_gate": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"operator_panel": {"in": {"polymer_casing": 1, "panel_key": 4, "coloured_lens": 4, "led": 4, "edge_connector": 1}, "out": {"operator_panel": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"signal_tower": {"in": {"steel_tube": 1, "coloured_lens": 3, "led": 6, "buzzer": 1, "npn_transistor": 4}, "out": {"signal_tower": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"governor_drive": {"in": {"sealed_casing": 1, "governor": 1, "solenoid": 1, "npn_transistor": 2, "operational_amplifier": 1, "edge_connector": 1}, "out": {"governor_drive": 1}, "at": LAB, "needs": "precision_screwdriver"},
	"signal_terminal": {"in": {"polymer_casing": 1, "cured_resin": 1, "connector_pins": 12}, "out": {"signal_terminal": 2}, "at": LAB, "needs": "precision_screwdriver"},
}


static func all() -> Dictionary:
	var out: Dictionary = RECIPES.duplicate()
	for id: String in RECIPES:
		var r: Dictionary = RECIPES[id]
		if r["at"] != LAB:
			continue
		var made: String = (r["out"] as Dictionary).keys()[0]
		var many: int = int(r["out"][made])
		var whole: bool = EraFive.MACHINES.has(made) or made in ["backplane", "electronics_enclosure"]
		out["assemble_" + id] = {"in": r["in"], "out": {made: many if whole else many * 2 if many < 6 else many * 3 / 2}, "at": "electronics_assembler", "load": 24.0, "work": 6 if whole else 2}
	return out
