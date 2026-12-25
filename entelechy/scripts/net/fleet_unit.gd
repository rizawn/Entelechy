class_name FleetUnit
extends NetUnit
## The office of guided vehicles. It belongs to the lanes it stands beside and to every vehicle on them. FleetCore
## moves them, this one knows the lanes, the stops and what stands beside them.
##
## session.vehicles: [{n: its number, and what FleetCore.fresh() has}, ...];  a stop has stop: its number

const LANES: PackedStringArray = ["agv_lane", "agv_stop"]
const CHARGES: float = 0.85 # of what a charger takes gets into a battery

var lanes: Dictionary = {} # cells
var stops: Dictionary = {} # number -> cell
var other: bool = false # somebody else already has these lanes


func begin() -> void:
	core = FleetCore.new()
	core.host = self


func setup() -> void:
	var s: GameSession = plant.session
	lanes = {}
	stops = {}
	var todo: Array = BuildingDB.DIRS.map(func(d: Vector2i) -> Vector2i: return cell + d).filter(_is_lane)
	for c: Vector2i in todo:
		lanes[c] = true
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d: Vector2i in BuildingDB.DIRS:
			if not lanes.has(c + d) and _is_lane(c + d):
				lanes[c + d] = true
				todo.append(c + d)
	other = s.buildings.keys().any(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "agv_control" and c < cell and BuildingDB.DIRS.any(func(d: Vector2i) -> bool: return lanes.has(c + d)))
	var order: Array = lanes.keys().filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "agv_stop")
	order.sort()
	for fresh: bool in [false, true]:
		for c: Vector2i in order:
			if (int(s.buildings[c].get("stop", 0)) == 0) == fresh:
				if fresh:
					var n: int = 1
					while stops.has(n):
						n += 1
					s.buildings[c]["stop"] = n
				stops.get_or_add(int(s.buildings[c]["stop"]), c)
	core.all = []
	for v: Dictionary in s.vehicles if not other else []:
		if lanes.has(v["cell"]):
			while core.all.size() < int(v["n"]):
				core.all.append({})
			core.all[int(v["n"]) - 1] = v
			if v["phase"] == 0:
				v["stop"] = int(s.buildings[v["cell"]].get("stop", 0)) if s.buildings[v["cell"]]["kind"] == "agv_stop" else 0


func _is_lane(c: Vector2i) -> bool:
	return LANES.has(plant.session.buildings.get(c, {}).get("kind", ""))


func step(_dt: float) -> void:
	if not on() or other:
		return
	var was: float = 0.0
	var is_: float = 0.0
	for v: Dictionary in core.all:
		was += float(v.get("m", 0.0))
	core.step()
	for v: Dictionary in core.all:
		is_ += float(v.get("m", 0.0))
	if is_ > was:
		plant.session.dirty = true
		plant.session.count_stat("vehicle_metres_10", roundi((is_ - was) * 10.0))


# ---------------------------------------------------------------- what FleetCore asks

## The shortest way over lanes that passes no other stop.
func way(v: Dictionary, to: int) -> Array:
	var goal: Variant = stops.get(to)
	if goal == null:
		return []
	var from: Dictionary = {v["cell"]: null}
	var todo: Array = [v["cell"]]
	while not todo.is_empty() and not from.has(goal):
		var c: Vector2i = todo.pop_front()
		if c != v["cell"] and plant.session.buildings[c]["kind"] == "agv_stop":
			continue
		for d: Vector2i in BuildingDB.DIRS:
			if lanes.has(c + d) and not from.has(c + d):
				from[c + d] = c
				todo.append(c + d)
	var out: Array = []
	var c: Variant = goal if from.has(goal) else null
	while c != null and c != v["cell"]:
		out.push_front(c)
		c = from[c]
	return out


func open(c: Vector2i) -> bool:
	return lanes.has(c)


func _beside(stop: int) -> Array:
	return BuildingDB.DIRS.map(func(d: Vector2i) -> Vector2i: return stops[stop] + d).filter(func(c: Vector2i) -> bool: return not lanes.has(c)) if stops.has(stop) else []


func take(stop: int, code: int) -> String:
	for c: Vector2i in _beside(stop):
		var store: Variant = plant.sim.logistics.store_of(c)
		if store == null:
			continue
		var ids: Array = (store as Dictionary).keys()
		ids.sort()
		for id: String in ids:
			if code == 0 or PlcText.code_of(id) == code:
				Processing._change(store, id, -1)
				return id
	return ""


func give(stop: int, id: String) -> bool:
	for c: Vector2i in _beside(stop):
		if plant.sim.logistics.give(c, id, stops[stop]):
			plant.session.count_stat("vehicle_moved", 1)
			return true
	return false


func charge(stop: int, kj: float) -> float:
	for c: Vector2i in _beside(stop):
		var x: Dictionary = plant.session.buildings.get(c, {})
		if x.get("kind", "") == "agv_charger":
			var got: float = minf(kj, float(x.get("heat", 0.0)) / 1000.0 * CHARGES)
			x["heat"] = float(x.get("heat", 0.0)) - got / CHARGES * 1000.0
			x["gives"] = got > 0.0
			return got
	return 0.0


func state() -> String:
	if not on():
		return "WAITING FOR POWER: it wants 230 V"
	if lanes.is_empty():
		return "NO LANES: put it beside a lane or a stop"
	if other:
		return "NOT IN CHARGE: another office already has these lanes"
	return "KEEPS %d stops and %d vehicles" % [stops.size(), core.all.filter(func(v: Dictionary) -> bool: return not v.is_empty()).size()]


# ---------------------------------------------------------------- vehicles in the world

static func at(s: GameSession, c: Vector2i) -> Dictionary:
	for v: Dictionary in s.vehicles:
		if v["cell"] == c or not v["path"].is_empty() and v["path"][0] == c and float(v["x"]) > 0.0:
			return v
	return {}


static func of(s: GameSession, n: int) -> Dictionary:
	for v: Dictionary in s.vehicles:
		if v["n"] == n:
			return v
	return {}


static func put(s: GameSession, c: Vector2i) -> Dictionary:
	var n: int = 1
	while not of(s, n).is_empty():
		n += 1
	var v: Dictionary = FleetCore.fresh(int(s.buildings[c].get("stop", 0)), c)
	v["n"] = n
	v["kj"] = 0.0 # a new battery comes empty, like all of them
	s.vehicles.append(v)
	s.dirty = true
	return v


static func remove(s: GameSession, n: int) -> void:
	s.vehicles = s.vehicles.filter(func(v: Dictionary) -> bool: return v["n"] != n)
	s.dirty = true


static func write(s: GameSession) -> Array:
	return s.vehicles.map(FleetCore.write)


static func read(list: Variant, s: GameSession) -> String:
	if not list is Array or (list as Array).size() > 200:
		return "vehicles is not a valid list"
	for e: Variant in list:
		var v: Dictionary = FleetCore.read(e)
		if v.is_empty() or GameSession._int_in(e.get("n"), 1, 999) == null or not of(s, int(e["n"])).is_empty():
			return "invalid vehicle"
		if not LANES.has(s.buildings.get(v["cell"], {}).get("kind", "")):
			return "a vehicle stands beside its lane"
		v["n"] = int(e["n"])
		s.vehicles.append(v)
	return ""
