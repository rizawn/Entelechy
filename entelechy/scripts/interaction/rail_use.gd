class_name RailUse
extends RefCounted
## What a click does on the railway: put a car on the rails, push it, load it, drive it, part a train.

const HANDFUL: int = 20

var i: Interaction = null
var riding: int = 0 # car the player sits in, 0 for none
var _yaw: float = NAN # which way that car looked


func _init(interaction: Interaction) -> void:
	i = interaction


func _trains() -> Trains:
	return i.sim.plant.trains


# ---------------------------------------------------------------- track

## What a click on a piece of track means, "" when nothing.
func _means(kind: String) -> String:
	if Rails.is_track(kind) and Rails.CARS.has(i.held()):
		return "put"
	return "switch" if kind.begins_with("rail_switch") else ""


func prompt(cell: Vector2i, kind: String) -> String:
	match _means(kind):
		"put":
			return "[LMB] Put the %s on the rails" % ItemDB.item_name(i.held()).to_lower()
		"switch":
			return "[LMB] Set the switch %s" % ("straight on" if i.session.buildings[cell].get("on", false) else "over")
	if kind == "rail_station":
		return "[LMB] Open the platform   [T] %s" % ("make it load wagons" if _unloads(cell) else "make it unload wagons")
	return ""


func operate(cell: Vector2i, kind: String) -> bool:
	match _means(kind):
		"put":
			var id: String = i.held()
			var why: String = _trains().put_problem(id, cell)
			if why != "":
				i._toast("It cannot stand here: %s" % why, 2)
				return true
			_trains().put(id, cell)
			i.plant._spend(id, 1)
			i.session.count_stat("placed:" + id, 1)
			i.acted.emit("place", i.build.model_position(cell))
		"switch":
			if _trains().stands_on(cell):
				i._toast("A car stands on it", 2)
				return true
			i.build.configure(cell, "on", not i.session.buildings[cell].get("on", false))
			i._toast("The switch leads %s" % ("to the side" if i.session.buildings[cell]["on"] else "straight on"), 0)
			i.acted.emit("operate", i.build.model_position(cell))
		_:
			return false
	return true


func _unloads(cell: Vector2i) -> bool:
	return int(i.session.buildings[cell].get("set", 0)) == 1


## The second key on a platform.
func configure(cell: Vector2i) -> bool:
	if i.session.buildings[cell]["kind"] != "rail_station":
		return false
	i.build.configure(cell, "set", 1 - int(i.session.buildings[cell].get("set", 0)))
	i._toast("The platform %s" % ("takes what wagons bring" if _unloads(cell) else "fills wagons"), 0)
	return true


# ---------------------------------------------------------------- cars

## Marks the car a ray meets before `limit`.
func pick(origin: Vector3, dir: Vector3, limit: float) -> bool:
	var best: float = minf(limit, i.rig.reach() + 1.0)
	var found: Dictionary = {}
	for t: Dictionary in i.session.trains:
		for car: Dictionary in t["cars"]:
			var pose: Transform3D = _trains().pose(car)
			if pose.origin.distance_to(origin) > best + 3.0:
				continue
			var back: Transform3D = pose.affine_inverse()
			var long: float = Trains.length_of(car)
			var hit: Variant = AABB(Vector3(-long * 0.5, 0.1, -0.6), Vector3(long, 2.3 if Trains.pulls({"cars": [car]}) else 1.2 if car["kind"] == "ore_wagon" else 1.9, 1.2)).intersects_ray(back * origin, back.basis * dir.normalized())
			if hit != null and (pose * (hit as Vector3)).distance_to(origin) < best:
				best = (pose * (hit as Vector3)).distance_to(origin)
				found = car
	if found.is_empty():
		return false
	i.hover = {"type": "car", "car": int(found["id"])}
	describe(found)
	var t: Dictionary = _trains().train_of(found["id"])
	if found["kind"] == "electric_locomotive":
		i.prompt = "[LMB] %s   [T] %s   [X] take off" % ["Mend the motor" if found.get("tripped", false) else "Drive", "stop the automatic run" if t["auto"] else "let it run by itself"]
	else:
		var load_: String = _cargo(found["kind"])
		i.prompt = "%s%s   [X] take off" % ["[LMB] Load %s" % ItemDB.item_name(load_).to_lower() if load_ != "" else "[LMB] Push", "   [T] uncouple" if t["cars"].size() > 1 else ""]
	return true


## What the player holds that belongs into a wagon.
func _cargo(kind: String) -> String:
	var id: String = i.held()
	return id if Rails.CARS[kind].get("only", id) == id and ItemDB.ITEMS.has(id) and ItemDB.ITEMS[id]["group"] in ["raw", "material", "part"] else ""


func click(id: int) -> void:
	var car: Dictionary = _trains().car_of(id)
	if car.is_empty():
		return
	if car.get("tripped", false):
		if not i.session.is_creative() and i.session.inventory.count("coil") < 1:
			i._toast("It takes one coil to mend the motor", 2)
			return
		i.plant._spend("coil", 1)
		car.erase("tripped")
		car["hot"] = 0.0
		i._toast("The motor is as good as new", 1)
	elif car["kind"] == "electric_locomotive":
		if not i.rig.first_person:
			i._toast("Drive it with your own eyes: change the camera first", 2)
			return
		riding = id
		_yaw = NAN
		_trains().train_of(id)["auto"] = false
		i.build.hide_preview()
		i._toast("W and S change the notch, Space the brake, R the direction, E gets out", 0)
	elif _cargo(car["kind"]) != "":
		var what: String = _cargo(car["kind"])
		var n: int = mini(HANDFUL if i.session.is_creative() else mini(HANDFUL, i.session.inventory.count(what)), int(Rails.CARS[car["kind"]]["holds"]) - Trains.load_of(car))
		if n <= 0:
			i._toast("The wagon is full", 2)
			return
		Processing._change(car.get_or_add("items", {}), what, n)
		i.plant._spend(what, n)
		i._toast("%d %s in the wagon" % [n, ItemDB.item_name(what).to_lower()], 0)
	else:
		var why: String = _trains().shove(id, i.rig.stream_point())
		if why != "":
			i._toast(why, 2)
			return
	i.session.dirty = true
	i.acted.emit("operate", _trains().pose(car).origin)


func second(id: int) -> void:
	var car: Dictionary = _trains().car_of(id)
	if car.is_empty():
		return
	if car["kind"] == "electric_locomotive":
		var t: Dictionary = _trains().train_of(id)
		t["auto"] = not t["auto"]
		Trains._drive(t, 0, true)
		i._toast("It runs by itself between the platforms" if t["auto"] else "It stops and waits for a driver", 0)
	elif _trains().uncouple(id):
		i._toast("Uncoupled", 0)
	else:
		i._toast("Stop the train first" if _trains().train_of(id)["cars"].size() > 1 else "It is not coupled to anything", 2)


func take(id: int) -> void:
	var car: Dictionary = _trains().car_of(id)
	if car.is_empty():
		return
	if absf(float(_trains().train_of(id)["v"])) > 0.05:
		i._toast("Stop it first", 2)
		return
	var back: Dictionary = car.get("items", {}).duplicate()
	back[car["kind"]] = 1
	if i.plant._give(back):
		_trains().take(id)
		i.hover = {}
		i._toast("Took the %s off the rails" % ItemDB.item_name(car["kind"]).to_lower(), 0)


# ---------------------------------------------------------------- driving

## Keys of the driver. True when the event was one of them.
func drive(event: InputEvent) -> bool:
	var t: Dictionary = _trains().train_of(riding)
	if t.is_empty():
		return false
	if event.is_action_pressed("move_forward"):
		Trains._drive(t, mini(int(t["notch"]) + 1, Trains.NOTCHES), false)
	elif event.is_action_pressed("move_back"):
		t["notch"] = maxi(int(t["notch"]) - 1, 0)
	elif event.is_action_pressed("jump"):
		Trains._drive(t, 0, not t["brake"])
	elif event.is_action_pressed("build_rotate"):
		if absf(float(t["v"])) > 0.05:
			i._toast("Stop before you turn the direction", 2)
		else:
			t["rev"] = -int(t["rev"])
			t["notch"] = 0
	elif event.is_action_pressed("use") or (event is InputEventKey and event.is_action_pressed("interact")):
		leave()
	else:
		return event.is_action_pressed("interact") or event.is_action_pressed("remove") or event.is_action_pressed("build_toggle")
	return true


func leave() -> void:
	var t: Dictionary = _trains().train_of(riding)
	var car: Dictionary = _trains().car_of(riding)
	riding = 0
	i.rig.seat = null
	if not t.is_empty():
		Trains._drive(t, 0, true)
		var pose: Transform3D = _trains().pose(car)
		i.rig.fp_pos = pose.origin + pose.basis.z * 1.2


## Every frame: the player sits where the car is, and turns with it.
func process() -> void:
	if riding == 0:
		return
	var car: Dictionary = _trains().car_of(riding)
	if car.is_empty() or not i.rig.first_person:
		leave()
		return
	var pose: Transform3D = car.get("shown", _trains().pose(car))
	i.rig.seat = pose * Vector3(-0.10, 0.63, 0.12)
	var now: float = atan2(-pose.basis.x.x, -pose.basis.x.z)
	if is_nan(_yaw):
		i.rig.yaw = now if int(_trains().train_of(riding)["rev"]) > 0 else wrapf(now + PI, -PI, PI)
	else:
		i.rig.yaw = wrapf(i.rig.yaw + wrapf(now - _yaw, -PI, PI), -PI, PI)
	_yaw = now


## The line under the crosshair and the panel of who drives.
func tell() -> void:
	var t: Dictionary = _trains().train_of(riding)
	if t.is_empty():
		return
	describe(_trains().car_of(riding))
	i.prompt = "%s, notch %d%s   [W/S] notch   [Space] brake   [R] direction   [E] get out" % ["Forward" if int(t["rev"]) > 0 else "Backward", t["notch"], ", brake on" if t["brake"] else ""]


func describe(car: Dictionary) -> void:
	var t: Dictionary = _trains().train_of(car["id"])
	var lines: Array[String] = []
	lines.append(_trains().state(t, car))
	lines.append("Speed %.1f m/s, train of %d car%s, %.0f kg" % [absf(float(t["v"])), t["cars"].size(), "" if t["cars"].size() == 1 else "s", t["cars"].reduce(func(n: float, c: Dictionary) -> float: return n + Trains.mass_of(c), 0.0)])
	var p: CircuitNet.Part = _trains().part_of(car)
	if p != null:
		lines.append("Motor %.0f V, %.1f A, %.0f W" % [absf(p.volts), absf(p.amps), absf(p.watts)])
		lines.append("Collector: %s" % ("on the wire" if car.get("under", false) else "no wire above it"))
		lines.append("Rails: %s" % ("lead the current back" if car.get("bonded", false) else "no rail feeder on this track"))
		lines.append(String(ItemDB.ITEMS[car["kind"]]["desc"]))
	elif Rails.CARS[car["kind"]].has("holds"):
		lines.append("Carries %d of %d pieces" % [Trains.load_of(car), Rails.CARS[car["kind"]]["holds"]])
		for id: String in car.get("items", {}):
			lines.append("  %s %d" % [ItemDB.item_name(id), int(car["items"][id])])
	i.inspector = {"title": ItemDB.item_name(car["kind"]), "lines": lines, "state": lines[0], "graph": false}
