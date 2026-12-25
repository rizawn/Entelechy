class_name Drills
extends RefCounted
## The fifteen drills, from a shaft in the ground to a mining station. What they are called, what they bring up in a
## minute, how deep they reach and what they are made of. Each brings up what lies below it (Fields) and nothing else;
## a better ore gives more for the same work.
##
##   pieces  what one run brings up;  work: turns of a run in fours;  rpm: speed at which it gives its rate
##   rate = rpm * pieces / (4 * work)

## kind -> [tier, pieces, work, load on iron ore in N*m, rpm, layers it reaches]. Those of tiers 10 to 12, 14 and 15 run
## on current out of their own store, see DrillUnit, and those of 2 to 4 on steam: for them the load is a word only.
const TIERS: Dictionary = {
	"drill": [1, 2, 4, 15.0, 64.0, 1],
	"steam_piston_drill": [2, 4, 5, 15.0, 60.0, 1],
	"steam_drill": [3, 4, 3, 15.0, 60.0, 1],
	"reinforced_drill": [4, 4, 2, 15.0, 60.0, 2],
	"industrial_drill": [5, 4, 2, 60.0, 90.0, 2],
	"dc_drill": [6, 8, 5, 55.0, 150.0, 2],
	"geared_drill": [7, 12, 5, 95.0, 150.0, 2],
	"electric_drill": [8, 4, 2, 60.0, 240.0, 2],
	"precision_drill": [9, 8, 2, 130.0, 150.0, 2],
	"smart_drill": [10, 12, 3, 150.0, 180.0, 2],
	"plc_drill": [11, 16, 3, 190.0, 180.0, 2],
	"multi_drill": [12, 16, 2, 300.0, 150.0, 2],
	"hydraulic_drill": [13, 24, 3, 190.0, 180.0, 3],
	"cnc_rig": [14, 32, 3, 380.0, 180.0, 3],
	"extraction_station": [15, 32, 2, 600.0, 150.0, 3],
}
## The quarry machine is no tier: it breaks stone, and no ore.
const QUARRY: Array = [0, 8, 3, 60.0, 90.0, 2]
const QUARRY_VEINS: PackedStringArray = ["limestone", "gravel_patch"]

const BEHIND: Array = [Vector2i(-1, 0)]
const SIGNALS: Array = ["L", "N", "+", "-", "ENABLE", "SLOW", "RESET", "READY", "RUN", "FAULT", "FULL", "PULSE"]
const STORES: Array = ["never", "at 50 in store", "at 100 in store", "at 200 in store", "at 400 in store", "at 800 in store"]

const MACHINES: Dictionary = {
	"steam_piston_drill": {"name": "Steam piston drill", "group": "Processing", "ports": [], "digs": true, "steam": EraTwo.ALL, "joules": 6000.0, "watts": 400.0,
		"role": "A piston on a tripod hammers its bit into soft ore. Needs only a steam pipe, no shaft."},
	"reinforced_drill": {"name": "Reinforced steam drill", "group": "Processing", "ports": [], "digs": true, "steam": EraTwo.ALL, "joules": 12000.0, "watts": 900.0, "holds": 150,
		"role": "The first that goes below the surface: it reaches the intermediate layer. Steam alone, but much of it."},
	"dc_drill": {"name": "Direct current drill", "group": "Processing", "ports": [], "digs": true, "covers": BEHIND, "inertia": 8.0, "friction": 1.0, "source": EraThree.LINE, "wire": true, "holds": 150,
		"el": {"type": "dc_motor", "posts": ["+", "-"], "v": 120.0, "w": 1200.0, "rpm": 150.0, "eff": 0.86}, "role": "Two wires instead of a boiler. With less than 120 V it turns slower and brings up less."},
	"geared_drill": {"name": "Geared electric drill", "group": "Processing", "ports": [], "digs": true, "covers": BEHIND, "inertia": 12.0, "friction": 1.4, "source": EraThree.LINE, "wire": true, "holds": 200,
		"el": {"type": "dc_motor", "posts": ["+", "-"], "v": 120.0, "w": 2000.0, "rpm": 150.0, "eff": 0.88}, "role": "A gearbox gives its bit the strength for hard ground. Direct current, 120 V."},
	"precision_drill": {"name": "Precision drill", "group": "Processing", "ports": [], "digs": true, "covers": BEHIND, "inertia": 14.0, "friction": 1.4, "source": EraThree.LINE, "wire": true, "holds": 250, "probe": true,
		"el": {"type": "motor3", "posts": EraThree.PHASES, "v": 400.0, "w": 3000.0, "rpm": 150.0, "eff": 0.9}, "role": "Measures while it drills: load, speed and what lies in the layers it does not reach. Needs no program."},
	"smart_drill": {"name": "Smart drill", "group": "Processing", "ports": [], "digs": true, "covers": BEHIND, "shop": true, "holds": 300, "probe": true, "sets": STORES,
		"el": {"type": "housing", "posts": SIGNALS, "v": 400.0, "w": 3500.0, "links": 14}, "role": "Looks along its belt into the crate at the end. Open it to say when it shall rest; it goes on by itself when half of that is gone."},
	"plc_drill": {"name": "Controlled drill", "group": "Processing", "ports": [], "digs": true, "covers": BEHIND, "shop": true, "unit": true, "data": true, "holds": 300, "probe": true, "sets": STORES,
		"el": {"type": "housing", "posts": SIGNALS, "v": 400.0, "w": 4500.0, "links": 14}, "role": "Made for a controller: ENABLE and SLOW tell it what to do, RUN, FAULT, FULL and a pulse for every load tell what it does. Without wires it just works."},
	"multi_drill": {"name": "Multi-head drill", "group": "Processing", "ports": [], "digs": true, "covers": [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(0, 1), Vector2i(-1, 1)], "base": 1, "shop": true, "unit": true, "data": true, "holds": 400, "probe": true, "sets": STORES,
		"heads": [Vector2i(0, 0), Vector2i(0, -1), Vector2i(0, 1)], "el": {"type": "housing", "posts": SIGNALS, "v": 400.0, "w": 6000.0, "links": 14}, "role": "Three heads side by side. A head that stands beside the ore, or for which there is no current, brings up nothing."},
	"hydraulic_drill": {"name": "Hydraulic deep drill", "group": "Processing", "ports": [], "digs": true, "covers": [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(-1, 1)], "base": 1, "inertia": 20.0, "friction": 1.5, "source": EraThree.LINE, "holds": 400, "probe": true,
		"fluid": {"of": "oil", "ports": ["A", "B"], "text": "motor {n} A B 110 cm3 0 N*m"}, "role": "Oil turns it, slow and strong, down to the deep layer. One hydraulic unit of 20 litres a minute brings it close to its full speed; all the oil comes back."},
	"cnc_rig": {"name": "CNC mining rig", "group": "Processing", "ports": [], "digs": true, "covers": [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(-1, 1)], "base": 2, "shop": true, "unit": true, "data": true, "holds": 500, "gives": 2, "probe": true, "sets": STORES,
		"el": {"type": "housing", "posts": SIGNALS, "v": 400.0, "w": 9000.0, "links": 14}, "role": "Drives a rock crown that you make yourself on a CNC lathe. The crown wears by what it brings up; without one the rig stands still."},
	"extraction_station": {"name": "Extraction station", "group": "Processing", "ports": [], "digs": true, "base": 2, "shop": true, "unit": true, "data": true, "holds": 900, "gives": 2, "probe": true, "sets": STORES,
		"covers": [Vector2i(-1, 0), Vector2i(-2, 0), Vector2i(0, -1), Vector2i(-1, -1), Vector2i(-2, -1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-2, 1)], "heads": [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-2, -1), Vector2i(-2, 1)],
		"el": {"type": "housing", "posts": SIGNALS, "v": 400.0, "w": 12000.0, "links": 14}, "role": "A works for itself, with four heads. Ask it for a number of pieces, by hand or over the data cable, and it brings up just that, as far as ground, current and room allow."},
}

## Where each is unlocked: name of the stage -> kinds.
const OPENS: Dictionary = {"Phase D: Steam conversion": ["steam_piston_drill"], "Mining and transport": ["reinforced_drill"], "Direct current": ["dc_drill"], "Electromechanical control": ["geared_drill"],
	"Control everywhere": ["precision_drill"], "Industrial control": ["smart_drill"], "The operator": ["plc_drill"], "Arms for every task": ["multi_drill"], "Oil under pressure": ["hydraulic_drill"],
	"Tools that follow a drawing": ["crown_body", "rock_crown", "cnc_rig"], "The precision factory": ["extraction_station"]}

const RECIPES: Dictionary = {
	"steam_piston_drill": {"in": {"frame": 2, "blade": 2, "iron_rod": 2, "piston_assembly": 1, "metal_cylinder": 1, "metal_seal": 1, "steam_pipe": 1}, "out": {"steam_piston_drill": 1}, "at": "workbench"},
	"reinforced_drill": {"in": {"steel_frame": 1, "drill_head": 2, "cylinder_casting": 1, "industrial_piston": 1, "industrial_bearing": 2, "steel_shaft": 1, "valve_body": 1}, "out": {"reinforced_drill": 1}, "at": "workbench", "needs": "wrench"},
	"dc_drill": {"in": {"steel_frame": 2, "drill_head": 2, "dc_motor": 2, "steel_gear": 3, "industrial_bearing": 2, "terminal_strip": 1}, "out": {"dc_drill": 1}, "at": "workbench", "needs": "wrench"},
	"geared_drill": {"in": {"steel_frame": 2, "drill_head": 3, "heavy_dc_motor": 1, "industrial_gearbox": 1, "steel_shaft": 1, "industrial_bearing": 2}, "out": {"geared_drill": 1}, "at": "workbench", "needs": "wrench"},
	"precision_drill": {"in": {"steel_frame": 2, "drill_head": 3, "heavy_motor_kit": 1, "precision_gear": 4, "industrial_bearing": 4, "sensor_controller": 1, "current_sensor": 1, "speed_sensor": 1}, "out": {"precision_drill": 1}, "at": "workbench", "needs": "wrench"},
	"smart_drill": {"in": {"steel_frame": 3, "drill_head": 3, "heavy_motor_kit": 1, "motor_drive": 1, "electronics_enclosure": 1, "machine_interface": 1, "heat_sink": 2, "industrial_bearing": 4}, "out": {"smart_drill": 1}, "at": "workbench", "needs": "wrench"},
	"plc_drill": {"in": {"steel_frame": 3, "drill_head": 4, "heavy_motor_kit": 2, "motor_drive": 1, "input_board": 1, "output_board": 1, "load_sensor": 1, "industrial_bearing": 4}, "out": {"plc_drill": 1}, "at": "workbench", "needs": "wrench"},
	"multi_drill": {"in": {"steel_frame": 6, "drill_head": 9, "great_motor": 1, "reduction_gear": 3, "steel_shaft": 3, "input_board": 1, "output_board": 1, "industrial_bearing": 8}, "out": {"multi_drill": 1}, "at": "workbench", "needs": "wrench"},
	"hydraulic_drill": {"in": {"steel_frame": 5, "drill_head": 8, "hydraulic_motor": 2, "hydraulic_cylinder": 2, "valve_block": 1, "hydraulic_hose": 4, "industrial_bearing": 6}, "out": {"hydraulic_drill": 1}, "at": "workbench", "needs": "wrench"},
	"crown_body": {"in": {"steel_stock": 2}, "out": {"crown_body": 1}, "at": "cnc_lathe", "job": "crown_body"},
	"rock_crown": {"in": {"crown_body": 1, "carbide_insert": 6, "solder_alloy": 1}, "out": {"rock_crown": 1}, "at": "workbench"},
	"cnc_rig": {"in": {"machine_bed": 1, "feed_axis": 2, "main_spindle": 1, "servo_drive": 2, "precision_gear": 6, "steel_frame": 6, "electronics_enclosure": 1}, "out": {"cnc_rig": 1}, "at": "workbench", "needs": "wrench"},
	"extraction_station": {"in": {"multi_drill": 1, "hydraulic_cylinder": 4, "machine_plate": 12, "plc_cpu": 1, "network_board": 1, "large_display": 1, "servo_drive": 4, "steel_frame": 8}, "out": {"extraction_station": 1}, "at": "workbench", "needs": "wrench"},
}

const ITEMS: Dictionary = {
	"crown_body": {"name": "Crown body", "group": "part", "desc": "A steel ring for the head of a mining rig, cut on a CNC lathe. It still wants its teeth."},
	"rock_crown": {"name": "Rock crown", "group": "tool", "desc": "Six carbide teeth on a steel ring. A CNC mining rig brings up twenty thousand pieces with one."},
}


static func tier(kind: String) -> int:
	return TIERS[kind][0] if TIERS.has(kind) else 0


static func depth(kind: String) -> int:
	return TIERS[kind][5] if TIERS.has(kind) else QUARRY[5]


## Pieces a minute at its proper speed, on ore of quality 1.
static func rate(kind: String) -> float:
	var t: Array = TIERS.get(kind, QUARRY)
	return float(t[4]) * float(t[1]) / (RecipeDB.REVS * float(t[2]))


static func with_machines(older: Dictionary) -> Dictionary:
	var out: Dictionary = EraSix.merged(older.merged(Belts.MACHINES), MACHINES.merged(SiteWork.MACHINES))
	out["hydraulic_drill"]["oil"] = true # which hoses fit, see BuildingDB.LINKS
	return out


## The stages with what of this opens in them.
static func with_stages(stages: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: Dictionary in stages:
		var more: Dictionary = s.duplicate()
		more["unlocks"] = Array(s["unlocks"]) + OPENS.get(s["name"], []) + Belts.OPENS.get(s["name"], []) + SiteWork.OPENS.get(s["name"], [])
		out.append(more)
	return out


## Puts what a drill brings up into the recipes: for `drill` those that are there change their numbers, for the others
## each patch it can work gets one. Cleared rocks and old ore deposits have no end, so only the drills that always did
## may stand on them, at their old pace.
static func add_recipes(all: Dictionary) -> void:
	for id: String in all.keys().filter(func(r: String) -> bool: return all[r].has("vein")):
		var r: Dictionary = all[id]
		var item: String = (r["out"] as Dictionary).keys()[0]
		if not Deposits.PATCHES.has(r["vein"]): # the list and no function: this runs while classes load, and that one may come later
			for old: Array in [["steam_drill", 1, 1.0], ["industrial_drill", 2, 4.0], ["quarry_machine", 3, 4.0]]:
				if old[0] != "quarry_machine" or r["vein"] == "rock":
					all[id.replace("drill_", old[0] + "_")] = {"in": {}, "out": {item: int(r["out"][item]) * int(old[1])}, "at": old[0], "load": float(r["load"]) * float(old[2]), "work": maxi(1, int(r["work"]) / 2), "vein": r["vein"]}
			continue
		var hard: float = float(r["load"]) / 15.0
		for kind: String in TIERS.keys() + ["quarry_machine"]:
			var t: Array = TIERS.get(kind, QUARRY)
			if kind == "electric_drill" or kind == "quarry_machine" and not QUARRY_VEINS.has(r["vein"]): # it works as an industrial one, see BuildingDB
				continue
			all[id.replace("drill_", kind + "_")] = {"in": {}, "out": {item: t[1]}, "at": kind, "load": float(t[3]) * hard, "work": t[2], "vein": r["vein"]}
