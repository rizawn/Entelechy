class_name MachineBill
extends RefCounted
## What a machine of one's own is made of: every unit of its plan is a thing somebody has to make first. Larger ones
## cost more. Recipes of closed plans come from here, see Designs.

const FRAME: Dictionary = {"frame_rail": 4, "machine_plate": 1, "steel_bolt": 8}
## word of a circuit -> [item, unit that makes it larger, how much of that one item stands for]
const OIL: Dictionary = {"pump": ["hydraulic_unit", "kW", 5.5], "relief": ["relief_manifold"], "reducer": ["relief_manifold"], "valve": ["oil_valve"], "valve3": ["oil_valve"], "flow": ["flow_regulator"], "check": ["valve_spool"],
	"filter": ["oil_filter"], "cooler": ["oil_cooler", "kW", 4.0], "store": ["oil_accumulator", "l", 4.0], "meter": ["flow_transmitter"], "gauge": ["pressure_transmitter"], "motor": ["hydraulic_motor", "cm3", 50.0],
	"cylinder": ["hydraulic_cylinder", "mm", 125.0], "press": ["press_frame"], "lift": ["machine_plate"], "push": ["machine_plate"], "gate": ["machine_plate"], "line": ["hydraulic_hose"]}
const AIR: Dictionary = {"compressor": ["air_compressor", "kW", 2.2], "vessel": ["air_tank", "l", 200.0], "relief": ["air_valve"], "reducer": ["air_service_unit"], "valve": ["air_valve"], "valve3": ["air_valve"], "flow": ["air_valve"],
	"check": ["air_valve"], "filter": ["filter_element"], "meter": ["flow_transmitter"], "gauge": ["pressure_transmitter"], "motor": ["air_cylinder", "cm3", 50.0], "cylinder": ["air_cylinder", "mm", 63.0], "jaws": ["air_jaws"],
	"press": ["press_frame"], "lift": ["machine_plate"], "push": ["machine_plate"], "gate": ["machine_plate"], "line": ["air_hose"]}
const TOOL: Dictionary = {"lathe": "cnc_lathe", "mill": "cnc_mill", "printer": "polymer_printer", "gauge": "measuring_station"}
const ALLOWED: PackedStringArray = ["plc", "robot", "machine", "store", "oil", "air", "lathe", "mill", "printer", "gauge", "drive"]


static func of(text: String) -> Dictionary:
	var out: Dictionary = FRAME.duplicate()
	for u: Array in CellBench.split("machine", text)["units"]:
		match String(u[1]):
			"plc":
				_add(out, "plc_cpu", 1)
				_add(out, "plc_supply", 1)
				var need: Dictionary = PlcText.read(u[4]).modules()
				for slot: int in need:
					var want: String = PlcText.MODULE[need[slot][0]][0]
					for kind: String in PlcRack.MODULES:
						if PlcRack.MODULES[kind][0] == want:
							_add(out, kind, 1)
			"robot":
				var r: RobotText = RobotText.read_robot(u[4])
				for kind: String in EraSix.MACHINES:
					if EraSix.MACHINES[kind].get("robot", "") == r.arm:
						_add(out, kind, 1)
						break
				if r.tool_ != "":
					_add(out, r.tool_, 1)
			"machine":
				_add(out, RecipeDB.RECIPES[u[2]]["at"], 1)
			"store":
				_add(out, "frame_rail", 2)
			"oil", "air":
				var book: Dictionary = AIR if u[1] == "air" else OIL
				var many: int = 0
				for r: Dictionary in FluidText.read(u[4], u[1] == "air")["rows"]:
					if not book.has(r["k"]):
						continue
					many += 1
					var x: Array = book[r["k"]]
					var size: float = (r["v"].get(x[1], [0.0]) as Array)[0] if x.size() > 1 else 0.0
					_add(out, x[0], maxi(1, ceili(size / float(x[2]) - 0.01)) if x.size() > 1 else 1)
				_add(out, "air_hose" if u[1] == "air" else "hydraulic_hose", maxi(1, many / 2))
				if u[1] == "oil":
					_add(out, "hydraulic_oil", ceili((maxf(String(u[2]).to_float(), 10.0) if u[2] != "" else 50.0) / 10.0) + 1)
			"lathe", "mill", "printer", "gauge":
				_add(out, TOOL[u[1]], 1)
				for t: String in CncText.read(u[4], u[1]).tools.values():
					_add(out, t, 1)
			"drive":
				var d: DriveCore = DriveCore.read(u[4])
				_add(out, "drive_kit", ceili(d.kw / 2.2))
				if d.ratio > 1.0:
					_add(out, "precision_gear", 2 if d.ratio <= 10.0 else 4)
				match d.end:
					"shaft":
						_add(out, "spindle", 1)
					"screw":
						_add(out, "ball_screw", ceili(d.way / 1000.0))
						_add(out, "linear_rail", ceili(d.way / 1000.0) * 2)
					"belt":
						_add(out, "conveyor", ceili(d.long))
	return out


static func _add(out: Dictionary, id: String, n: int) -> void:
	out[id] = int(out.get(id, 0)) + n


## Why this cannot stand in a machine of one's own, "" when it can: [line, words] or [].
static func refuses(u: Array) -> Array:
	if not u[1] in ALLOWED:
		return [0, "a machine cannot have a %s inside: that needs a hall" % u[1]]
	if u[1] == "machine" and RecipeDB.RECIPES.has(u[2]):
		var r: Dictionary = RecipeDB.RECIPES[u[2]]
		if r.has("vein") or r.has("litres") or r.get("own", false) or not BuildingDB.INFO.has(r["at"]) or BuildingDB.INFO[r["at"]].has("fire"):
			return [0, "%s needs water, a fire or the ground: it cannot stand in a machine" % u[2]]
	return []
