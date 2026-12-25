class_name FleetCore
extends RefCounted
## Guided vehicles on their lanes. A lane joins stops, a stop has a number. A vehicle goes from the stop it stands at
## to the next one and no farther: which way leads through more of them is for a program to know. It never enters a
## metre where another vehicle is; it waits, and says so after ten seconds.
##
## Orders to vehicle 1: N_GO1 a stop, N_DO1 what to do there (0 nothing, 1 load, 2 unload), N_TAKE1 which thing
## (0 any), N_MANY1 how many, and a new N_CMD1 begins it. N_DONE1 is the number of the last that is over.
## It tells N_AT1, N_NEXT1, N_BATT1 (0 to 1000), N_LOAD1, N_ITEM1, N_FAULT1, BUSY1. Standing at a charger it charges.
##
## The host knows the works: way(vehicle, stop) -> cells from where it stands to a stop with no other stop
## between, [] for none; open(cell) -> whether there still is a lane;
## take(stop, code) -> an id or "", give(stop, id) -> whether there was room, charge(stop, kj) -> kj it gave.

const HOLDS: int = 40
const FULL: float = 900.0 # kJ in its battery
const PACE: float = 0.1 # metres in a tenth of a second
const FAULTS: PackedStringArray = ["", "no lane leads there without passing another stop", "another vehicle stands in its way", "its battery is empty", "there is nothing to load", "there is no room to unload"]
const WORDS: PackedStringArray = ["N_GO", "N_DO", "N_TAKE", "N_MANY", "N_CMD", "N_DONE", "N_AT", "N_NEXT", "N_BATT", "N_LOAD", "N_ITEM", "N_FAULT", "BUSY"]

var _host: WeakRef = null
var host: Object: # it holds this one, not the other way round
	get:
		return _host.get_ref() if _host != null else null
	set(v):
		_host = weakref(v) if v != null else null
var all: Array = [] # vehicles, number = place in the list + 1


static func fresh(stop: int, cell: Vector2i) -> Dictionary:
	return {"stop": stop, "cell": cell, "path": [], "x": 0.0, "kj": FULL * 0.5, "items": {}, "go": 0, "do": 0, "take": 0, "many": HOLDS, "cmd": 0, "done": 0, "phase": 0, "wait": 0, "fault": 0, "m": 0.0}


static func load_of(v: Dictionary) -> int:
	return CellBench.many(v["items"])


## [vehicle, word] of a name like N_GO2, or [].
func _of(name: String) -> Array:
	for w: String in WORDS:
		if name.begins_with(w) and name.substr(w.length()).is_valid_int():
			var n: int = name.substr(w.length()).to_int()
			return [all[n - 1], w] if n >= 1 and n <= all.size() and not all[n - 1].is_empty() else []
	return []


func tag(name: String) -> Variant:
	if name == "N_VEHICLES":
		return all.size()
	var x: Array = _of(name)
	if x.is_empty():
		return null
	var v: Dictionary = x[0]
	match String(x[1]):
		"N_AT":
			return v["stop"]
		"N_NEXT":
			return v["run"] if v["stop"] == 0 else 0
		"N_BATT":
			return roundi(float(v["kj"]) / FULL * 1000.0)
		"N_LOAD":
			return load_of(v)
		"N_ITEM":
			return PlcText.code_of(v["items"].keys()[0]) if not v["items"].is_empty() else 0
		"BUSY":
			return int(v["phase"] != 0)
	return v[String(x[1]).substr(2).to_lower()]


func put_tag(name: String, n: int) -> bool:
	var x: Array = _of(name)
	if x.is_empty() or not x[1] in ["N_GO", "N_DO", "N_TAKE", "N_MANY", "N_CMD"]:
		return false
	x[0][String(x[1]).substr(2).to_lower()] = clampi(n, 1, HOLDS) if x[1] == "N_MANY" else maxi(n, 0)
	return true


func _taken(cell: Vector2i, by: Dictionary) -> bool:
	return all.any(func(v: Dictionary) -> bool: return not v.is_empty() and not is_same(v, by) and (v["cell"] == cell or not v["path"].is_empty() and v["path"][0] == cell and float(v["x"]) > 0.0))


func _ends(v: Dictionary, fault: int) -> void:
	v["fault"] = fault
	v["done"] = v["running"]
	v["phase"] = 0


func step() -> void:
	for v: Dictionary in all:
		if not v.is_empty():
			_one(v)


func _one(v: Dictionary) -> void:
	if v["stop"] != 0 and v["phase"] == 0 and float(v["kj"]) < FULL:
		v["kj"] = minf(float(v["kj"]) + host.charge(v["stop"], minf(0.6, FULL - float(v["kj"]))), FULL)
	if float(v["kj"]) <= 0.0:
		if v["phase"] != 0:
			v["fault"] = 3
		return
	v["kj"] = maxf(float(v["kj"]) - 0.002, 0.0)
	match int(v["phase"]):
		0:
			if int(v["cmd"]) == 0 or v["cmd"] == v["done"]:
				return
			v["running"] = v["cmd"]
			v["run"] = v["go"] # what changes now belongs to the next order
			v["act"] = [v["do"], v["take"], v["many"]]
			v["fault"] = 0
			v["wait"] = 0
			if v["go"] == v["stop"]:
				v["phase"] = 2
				return
			v["path"] = host.way(v, v["go"])
			if v["path"].is_empty():
				_ends(v, 1)
			else:
				v["phase"] = 1
		1:
			if float(v["x"]) == 0.0 and not host.open(v["path"][0]):
				v["path"] = []
				_ends(v, 1)
				return
			if float(v["x"]) == 0.0 and _taken(v["path"][0], v):
				v["wait"] = int(v["wait"]) + 1
				if v["wait"] > 100:
					v["fault"] = 2
				return
			v["fault"] = 0
			v["wait"] = 0
			v["stop"] = 0
			v["x"] = float(v["x"]) + PACE
			v["m"] = float(v["m"]) + PACE
			v["kj"] = maxf(float(v["kj"]) - PACE * (0.25 + 0.25 * load_of(v) / HOLDS), 0.0)
			if float(v["x"]) >= 0.999:
				v["x"] = 0.0
				v["cell"] = v["path"].pop_front()
				if v["path"].is_empty():
					v["stop"] = v["run"]
					v["phase"] = 2
		2: # four pieces a second
			v["wait"] = int(v["wait"]) + 1
			var act: Array = v["act"]
			if act[0] == 0 or act[0] == 1 and load_of(v) >= int(act[2]) or act[0] == 2 and v["items"].is_empty():
				_ends(v, 0)
			elif int(v["wait"]) % 3 == 0:
				var id: String = host.take(v["stop"], act[1]) if act[0] == 1 else v["items"].keys()[0]
				var ok: bool = id != "" if act[0] == 1 else host.give(v["stop"], id)
				if ok:
					Processing._change(v["items"], id, 1 if act[0] == 1 else -1)
					v["wait"] = 0
				elif v["wait"] >= 50:
					_ends(v, 4 if act[0] == 1 else 5)


func state(v: Dictionary) -> String:
	var n: int = all.find(v) + 1
	var load_: String = ", carries " + ItemDB.cost_text(v["items"]) if not v["items"].is_empty() else ""
	if float(v["kj"]) <= 0.0:
		return "VEHICLE %d: its battery is empty%s" % [n, load_]
	if v["fault"] != 0:
		return "VEHICLE %d: %s%s" % [n, FAULTS[v["fault"]], load_]
	return "VEHICLE %d: %s, battery %d %%%s" % [n, "goes to stop %d" % v["run"] if v["phase"] == 1 else "loads" if v["phase"] == 2 and v["act"][0] == 1 else "unloads" if v["phase"] == 2 else "stands at stop %d" % v["stop"], roundi(float(v["kj"]) / FULL * 100.0), load_]


## Out of a file. {} when it cannot be.
static func read(e: Variant) -> Dictionary:
	if not e is Dictionary or BuildingIo.cell(e.get("cell")) == null or not GameSession._number(e.get("kj"), FULL + 1.0) or not GameSession._number(e.get("x"), 1.0) or not GameSession._number(e.get("m", 0.0), 1.0e9) or not e.get("path") is Array or (e["path"] as Array).size() > 2000:
		return {}
	var v: Dictionary = fresh(0, BuildingIo.cell(e["cell"]))
	for k: String in ["stop", "go", "do", "take", "many", "cmd", "done", "wait", "running", "run", "phase", "fault"]:
		if e.has(k):
			if GameSession._int_in(e[k], 0, PlcText.BIG) == null:
				return {}
			v[k] = int(e[k])
	if v["phase"] > 2 or v["fault"] >= FAULTS.size():
		return {}
	for c: Variant in e["path"]:
		if BuildingIo.cell(c) == null:
			return {}
		v["path"].append(BuildingIo.cell(c))
	if Inventory.validate(e.get("items", {})) != "":
		return {}
	for id: String in e.get("items", {}):
		v["items"][id] = int(e["items"][id])
	if load_of(v) > HOLDS:
		return {}
	v["kj"] = maxf(float(e["kj"]), 0.0)
	v["x"] = float(e["x"])
	v["m"] = float(e.get("m", 0.0))
	if v["phase"] != 0:
		if not e.get("act") is Array or (e["act"] as Array).size() != 3 or not (e["act"] as Array).all(func(x: Variant) -> bool: return GameSession._int_in(x, 0, PlcText.BIG) != null) or not v.has("running") or not v.has("run") or v["phase"] == 1 and v["path"].is_empty():
			return {}
		v["act"] = (e["act"] as Array).map(func(x: Variant) -> int: return int(x))
	return v


static func write(v: Dictionary) -> Dictionary:
	var out: Dictionary = v.duplicate(true)
	out["cell"] = [v["cell"].x, v["cell"].y]
	out["path"] = (v["path"] as Array).map(func(c: Vector2i) -> Array: return [c.x, c.y])
	return out
