class_name PilotCurrent
extends RefCounted
## The pilot current: one 48 V source per group of terminals, cables that count out and back.
## The network itself is solved by the native core. A dynamo and a motor keep a few joules
## between shaft and wire, so what one side gives the other side has really received.

const VOLTS: float = 48.0
const DYNAMO_RPM: float = 120.0
const DYNAMO_W: float = 320.0
const ELECTRIC_EFF: float = 0.75 # each way
const DYNAMO_J: float = 100.0 # what its spinning field holds
const MOTOR_J: float = 30.0
const LAMP_W: float = 20.0
const FUSE_A: float = 7.0
const WIRE_OHM: Dictionary = {"insulated_cable": 0.04, "reinforced_cable": 0.005} # per metre, out and back
const MOTOR_W: float = 60.0

var plant: PlantSim = null
var _wired: Array[Vector2i] = []
var _wires: Array = [] # [from, to, link]


func _init(p: PlantSim) -> void:
	plant = p


func refresh(cells: Array) -> void:
	_wired.clear()
	_wires.clear()
	for c: Vector2i in cells:
		var b: Dictionary = plant.session.buildings[c]
		if BuildingDB.INFO[b["kind"]].has("wire"):
			_wired.append(c)
			for l: Dictionary in b.get("links", []):
				if WIRE_OHM.has(l["item"]):
					_wires.append([c, l["to"], l])


## Watts a dynamo gives at full speed, or a motor takes.
static func watts_of(kind: String) -> float:
	var info: Dictionary = BuildingDB.INFO[kind]
	return float(info.get("dynamo", info.get("motor", MOTOR_W if kind == "small_motor" else DYNAMO_W)))


## Joules a dynamo or motor holds between shaft and wire: as many as a small one for its size.
static func store_of(kind: String) -> float:
	return MOTOR_J * watts_of(kind) / MOTOR_W if BuildingDB.like(kind) == "small_motor" else DYNAMO_J * watts_of(kind) / DYNAMO_W


static func conducts(b: Dictionary) -> bool:
	return not b.get("tripped", false) and (BuildingDB.like(b["kind"]) != "dc_switch" or b.get("on", true))


func step() -> void:
	if _wired.is_empty():
		return
	var t: PackedFloat64Array = PackedFloat64Array()
	var index: Dictionary = {}
	for c: Vector2i in _wired:
		var b: Dictionary = plant.session.buildings[c]
		var store: float = b.get("heat", 0.0)
		var load_s: float = 0.0
		var volts: float = 0.0
		var cap: float = 0.0
		var source: bool = false
		index[c] = index.size()
		var most: float = watts_of(b["kind"])
		match BuildingDB.like(b["kind"]):
			"electric_lamp":
				load_s = LAMP_W / (VOLTS * VOLTS)
			"small_motor":
				var v: float = maxf(float(b.get("volts", 0.0)), 6.0)
				load_s = minf((store_of(b["kind"]) - minf(store, store_of(b["kind"]))) / PlantSim.STEP / (v * v), most / (VOLTS * VOLTS))
			"small_dynamo":
				var speed: float = minf(absf(plant.sim.rpm_of(c)) / DYNAMO_RPM, 1.0)
				source = speed > 0.05 or store > 0.0
				volts = VOLTS * speed
				cap = minf(most * speed, store / PlantSim.STEP)
			"steam_converter":
				source = true
				volts = VOLTS * minf(PlantSim.pressure(b) / 0.25, 1.0)
				cap = minf(DYNAMO_W, float(b.get("steam", 0.0)) * PlantSim.STEAM_EFF * ELECTRIC_EFF / PlantSim.STEP)
		t.append_array([load_s, volts, cap, float(source)])
	var w: PackedFloat64Array = PackedFloat64Array()
	var live: Array = []
	for x: Array in _wires:
		if conducts(plant.session.buildings[x[0]]) and conducts(plant.session.buildings[x[1]]):
			live.append(x)
			w.append_array([index[x[0]], index[x[1]], WIRE_OHM[x[2]["item"]] * int(x[2]["n"])])
		else:
			x[2]["amps"] = 0.0
	var r: PackedFloat64Array = SimBridge.plant_step(3, t, w)
	if r.size() != t.size() + live.size():
		AppLog.error("plant", "the core refused a current step")
		return
	var amps: Dictionary = {}
	for i in live.size():
		var a: float = absf(r[t.size() + i])
		live[i][2]["amps"] = a
		plant.count("wire_loss", a * a * w[i * 3 + 2] * PlantSim.STEP)
		for end in 2:
			amps[live[i][end]] = float(amps.get(live[i][end], 0.0)) + a * 0.5
	var islands: Dictionary = _islands(live)
	for c: Vector2i in _wired:
		var i: int = int(index[c]) * 4
		var b: Dictionary = plant.session.buildings[c]
		var used: float = t[i] * r[i] * r[i]
		b["volts"] = r[i]
		plant.seen[c] = {"amps": amps.get(c, 0.0), "wanted": r[i + 1], "given": r[i + 2], "cap": t[i + 2], "used": used, "fault": int(r[i + 3]), "island": islands.get(c, c)}
		match BuildingDB.like(b["kind"]):
			"small_motor":
				b["heat"] = float(b.get("heat", 0.0)) + used * PlantSim.STEP
				plant.count("current_used", used * PlantSim.STEP)
			"electric_lamp":
				plant.count("current_used", used * PlantSim.STEP)
			"small_dynamo":
				b["heat"] = maxf(float(b.get("heat", 0.0)) - r[i + 2] * PlantSim.STEP, 0.0)
				plant.count("current_made", r[i + 2] * PlantSim.STEP)
				var omega: float = absf(plant.sim.rpm_of(c)) * TAU / 60.0
				var ask: float = clampf(r[i + 2] + (store_of(b["kind"]) - float(b["heat"])) / 0.5, 0.0, (watts_of(b["kind"]) + 10.0) * minf(omega * 60.0 / TAU / DYNAMO_RPM, 1.0))
				plant.loads[c] = ask / ELECTRIC_EFF / omega if omega > 0.5 else 0.0
			"steam_converter":
				plant.use_steam(b, r[i + 2] * PlantSim.STEP / (PlantSim.STEAM_EFF * ELECTRIC_EFF))
				plant.count("current_made", r[i + 2] * PlantSim.STEP)
			"fuse_module":
				var limit: float = BuildingDB.INFO[b["kind"]].get("amps", FUSE_A)
				if float(amps.get(c, 0.0)) > limit:
					b["tripped"] = true
					plant.sim.told.emit("%s has opened: more than %.0f A passed" % [BuildingDB.display_name(b["kind"]), limit], 2)


## Terminal -> the lowest cell it is joined to by live cable.
func _islands(live: Array) -> Dictionary:
	var of: Dictionary = {}
	for x: Array in live:
		var a: Vector2i = _top(of, x[0])
		var b: Vector2i = _top(of, x[1])
		if a != b:
			of[maxi_cell(a, b)] = a if b == maxi_cell(a, b) else b
	var out: Dictionary = {}
	for c: Vector2i in _wired:
		out[c] = _top(of, c)
	return out


static func maxi_cell(a: Vector2i, b: Vector2i) -> Vector2i:
	return b if a < b else a


static func _top(of: Dictionary, c: Vector2i) -> Vector2i:
	while of.has(c):
		c = of[c]
	return c


## {cap, wanted, given, used, loss, faults} of everything joined to this terminal.
func island(cell: Vector2i) -> Dictionary:
	var out: Dictionary = {"cap": 0.0, "wanted": 0.0, "given": 0.0, "used": 0.0, "fault": 0, "source": ""}
	var id: Variant = plant.seen.get(cell, {}).get("island")
	for c: Vector2i in _wired:
		var s: Dictionary = plant.seen.get(c, {})
		if id != null and s.get("island") == id:
			for k: String in ["cap", "wanted", "given", "used"]:
				out[k] += float(s[k])
			out["fault"] = mini(out["fault"], int(s["fault"]))
			var kind: String = plant.session.buildings[c]["kind"]
			if BuildingDB.like(kind) in ["small_dynamo", "steam_converter"]:
				out["source"] = kind
				out["cap"] += (watts_of(kind) * minf(absf(plant.sim.rpm_of(c)) / DYNAMO_RPM, 1.0) if kind != "steam_converter" else DYNAMO_W * minf(PlantSim.pressure(plant.session.buildings[c]) / 0.25, 1.0)) - float(s["cap"])
	return out
