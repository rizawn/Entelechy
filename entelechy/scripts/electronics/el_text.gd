class_name ElText
extends RefCounted
## What electronic machines say about themselves in words, and what a click on them with a tool in the hand means.

const LAB: PackedStringArray = ["computer", "monitoring_station", "design_desk"] # opened like a bench, without being one
const SETS: PackedStringArray = ["interface", "reader", "panel", "zone", "screen"] # devices with something to set on them
const PROGRAMS: PackedStringArray = ["plc_cpu", "control_station"]
const SCREENS: PackedStringArray = ["hmi_panel", "wall_display"]
const LOW_V: float = 1.0 / 3.0 # share of the supply below which a post counts as low, above two of them as high


## Whether a click opens the laboratory view (LabView).
static func opens(kind: String) -> bool:
	return BuildingDB.INFO[kind].has("bench") or BuildingDB.INFO[kind].has("own") or BuildingDB.INFO[kind].has("robot") or PROGRAMS.has(kind) or SCREENS.has(kind) or BuildingDB.INFO[kind].has("unit") or LAB.has(kind) or SETS.has(BuildingDB.INFO[kind].get("gadget", ""))


## What the hint says about a click with nothing special in the hand.
static func does(b: Dictionary) -> String:
	if PROGRAMS.has(b["kind"]) or BuildingDB.INFO[b["kind"]].has("robot"):
		return "Look into its program"
	if BuildingDB.INFO[b["kind"]].has("unit"):
		return "Look what it does"
	if SCREENS.has(b["kind"]):
		return "Stand at the screen"
	if BuildingDB.INFO[b["kind"]].has("gadget"):
		return "Press its keys" if b["kind"] == "operator_panel" else "Set it"
	if b["kind"] == "design_desk":
		return "Draw and test circuits"
	if BuildingDB.INFO[b["kind"]].has("rack"):
		return "Put boards in or take them out"
	if BuildingDB.INFO[b["kind"]].has("bench"):
		return "Work on the board" if b.has("bread") or b.has("made") else "Put a board on it"
	return "Look at the measurements" if b["kind"] == "monitoring_station" else "Look into its program"


static func diagnose(plant: PlantSim, cell: Vector2i, b: Dictionary) -> String:
	var kind: String = b["kind"]
	var info: Dictionary = BuildingDB.INFO[kind]
	if info.has("reads"):
		return ElSensors.text(plant, cell, b)
	if info.has("gadget"):
		return ElGadgets.text(plant, cell, b)
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	var run: Object = plant.boards.runs.get(cell)
	var data: DataNet = plant.boards.data
	if info.has("bench"):
		return _house(b, run as ElHouse)
	if p == null:
		return "NOT CONNECTED: tie a cable to it"
	if run is RobotUnit or run is MotionUnit or run is NetUnit or run is StationUnit or run is PanelUnit:
		return run.state()
	if kind == "plc_supply":
		return "GIVES 10 V to its row" if float(b.get("heat", 0.0)) > 1.0 else "WAITING FOR POWER: it wants 230 V at L and N"
	if kind == "agv_charger":
		return "WAITING FOR POWER: it wants 400 V at L and N" if float(b.get("heat", 0.0)) < 1.0 else "CHARGES a vehicle" if b.get("gives", false) else "READY: a vehicle charges at the stop beside it"
	if kind == "design_desk":
		return "READY" if float(b.get("heat", 0.0)) > 1.0 else "WAITING FOR POWER: it wants 230 V. One can draw on it all the same"
	if kind == "motor_drive":
		if float(b.get("heat", 0.0)) < 1.0:
			return "WAITING FOR POWER: it wants 230 V at L and N"
		var duty: float = b.get("duty", 0.0)
		return "WAITING: no signal at S" if absf(duty) < 0.01 else "DRIVING: %.0f %%%s, %.0f W" % [absf(duty) * 100.0, " backwards" if duty < 0.0 else "", p.va]
	if kind == "data_hub":
		return "WAITING FOR POWER: it wants 230 V" if not data.powered(cell) else "JOINS %d machines" % data.reach(cell).size()
	if data.same_address(cell):
		return "ADDRESS TAKEN TWICE: another machine on this cable is number %d too" % int(b.get("node", 0))
	if run is ElStation:
		if not run.on:
			return "WAITING FOR POWER: it wants 230 V"
		return "HEARS NOTHING: no controller sends anything" if run.now.is_empty() else "SHOWS %d lines" % run.now.size()
	if run is ElComputer:
		if not b.get("on", true):
			return "SWITCHED OFF"
		if ElComputer.missing(b) != "":
			return ElComputer.missing(b)
		if not run.on:
			return "WAITING FOR POWER: it wants 230 V"
	elif run is ElBrain and not run.fed():
		return "NO SUPPLY: it wants 12 to 60 V at L and N"
	if run == null:
		return ""
	return _thinks(b, run.cpu) + (". NOBODY ANSWERS at address %d" % data.lost[cell] if data.lost.has(cell) else "")


static func _thinks(b: Dictionary, cpu: Processor) -> String:
	if cpu.program().is_empty():
		return "NO PROGRAM: click it to write one"
	if cpu.stopped() != 0:
		return Processor.STOPS[cpu.stopped()]
	return "STOPPED BY HAND" if b.get("paused", false) else "RUNS"


static func _house(b: Dictionary, run: ElHouse) -> String:
	var bench: bool = b["kind"] == "electronics_workbench"
	if ElRack.all_in(b).any(func(x: Array) -> bool: return Designs.of(x[0]).get("lost", false)):
		return "DESIGN MISSING: nobody knows what is on the board. Read in its file at the desk, and it works again"
	if run == null:
		if not ElRack.all_in(b).is_empty():
			return "SWITCHED OFF: no cable brings it 24 V"
		return "FREE: click it and lay a breadboard on it" if bench else "EMPTY: click it and put a board in"
	if b.has("rack") and run.c.status != 0:
		return "THE BOARDS DISAGREE: two of them drive one line, or something chases itself"
	var burnt: PackedStringArray = []
	for i in run.c.parts.size():
		if run.c.parts[i].get("burnt", false):
			burnt.append("%s %d" % [ElParts.of(run.c.parts[i]["k"])["name"], i + 1])
	if not burnt.is_empty():
		return "BURNT OUT: %s" % ", ".join(burnt.slice(0, 3)).to_lower()
	if bench and not ElHouse.lab_of(b)["on"]:
		return "SWITCHED OFF"
	if not run.fed():
		return "WAITING FOR POWER: it wants 230 V at L and N" if bench else "NO SUPPLY: it wants 12 to 60 V at L and N"
	if run.c.behind > 0.05:
		return "RUNS BEHIND: it swings faster than can be followed, so it lives at %d %% of its pace" % roundi(100.0 * (1.0 - run.c.behind))
	return "WORKS"


## Lines for the inspector.
static func lines(plant: PlantSim, cell: Vector2i, out: Array[String]) -> void:
	var b: Dictionary = plant.session.buildings[cell]
	var info: Dictionary = BuildingDB.INFO[b["kind"]]
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	if info.has("reads"):
		out.append("Scale: 1 V at nothing, 9 V at %s" % ElSensors.show(info["reads"], ElSensors.full(b["kind"], b)))
		if p != null:
			out.append("Supply %.1f V, signal %.2f V" % [absf(p.volts), p.va])
		return
	if info.has("gadget"):
		_gadget(b, p, out)
		if info.has("data"):
			_data(plant, cell, out)
		return
	if p != null:
		out.append("%.1f V at L and N, %.1f W taken" % [absf(p.volts), absf(p.watts)])
	if b["kind"] == "motor_drive" and p != null:
		out.append("Gives %.0f V, %.2f A, %.0f W" % [absf(float(b.get("duty", 0.0))) * float(p.el["v"]), p.amps, p.va])
	var n: int = EraThree.el_of(b["kind"]).get("relays", 0)
	if n > 0:
		out.append("Contacts: %s" % ", ".join(range(n).map(func(k: int) -> String: return "K%d %s" % [k + 1, "closed" if int(b.get("rel", 0)) >> k & 1 else "open"])))
	if info.has("own"):
		out.append("Posts: %s" % ControllerBook.wiring(info["own"]))
	if info.has("data") and b["kind"] != "data_hub":
		_data(plant, cell, out)
	var unit: RobotUnit = plant.boards.runs.get(cell) as RobotUnit
	if unit != null:
		out.append("%s robot, %.0f kg, %d pieces carried" % [RobotArm.KINDS[unit.arm()]["name"], RobotArm.KINDS[unit.arm()]["kg"], int(unit.core.s["sum"])])
		out.append("At its flange: %s" % (ItemDB.item_name(unit.core.s["tool"]) if unit.core.s["tool"] != "" else "nothing"))
		if unit.core.s["held"] != "":
			out.append("Holds %s x %d" % [ItemDB.item_name(unit.core.s["held"]), unit.core.s["many"]])
	if not (b.get("tray", {}) as Dictionary).is_empty():
		out.append("%s: %s" % ["Carries" if info.has("motion") else "At its foot", ItemDB.cost_text(b["tray"])])
	for k in (b.get("rack", []) as Array).size():
		if b["rack"][k] != null:
			out.append("Place %d: %s" % [k + 1, ItemDB.item_name(b["rack"][k]["made"])])
	if b.has("made"):
		out.append("Holds %s" % ItemDB.item_name(b["made"]))
	elif b.has("bread"):
		out.append("Breadboard with %d parts" % (b["bread"]["parts"] as Array).size())
	var run: Object = plant.boards.runs.get(cell)
	if run is ElStation:
		for l: String in run.now.keys().slice(0, 6):
			var name: String = b.get("watch", {}).get(l, {}).get("name", "")
			out.append("%s: %s" % [name if name != "" else l, run.read(l)])


static func _data(plant: PlantSim, cell: Vector2i, out: Array[String]) -> void:
	var b: Dictionary = plant.session.buildings[cell]
	out.append("Data address %d%s, %d others on its cable" % [int(b.get("node", 0)), " (%s)" % b["tag"] if b.has("tag") else "", plant.boards.data.others(cell)])


static func _gadget(b: Dictionary, p: CircuitNet.Part, out: Array[String]) -> void:
	if p != null:
		out.append("Supply %.1f V" % absf(p.volts))
		var all: PackedStringArray = ElGadgets.posts(p)
		for i in range(0, all.size(), 4):
			out.append(", ".join(all.slice(i, i + 4)))
	if b.has("picks"):
		for i in 3:
			if b["picks"][i] != "":
				out.append("Class %d: %s" % [i + 1, ItemDB.item_name(b["picks"][i])])


# ---------------------------------------------------------------- tools in the hand

## "" when this tool has nothing to say here.
static func tool(cell: Vector2i, b: Dictionary, id: String) -> String:
	var kind: String = b["kind"]
	if id == "logic_probe" and EraThree.el_of(kind).get("type", "") in ["housing", "gadget"]:
		return "probe"
	if id == "inspection_lens" and (b.has("bread") or b.has("made")):
		return "lens"
	if id == "desoldering_pump" and b.has("made"):
		return "desolder"
	if BuildingDB.INFO[kind].get("own", "") != "" and Bread.BOARDS.has(id):
		return ""
	return "lab" if opens(kind) else ""


## Which signal posts are high, low or open.
static func probe(plant: PlantSim, cell: Vector2i) -> String:
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	var tied: Dictionary = plant.current.tied(cell) if p != null else {}
	if BuildingDB.INFO[plant.session.buildings[cell]["kind"]].has("gadget"):
		return "Logic probe: %s" % (", ".join(ElGadgets.posts(p)) if p != null else "no cable is tied to it")
	var out: PackedStringArray = []
	for i in (p.posts.size() if p != null else 0):
		if tied.has(EraFour.FIRST_SIGNAL + i):
			var v: float = p.posts[i].volts
			out.append("%d %s" % [i + 1, "low" if v < EraFour.GIVES * LOW_V else "high" if v > EraFour.GIVES * 2.0 * LOW_V else "between, %.1f V" % v])
	return "Logic probe: %s" % (", ".join(out) if not out.is_empty() else "nothing is tied to its signal posts")


static func lens(plant: PlantSim, cell: Vector2i) -> String:
	var h: ElHouse = plant.boards.runs.get(cell) as ElHouse
	if h == null or h.strip.is_empty():
		return "Lens: nothing to look at"
	var bad: PackedStringArray = ElFaults.of(h.c, PackedInt32Array([h.strip[0], h.strip[1]]))
	return "Lens: no fault to be seen" if bad.is_empty() else "Lens: %s%s" % [". ".join(bad.slice(0, 2)), ", and %d more" % (bad.size() - 2) if bad.size() > 2 else ""]


## Takes a finished board out of a machine and apart. Returns "" or why not.
static func desolder(s: GameSession, b: Dictionary) -> String:
	var item: String = b["made"]
	var back: Dictionary = Pcb.bill(Designs.of(item)["pcb"])
	back["bare_" + Designs.id_of(item)] = 1
	var burnt: Array = (b.get("live", []) as Array).filter(func(x: Dictionary) -> bool: return x.get("burnt", false))
	for x: Dictionary in burnt:
		back[x["k"]] = int(back[x["k"]]) - 1
		if back[x["k"]] == 0:
			back.erase(x["k"])
	var why: String = ElWork.give(s, back)
	if why == "":
		ElWork.empty(b)
	return why


# ---------------------------------------------------------------- where cables end and what glows

## kind -> [middle of its row of posts, from there to the last one]
const ROBOT: Array = [Vector3(-0.34, 0.94, 0.0), Vector3(0.0, 0.0, 0.26)]
const STRIP2: Array = [Vector3(-0.34, 1.04, 0.0), Vector3(0.0, 0.0, 0.10)]
const STRIP3: Array = [Vector3(-0.40, 1.14, 0.0), Vector3(0.0, 0.0, 0.13)]
const DRILL: Array = [Vector3(-1.38, 1.30, 0.0), Vector3(0.0, 0.0, 0.32)]
const POSTS: Dictionary = {"grading_rig": [Vector3(0.20, 1.30, 0.10), Vector3(0.0, 0.0, 0.32)], "earthmover": [Vector3(0.26, 1.30, -0.60), Vector3(0.0, 0.0, 0.32)], "concrete_pump": [Vector3(0.20, 1.30, 0.0), Vector3(0.0, 0.0, 0.32)], "smart_drill": DRILL, "plc_drill": DRILL, "multi_drill": DRILL, "cnc_rig": [Vector3(-1.38, 1.30, 0.5), Vector3(0.0, 0.0, 0.32)], "extraction_station": [Vector3(-2.38, 1.30, 0.0), Vector3(0.0, 0.0, 0.32)],
	"hydraulic_unit": STRIP3, "air_compressor": STRIP3, "oil_valve": STRIP2, "oil_cooler": STRIP2, "hydraulic_press": STRIP2, "hydraulic_lift": STRIP2, "hydraulic_clamp": STRIP2,
	"pressure_transmitter": STRIP2, "flow_transmitter": STRIP2, "air_valve": STRIP2, "air_pusher": STRIP2, "air_gate": STRIP2, "air_gripper": STRIP2, "air_clamp": STRIP2,
	"cnc_lathe": [Vector3(-0.36, 1.80, 0.0), Vector3(0.0, 0.0, 0.32)], "cnc_mill": [Vector3(-0.36, 1.80, 0.0), Vector3(0.0, 0.0, 0.32)], "polymer_printer": [Vector3(-0.36, 1.50, 0.0), Vector3(0.0, 0.0, 0.32)],
	"measuring_station": [Vector3(-0.36, 1.40, -0.10), Vector3(0.0, 0.0, 0.13)], "machine_stand": [Vector3(-0.42, 1.53, 0.0), Vector3(0.0, 0.0, 0.32)],
	"electronics_workbench": [Vector3(0.30, 0.885, -0.12), Vector3(0.42, 0.0, 0.0)], "motor_drive": [Vector3(0.0, 1.04, 0.0), Vector3(0.0, 0.0, 0.20)],
	"computer": [Vector3(1.10, 1.32, -0.24), Vector3(0.0, 0.0, 0.07)], "monitoring_station": [Vector3(1.20, 1.72, -0.30), Vector3(0.0, 0.0, 0.07)], "data_hub": [Vector3(0.0, 1.13, 0.0), Vector3(0.0, 0.0, 0.07)],
	"design_desk": [Vector3(1.12, 1.27, -0.20), Vector3(0.0, 0.0, 0.07)], "control_rack": [Vector3(0.0, 1.52, 0.0), Vector3(0.0, 0.0, 0.21)],
	"machine_interface": [Vector3(0.0, 1.04, 0.0), Vector3(0.0, 0.0, 0.14)], "item_reader": [Vector3(0.0, 1.04, 0.0), Vector3(0.0, 0.0, 0.14)], "governor_drive": [Vector3(0.0, 1.04, 0.0), Vector3(0.0, 0.0, 0.14)],
	"route_gate": [Vector3(-0.24, 1.01, 0.0), Vector3(0.0, 0.0, 0.12)], "operator_panel": [Vector3(-0.08, 1.25, 0.0), Vector3(0.0, 0.0, 0.18)],
	"hmi_panel": [Vector3(-0.10, 1.48, 0.0), Vector3(0.0, 0.0, 0.15)], "zone_marker": [Vector3(-0.07, 0.95, 0.0), Vector3(0.0, 0.0, 0.06)],
	"linear_axis": [Vector3(-0.20, 1.02, -0.38), Vector3(0.15, 0.0, 0.0)], "stepper_axis": [Vector3(-0.20, 1.02, -0.38), Vector3(0.15, 0.0, 0.0)], "indexing_table": [Vector3(1.32, 1.02, -0.30), Vector3(0.0, 0.0, 0.12)],
	"cartesian_robot": ROBOT, "scara_robot": ROBOT, "palletizer_robot": ROBOT, "sixaxis_robot": ROBOT, "gantry_robot": ROBOT, "inspection_robot": ROBOT,
	"bus_node": [Vector3(0.02, 1.28, 0.0), Vector3(0.0, 0.0, 0.22)], "agv_control": [Vector3(0.02, 1.26, 0.06), Vector3(0.0, 0.0, 0.135)], "freight_port": [Vector3(0.02, 1.28, 0.06), Vector3(0.0, 0.0, 0.07)],
	"agv_charger": [Vector3(-0.10, 1.13, 0.0), Vector3(0.0, 0.0, 0.07)], "stacker_crane": [Vector3(-0.24, 1.24, 0.34), Vector3(0.12, 0.0, 0.0)], "control_station": [Vector3(-0.18, 1.49, 0.06), Vector3(0.0, 0.0, 0.18)], "wall_display": [Vector3(-0.10, 2.36, 0.10), Vector3(0.0, 0.0, 0.18)],
	"signal_tower": [Vector3(0.05, 1.11, 0.0), Vector3(0.0, 0.0, 0.05)], "signal_terminal": [Vector3(0.0, 0.91, 0.0), Vector3(0.0, 0.0, 0.22)]}


static func hook(kind: String, way: int) -> Vector3:
	if BuildingDB.INFO[kind].has("reads"):
		return Vector3(-0.06, 0.91, 0.0)
	var row: Array = POSTS.get(kind, [Vector3(0.0, 1.37, 0.0), Vector3(0.0, 0.0, 0.26)])
	var n: int = maxi((EraThree.el_of(kind).get("posts", []) as Array).size() / 2, 2)
	return row[0] + row[1] * (2.0 * mini(way, n - 1) / (n - 1) - 1.0)


## Lamp or screen of an electronic machine.
static func lit(plant: PlantSim, cell: Vector2i, b: Dictionary) -> bool:
	var run: Object = plant.boards.runs.get(cell)
	if BuildingDB.INFO[b["kind"]].has("gadget"):
		return ElGadgets.supplied(plant.current.by_cell.get(cell))
	if BuildingDB.INFO[b["kind"]].has("reads"):
		var p: CircuitNet.Part = plant.current.by_cell.get(cell)
		return p != null and absf(p.volts) >= ElSensors.LEAST_V
	if b["kind"] == "electronics_workbench":
		return ElHouse.lab_of(b)["on"] and float(b.get("heat", 0.0)) > 1.0
	if run is ElComputer or run is ElStation:
		return run.on
	return run.fed() if run != null else float(b.get("heat", 0.0)) > 1.0
