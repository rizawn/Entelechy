class_name Trains
extends RefCounted
## What moves on the rails, ten times a second. A train is a list of cars, the first one in front; every
## car has its own place on the track (Rails) and looks to the front. Force, speed and heat of the brakes
## come from the native core (genesis/train.h), the pull of a locomotive from its motor in the circuit.

const STEP: float = PlantSim.STEP
const GEAR: float = 21.0 # motor rad/s for each m/s: rated speed is 3 m/s, and it climbs a step of the ground
const ROLL: float = 0.06 # N per kg of rolling resistance
const BRAKE: float = 1.8 # N per kg: holds a train on a step of the ground
const PIECE: float = 5.0 # kg of one piece of cargo
const OHMS: Array[float] = [0.0, 45.0, 20.0, 8.0, 0.05] # resistor in front of the motor at each notch of the controller
const NOTCHES: int = 4
const FAST: float = 3.0 # m/s an automatic train runs at
const LOOK: float = 28.0 # and how far it looks ahead
const HAUL: float = 20.0 # metres that make a delivery

var plant: PlantSim = null
var session: GameSession = null
var rails: Rails = Rails.new()
var steps: int = 0
var ports: Dictionary = {} # platform -> PortUnit beside it
var said: Dictionary = {} # train -> why it stands, for texts

var _parts: Dictionary = {} # car -> its motor, found by the car's place in the list


func _init(p: PlantSim) -> void:
	plant = p
	session = p.session
	rails.session = session
	rails.height = func(c: Vector2i) -> float: return p.sim.build.base_y(c)
	if p.sim.build.chunks != null:
		p.sim.build.chunks.reshaped.connect(func(_c: Vector2i) -> void: rails._heights.clear())


func refresh() -> void:
	rails.refresh()
	for t: Dictionary in session.trains:
		for car: Dictionary in t["cars"]:
			car.erase("swapped")


## Puts the motors of all locomotives into the circuit, and joins the feeders of one track by its rails.
func wire(net: CircuitNet) -> void:
	_parts.clear()
	var n: int = 0
	for t: Dictionary in session.trains:
		for car: Dictionary in t["cars"]:
			if Rails.CARS[car["kind"]].has("el"):
				_parts[_key(car)] = net.add_rolling(n, car["kind"], car)
				n += 1
	for list: Array in rails.feeders.values():
		var on: Array = list.filter(func(c: Vector2i) -> bool: return net.by_cell.has(c))
		for i in range(1, on.size()):
			net.join(net.by_cell[on[0]], 1, net.by_cell[on[i]], 1)


## A Dictionary as a key would be compared by its contents; the place list belongs to one car only.
static func _key(car: Dictionary) -> int:
	return car["id"]


func part_of(car: Dictionary) -> CircuitNet.Part:
	return _parts.get(_key(car))


static func mass_of(car: Dictionary) -> float:
	return float(Rails.CARS[car["kind"]]["mass"]) + load_of(car) * PIECE


static func load_of(car: Dictionary) -> int:
	var n: int = 0
	for id: String in car.get("items", {}):
		n += int(car["items"][id])
	return n


static func length_of(car: Dictionary) -> float:
	return Rails.CARS[car["kind"]]["length"]


static func pulls(t: Dictionary) -> bool:
	return (t["cars"] as Array).any(func(c: Dictionary) -> bool: return Rails.CARS[c["kind"]].has("el"))


# ---------------------------------------------------------------- one step

func step() -> void:
	steps += 1
	for t: Dictionary in (session.trains as Array).duplicate():
		if session.trains.any(func(u: Dictionary) -> bool: return is_same(u, t)): # else another has just taken it along
			_run(t)


func _run(t: Dictionary) -> void:
	var v: float = t["v"]
	if v == 0.0 and not t["auto"] and int(t["notch"]) == 0 and t["brake"]:
		_serve(t)
		_touch(t)
		return
	var by: int = int(t["rev"]) if absf(v) < 0.01 else int(signf(v))
	var view: Dictionary = _look(t, by)
	if t["auto"]:
		_plan(t, view)
	_touch(t)
	var mass: float = 0.0
	var grade: float = 0.0
	var push: float = 0.0
	var fall: float = 0.0
	var pull: Array = []
	for car: Dictionary in t["cars"]:
		var m: float = mass_of(car)
		mass += m
		grade -= m * 9.81 * rails.slope(car["at"])
		var p: CircuitNet.Part = part_of(car)
		if p != null:
			p.omega = v * int(t["rev"]) * GEAR
			var one: Vector2 = Vector2(p.line.x * GEAR * int(t["rev"]), p.line.y * GEAR * GEAR) if int(t["notch"]) > 0 else Vector2.ZERO # else its circuit is open
			pull.append([p, one])
			push += one.x
			fall += one.y
	var r: PackedFloat64Array = SimBridge.plant_step(6, PackedFloat64Array([mass, v, push, fall, grade, mass * (ROLL + (BRAKE if t["brake"] else 0.0))]), PackedFloat64Array([STEP]))
	if r.size() != 5:
		AppLog.error("plant", "the core refused a train")
		t["v"] = 0.0
		return
	for x: Array in pull:
		plant.current.settle_part(x[0], (x[1].x - x[1].y * r[1]) * r[2])
	plant.count("train_heat", r[4])
	t["v"] = r[0]
	var ds: float = r[2]
	if ds == 0.0:
		_serve(t)
		return
	session.dirty = true
	if signf(ds) != by:
		view = _look(t, int(signf(ds)))
	var room: float = minf(view["end"], view["train"]) - float(view["front"])
	if absf(ds) >= room: # buffers
		ds = maxf(room, 0.0) * signf(ds)
		plant.count("train_heat", 0.5 * mass * float(t["v"]) * float(t["v"]))
		t["v"] = 0.0
	for car: Dictionary in t["cars"]:
		rails.walk(car["at"], ds)
	if t["v"] == 0.0 and view["train"] < view["end"] and absf(r[2]) >= room and not t["auto"]:
		_couple(t, view["other"], view["seg"], by)


## What lies ahead, measured from the middle of the last car: {front: of the train itself, cars: [metres of each],
## end, train, other, seg, stops: [[metres, station]], signal, stop: signal}.
func _look(t: Dictionary, by: int) -> Dictionary:
	var cars: Array = t["cars"].duplicate()
	if by > 0:
		cars.reverse()
	var at: Array = [0.0]
	for i in range(1, cars.size()):
		at.append(float(at[-1]) + (length_of(cars[i - 1]) + length_of(cars[i])) * 0.5)
	var front: float = float(at[-1]) + length_of(cars[-1]) * 0.5
	var way: Dictionary = rails.path(cars[0]["at"], by, front + LOOK)
	var out: Dictionary = {"front": front, "at": at, "cars": cars, "end": way["end"], "train": INF, "signal": INF, "stops": []}
	var others: Dictionary = {} # piece -> [[train, car]]
	if session.trains.size() > 1:
		for u: Dictionary in session.trains:
			if not is_same(u, t):
				for car: Dictionary in u["cars"]:
					(others.get_or_add(car["at"][0], []) as Array).append([u, car])
	for seg: Array in way["segs"]:
		for x: Array in others.get(seg[0], []):
			var where: Array = x[1]["at"]
			var d: float = float(seg[4]) + (float(where[2]) - float(seg[2])) * int(seg[3])
			if int(where[1]) == int(seg[1]) and d > float(at[-1]) and d - length_of(x[1]) * 0.5 < float(out["train"]):
				out["train"] = d - length_of(x[1]) * 0.5
				out["other"] = x[0]
				out["seg"] = int(seg[3]) * int(where[3])
		var half: float = float(seg[4]) + (rails.length(seg) * 0.5 - float(seg[2])) * int(seg[3])
		if t["auto"] and half >= -0.3:
			for x: Array in rails.stations:
				if x[1] == seg[0]:
					(out["stops"] as Array).append([half, x[0]])
			for c: Vector2i in rails.signals.get(seg[0], []):
				if half > front and half < float(out["signal"]) and _faces(c, seg) and not Circuits.runs(session.buildings[c]):
					out["signal"] = half
	return out


## A signal speaks to trains that have it on their right.
func _faces(c: Vector2i, seg: Array) -> bool:
	var half: float = rails.length(seg) * 0.5
	var a: Vector3 = rails.point([seg[0], seg[1], half, 1])
	var b: Vector3 = rails.point([seg[0], seg[1], half + 0.1 * int(seg[3]), 1])
	var way: Vector2i = BuildingDB.dir_of(int(session.buildings[c]["rot"]) + 1)
	return Vector2(b.x - a.x, b.z - a.z).normalized().dot(Vector2(way)) > 0.5


## The driver of an automatic train: runs from station to station, turns back at the end of the track or the wire, and
## stops for signals and for whatever stands in front of it.
func _plan(t: Dictionary, view: Dictionary) -> void:
	var speed: float = absf(float(t["v"]))
	t["wait"] = maxf(float(t.get("wait", 0.0)) - STEP, 0.0)
	var front: float = view["front"]
	var goal: Array = [minf(float(view["end"]) - front - 0.6, _wire_left(t, int(t["rev"]) if speed < 0.01 else int(signf(t["v"])))), "end", ""]
	if float(view["train"]) - front - 1.5 < float(goal[0]):
		goal = [float(view["train"]) - front - 1.5, "train", "WAITING: another train stands ahead"]
	if float(view["signal"]) - front - 1.0 < float(goal[0]):
		goal = [float(view["signal"]) - front - 1.0, "signal", "WAITING: the signal is at danger, it has no current"]
	for i in view["cars"].size():
		var car: Dictionary = view["cars"][i]
		if car["kind"] == "ore_wagon":
			for x: Array in view["stops"]:
				var d: float = float(x[0]) - float(view["at"][i])
				if d > -0.3 and d < float(goal[0]) and car.get("last") != x[1] and _wants(car, x[1]):
					goal = [maxf(d, 0.0), "station", ""]
	if float(t["wait"]) > 0.0:
		_drive(t, 0, true)
		return
	if speed < 0.05 and _held(t):
		_drive(t, 0, true)
		said[_key(t["cars"][0])] = "HELD at the platform by its controller"
		return
	if speed < 0.05 and float(goal[0]) < 0.15:
		_drive(t, 0, true)
		said[_key(t["cars"][0])] = goal[2]
		if goal[1] == "end":
			t["rev"] = -int(t["rev"])
			t["wait"] = 2.0
			for car: Dictionary in t["cars"]:
				car.erase("last")
		return
	said.erase(_key(t["cars"][0]))
	var may: float = minf(FAST, sqrt(1.2 * maxf(float(goal[0]) - 0.05, 0.0)))
	if speed > may + 0.15 or float(goal[0]) < 0.08:
		_drive(t, 0, true)
	elif speed < may - 0.4 or speed < 0.25:
		t["wait_notch"] = float(t.get("wait_notch", 0.0)) + STEP
		var up: bool = float(t["wait_notch"]) > 1.5 and speed > 0.3 and may > 2.0
		_drive(t, mini(maxi(int(t["notch"]), 1) + int(up), NOTCHES), false)
		if up:
			t["wait_notch"] = 0.0
	else:
		_drive(t, 0, false)


## Metres until a locomotive would leave the contact wire for good.
func _wire_left(t: Dictionary, by: int) -> float:
	var left: float = INF
	for car: Dictionary in t["cars"]:
		if part_of(car) != null and car.get("under", false):
			for d: float in [8.0, 5.0, 3.0, 2.0, 1.2, 0.7, 0.4, 0.2, 0.0]:
				if not rails.wire_over(rails.point(rails.ahead(car["at"], d * by)["at"])).is_empty():
					left = minf(left, INF if d == 8.0 else d)
					break
	return left


static func _drive(t: Dictionary, notch: int, brake: bool) -> void:
	t["notch"] = notch
	t["brake"] = brake


## What the collectors and wheels of the locomotives touch now.
func _touch(t: Dictionary) -> void:
	var net: Circuits = plant.current
	for car: Dictionary in t["cars"]:
		var p: CircuitNet.Part = part_of(car)
		if p == null:
			continue
		if p.volts < -50.0:
			car["swapped"] = true
		var masts: Array = rails.wire_over(rails.point(car["at"]))
		car["under"] = not masts.is_empty()
		var works: bool = int(t["notch"]) > 0 and not car.has("swapped")
		var mast: CircuitNet.Part = net.by_cell.get(masts[0]) if works and not masts.is_empty() else null
		net.touch(p, 0, mast, 0, maxf(OHMS[t["notch"]], 0.05))
		var list: Array = rails.feeders.get(rails.group.get(car["at"][0], -1), [])
		car["bonded"] = not list.is_empty()
		net.touch(p, 1, net.by_cell.get(list[0]) if works and not list.is_empty() else null, 1, 0.02)


# ---------------------------------------------------------------- cargo

## Wagons that stand at a platform.
func wagons_at(station: Vector2i) -> Array:
	var out: Array = []
	for t: Dictionary in session.trains:
		if absf(float(t["v"])) < 0.05:
			for car: Dictionary in t["cars"]:
				if Rails.CARS[car["kind"]].has("holds") and rails.stations.any(func(x: Array) -> bool: return x[0] == station and rails.point(rails.middle(x[1])).distance_to(rails.point(car["at"])) <= 0.6):
					out.append(car)
	return out


func _held(t: Dictionary) -> bool:
	return ports.keys().any(func(c: Vector2i) -> bool: return ports[c].wants() == "hold" and wagons_at(c).any(func(car: Dictionary) -> bool: return t["cars"].any(func(x: Dictionary) -> bool: return is_same(x, car))))


## Whether a wagon has something to do at a station.
func _wants(car: Dictionary, station: Vector2i) -> bool:
	return load_of(car) > 0 if int(session.buildings[station].get("set", 0)) == 1 else load_of(car) < int(Rails.CARS[car["kind"]]["holds"])


## Wagons that stand at a station exchange a piece with it. An automatic train goes on when a wagon is full or
## empty, or when nothing has come for five seconds and it does not go away empty.
func _serve(t: Dictionary) -> void:
	for car: Dictionary in t["cars"]:
		var info: Dictionary = Rails.CARS[car["kind"]]
		if not info.has("holds"):
			continue
		var at: Vector3 = rails.point(car["at"])
		car.erase("pours")
		if info.has("pours") and absf(float(t["v"])) < 0.05:
			var key: Variant = plant.pouring.let_run(int(car["id"]), car.get("items", {}), at, info["pours"][0], info["pours"][1], STEP)
			if key != null:
				car["pours"] = key
				t["idle"] = 0.0
		for x: Array in rails.stations:
			if rails.point(rails.middle(x[1])).distance_to(at) > 0.6:
				continue
			var gives: bool = int(session.buildings[x[0]].get("set", 0)) == 0
			var moved: bool = _load(car, x[0]) if gives else _unload(t, car, x[0])
			t["idle"] = 0.0 if moved else minf(float(t.get("idle", 0.0)) + STEP, 60.0)
			var word: String = ports[x[0]].wants() if ports.has(x[0]) else ""
			if word == "hold":
				t["idle"] = 0.0
				continue
			if word == "go":
				car["last"] = x[0]
				t["idle"] = 0.0
				continue
			if not _wants(car, x[0]) or (gives and float(t["idle"]) >= 5.0 and t["cars"].any(func(c: Dictionary) -> bool: return load_of(c) > 0)):
				for c: Dictionary in t["cars"]: # the other wagons may stop here still, but no other station is done yet
					if c.get("last") != x[0]:
						c.erase("last")
				car["last"] = x[0]
				t["idle"] = 0.0


func _load(car: Dictionary, station: Vector2i) -> bool:
	var store: Dictionary = Logistics.crate_items(session.buildings[station])
	if store.is_empty() or load_of(car) >= int(Rails.CARS[car["kind"]]["holds"]):
		return false
	var ids: Array = store.keys().filter(func(id: String) -> bool: return Rails.CARS[car["kind"]].get("only", id) == id)
	if ids.is_empty():
		return false
	ids.sort()
	Processing._change(store, ids[0], -1)
	Processing._change(car.get_or_add("items", {}), ids[0], 1)
	car["from"] = station
	session.dirty = true
	return true


func _unload(t: Dictionary, car: Dictionary, station: Vector2i) -> bool:
	var b: Dictionary = session.buildings[station]
	if load_of(car) == 0 or Logistics.crate_total(b) >= int(BuildingDB.CRATES[b["kind"]]):
		return false
	var ids: Array = (car["items"] as Dictionary).keys()
	ids.sort()
	Processing._change(car["items"], ids[0], -1)
	Processing._change(Logistics.crate_items(b), ids[0], 1)
	if car.has("from") and Vector2(car["from"]).distance_to(Vector2(station)) >= HAUL and pulls(t):
		session.count_stat("hauled", 1)
	session.dirty = true
	return true


# ---------------------------------------------------------------- for texts and pictures

## Where a car stands, on its two axles.
func pose(car: Dictionary) -> Transform3D:
	var half: float = Rails.CARS[car["kind"]]["axle"]
	var a: Vector3 = rails.point(rails.ahead(car["at"], half)["at"])
	var b: Vector3 = rails.point(rails.ahead(car["at"], -half)["at"])
	var x: Vector3 = (a - b).normalized()
	var z: Vector3 = x.cross(Vector3.UP).normalized()
	return Transform3D(Basis(x, z.cross(x), z), (a + b) * 0.5)


## One line: what a train does, or why it does not run.
func state(t: Dictionary, car: Dictionary) -> String:
	if car.get("tripped", false):
		return "BURNT: the motor got too hot, it takes one coil to mend it"
	if car.get("swapped", false):
		return "BLOCKED: plus and minus are changed over at the substation"
	for c: Dictionary in t["cars"]:
		if said.get(_key(c), "") != "":
			return said[_key(c)]
	if car.has("pours") and session.sites.has(car["pours"]):
		return "POURING: %d of %d in the formwork" % [session.sites[car["pours"]]["poured"], Concrete.wet_needed(session.sites[car["pours"]])]
	if absf(float(t["v"])) > 0.05:
		return "RUNNING by itself" if t["auto"] else "RUNNING"
	if int(t["notch"]) == 0 or t["brake"]:
		return "WAITING" if t["auto"] else "STANDING"
	var steep: bool = t["cars"].any(func(c: Dictionary) -> bool: return absf(rails.slope(c["at"])) > 0.13) # two steps of the ground in a row
	for c: Dictionary in t["cars"]:
		var p: CircuitNet.Part = part_of(c)
		if p != null:
			return "WAITING FOR POWER: no wire above it" if not c.get("under", false) else "WAITING FOR POWER: the rails have no feeder" if not c.get("bonded", false) \
				else "WAITING FOR POWER: the wire is dead" if absf(p.volts) < 20.0 else "TOO STEEP: level the ground under the track" if steep else "TOO HEAVY: it does not get going"
	return "STANDING"


# ---------------------------------------------------------------- putting together

## Why a car cannot stand on this piece, "" when it can.
func put_problem(kind: String, piece: Vector2i) -> String:
	plant.sim.refresh()
	var half: float = float(Rails.CARS[kind]["length"]) * 0.5
	var at: Array = rails.middle(piece)
	for by: float in [half, -half]:
		if rails.ahead(at, by)["left"] > 0.0:
			return "the track is too short here"
	for t: Dictionary in session.trains:
		for car: Dictionary in t["cars"]:
			if rails.point(car["at"]).distance_to(rails.point(at)) < half + length_of(car) * 0.5:
				return "another car stands there"
	return ""


func put(kind: String, piece: Vector2i) -> Dictionary:
	var id: int = 1
	for t: Dictionary in session.trains:
		for car: Dictionary in t["cars"]:
			id = maxi(id, int(car["id"]) + 1)
	var t: Dictionary = new_train([{"kind": kind, "id": id, "at": rails.middle(piece)}])
	session.trains.append(t)
	session.dirty = true
	plant.sim.mark_dirty()
	return t


static func new_train(cars: Array) -> Dictionary:
	return {"cars": cars, "v": 0.0, "rev": 1, "notch": 0, "brake": true, "auto": false}


func train_of(id: int) -> Dictionary:
	for t: Dictionary in session.trains:
		for car: Dictionary in t["cars"]:
			if int(car["id"]) == id:
				return t
	return {}


func car_of(id: int) -> Dictionary:
	for car: Dictionary in train_of(id).get("cars", []):
		if int(car["id"]) == id:
			return car
	return {}


static func _turn_round(cars: Array) -> Array:
	var out: Array = cars.duplicate()
	out.reverse()
	for car: Dictionary in out:
		car["at"][3] = -int(car["at"][3])
	return out


## Joins the train it has run into. `same`: that one looks the way this one moves.
func _couple(t: Dictionary, u: Dictionary, same: int, by: int) -> void:
	var cars: Array = u["cars"]
	if by > 0:
		t["cars"] = (cars if same > 0 else _turn_round(cars)) + t["cars"]
	else:
		t["cars"] = t["cars"] + (cars if same < 0 else _turn_round(cars))
	_drop(u)
	session.count_stat("coupled", 1)
	plant.sim.mark_dirty()


func _drop(t: Dictionary) -> void:
	for i in session.trains.size():
		if is_same(session.trains[i], t):
			session.trains.remove_at(i)
			return


## Parts a train in front of or behind one of its cars.
func uncouple(id: int) -> bool:
	var t: Dictionary = train_of(id)
	if t.is_empty() or t["cars"].size() < 2 or absf(float(t["v"])) > 0.05:
		return false
	var i: int = 0
	while int(t["cars"][i]["id"]) != id:
		i += 1
	var cut: int = i + 1 if i + 1 < t["cars"].size() else i
	session.trains.append(new_train(t["cars"].slice(cut)))
	t["cars"] = t["cars"].slice(0, cut)
	session.dirty = true
	return true


## Takes a car off the rails; what remains of its train falls into two.
func take(id: int) -> void:
	var t: Dictionary = train_of(id)
	var parts: Array = [[], []]
	var past: int = 0
	for car: Dictionary in t["cars"]:
		if int(car["id"]) == id:
			past = 1
		else:
			parts[past].append(car)
	_drop(t)
	for cars: Array in parts:
		if not cars.is_empty():
			session.trains.append(new_train(cars))
	session.dirty = true
	plant.sim.mark_dirty()


## A push by hand: walking pace, and only a few wagons.
func shove(id: int, from: Vector3) -> String:
	var t: Dictionary = train_of(id)
	if t["cars"].size() > 3 or pulls(t):
		return "Too heavy to push by hand"
	var at: Array = car_of(id)["at"]
	var here: Vector3 = rails.point(at)
	var on: Vector3 = rails.point(rails.ahead(at, 0.2)["at"])
	if on.is_equal_approx(here):
		on = here * 2.0 - rails.point(rails.ahead(at, -0.2)["at"])
	var by: float = 1.0 if (here - from).dot(on - here) >= 0.0 else -1.0
	t["brake"] = false
	t["rev"] = int(by)
	t["v"] = clampf(float(t["v"]) + 0.5 * by, -1.4, 1.4)
	return ""


## Whether a car stands on a piece.
func stands_on(piece: Vector2i) -> bool:
	for t: Dictionary in session.trains:
		for car: Dictionary in t["cars"]:
			var half: float = length_of(car) * 0.5
			for by: float in [-half, -half * 0.5, 0.0, half * 0.5, half]:
				if rails.ahead(car["at"], by)["at"][0] == piece:
					return true
	return false
