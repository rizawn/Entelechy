class_name RobotUnit
extends RefCounted
## A robot in the works: RobotCore with real belts, crates and machines around it. What stands where is found by the
## cells its program names, seen from its foot; two robots never reach for the same place at the same time.
##
## building: text: its program;  robot: its state, see RobotCore.fresh;  tray: pieces that fell at its foot

## Words in the names of what weighs next to nothing.
const LIGHT: Array[String] = ["_chip", "_die", "_pins", "connector", "_lens", "_key", "_wafer", "package", "_film", "_foil", "suction", "contact_tip", "_mask", "_disc", "board_", "_board", "encoder"]
const TALL: Dictionary = {"belt": 0.7, "crate": 0.8, "table": 0.9, "device": 1.3, "machine": 1.7}

var plant: PlantSim = null
var cell: Vector2i
var b: Dictionary
var core: RobotCore = null
var talk: PlcTalk = PlcTalk.new()


func _init(p: PlantSim, at: Vector2i) -> void:
	plant = p
	cell = at
	b = p.session.buildings[at]
	load_()


func arm() -> String:
	return BuildingDB.INFO[b["kind"]]["robot"]


func load_() -> void:
	var p: RobotText = RobotText.read_robot(b.get("text", ""))
	if p.arm != arm() or not p.good():
		if p.good():
			p.faults.append([1, "it is written for %s, this is %s" % [p.arm, arm()]])
		p.ops = [["stop"]]
		p.places = {}
		p.points = {}
		p.arm = arm()
	if not b.has("robot"):
		b["robot"] = RobotCore.fresh(arm())
	core = RobotCore.new(p, self, b["robot"])
	core.again()


func setup() -> void:
	pass


## A new program. "" or why not. What it holds it keeps.
func deploy(text: String) -> String:
	var p: RobotText = RobotText.read_robot(text)
	if not p.good():
		return "Line %d: %s" % p.faults[0]
	if p.arm != arm():
		return "It is written for a %s robot, this is a %s one" % [p.arm, arm()]
	if core.busy():
		return "Stop it first"
	plant.boards.reserved = _others()
	b["text"] = text
	b["robot"].merge({"at": 0, "step": 0, "to": [], "loops": [], "zones": [], "key": "", "fault": "", "out": 0, "pulse": 0, "n": {}, "wait": 0.0}, true)
	load_()
	plant.session.dirty = true
	plant.session.count_stat("robot_loaded", 1)
	return ""


## Puts a tool from the bag at its flange, or takes the one there off with "". "" or why not.
func fit_tool(id: String) -> String:
	if core.s["held"] != "":
		return "It holds something: let it put that down first"
	if core.busy() and not b.get("paused", false) and fed():
		return "Stop it first"
	var why: String = ElWork.give(plant.session, {core.s["tool"]: 1}) if core.s["tool"] != "" else ""
	if why != "":
		return why
	core.s["tool"] = ""
	if id != "":
		why = ElWork.pay(plant.session, {id: 1})
		if why == "":
			core.s["tool"] = id
	plant.session.dirty = true
	return why


## What stands around it: [[cell seen from it, kind, why out of reach], ...], nearest first.
func around() -> Array:
	var out: Array = []
	for c: Vector2i in plant.session.buildings:
		var far: Vector2i = c - cell
		if far == Vector2i.ZERO or absi(far.x) > 5 or absi(far.y) > 5:
			continue
		var kind: String = plant.session.buildings[c]["kind"]
		var own: Vector2i = Vector2i(far.x * BuildingDB.dir_of(b["rot"]).x + far.y * BuildingDB.dir_of(b["rot"]).y, far.x * BuildingDB.dir_of(int(b["rot"]) + 1).x + far.y * BuildingDB.dir_of(int(b["rot"]) + 1).y)
		out.append([own, kind, RobotArm.solve(arm(), Vector3(own.x, own.y, 0.9), 90.0 if from_side(kind) else 0.0).get("why", "")])
	out.sort_custom(func(x: Array, y: Array) -> bool: return x[0].length_squared() < y[0].length_squared())
	return out.slice(0, 40)


func _others() -> Dictionary:
	var out: Dictionary = {}
	for k: Variant in plant.boards.reserved:
		if plant.boards.reserved[k] != cell:
			out[k] = plant.boards.reserved[k]
	return out


func fed() -> bool:
	return float(b.get("heat", 0.0)) > 20.0 and not b.get("tripped", false)


func step(_dt: float) -> void:
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	var from: int = core.s["at"]
	core.step(fed() and (not b.get("paused", false) or core.one or core.moving()))
	if core.one and (int(core.s["at"]) != from or core.s["fault"] != ""):
		core.one = false
	if p != null:
		for i in p.posts.size():
			var gives: bool = i >= RobotText.POSTS and fed()
			p.posts[i].net_e = EraFour.GIVES * float(int(core.s["out"]) >> i - RobotText.POSTS & 1) if gives else 0.0
			p.posts[i].net_r = ElBrain.OUT_OHM if gives else ElBrain.IN_OHM
	if int(core.s["sum"]) > int(b.get("counted", 0)):
		plant.session.count_stat("robot_moves", int(core.s["sum"]) - int(b.get("counted", 0)))
		b["counted"] = int(core.s["sum"])
		plant.session.dirty = true


# ---------------------------------------------------------------- what is around it

## Cell of a place of its program.
func at(name: String) -> Vector2i:
	var n: Vector2i = cell + BuildingDB.turned(core.prog.places[name][1], b["rot"])
	return plant.session.covers.get(n, n)


static func is_a(kind: String, want: String) -> bool:
	return want in ["any", kind, BuildingDB.like(kind)] or want == "belt" and BuildingDB.MOVERS.has(kind) or want == "machine" and BuildingDB.is_station(kind) or want == "crate" and BuildingDB.is_crate(kind)


func wrong(name: String) -> String:
	var c: Vector2i = at(name)
	var want: String = core.prog.places[name][0]
	if not plant.session.buildings.has(c):
		return "nothing stands at %s" % name
	var kind: String = plant.session.buildings[c]["kind"]
	return "" if is_a(kind, want) else "at %s stands a %s, not a %s" % [name, BuildingDB.display_name(kind).to_lower(), want.replace("_", " ")]


## Machines have a door in front: the tool goes in from the side. All else is open above.
static func from_side(kind: String) -> bool:
	return kind == "machine" or BuildingDB.INFO.has(kind) and BuildingDB.is_station(kind) and kind != "assembly_station"


func tilt(name: String) -> float:
	return 90.0 if from_side(plant.session.buildings.get(at(name), {}).get("kind", "")) else 0.0


static func tall(kind: String) -> float:
	return TALL["belt"] if BuildingDB.MOVERS.has(kind) else TALL["crate"] if BuildingDB.is_crate(kind) else TALL["table"] if kind == "assembly_station" else TALL["machine"] if BuildingDB.is_station(kind) or BuildingDB.INFO[kind].has("fire") else TALL["device"] if BuildingDB.group(kind) in ["Electronics", "Switchgear"] else 1.0


## What the arm would go through on its way: a wall between its foot and there, or a machine below the tool.
func blocked(p: Vector3, except: String) -> String:
	var s: GameSession = plant.session
	var way: Vector2 = Vector2(BuildingDB.turned(Vector2i(1, 0), b["rot"])) * p.x + Vector2(BuildingDB.turned(Vector2i(0, 1), b["rot"])) * p.y
	var was: Vector2i = cell
	for i in range(1, 9):
		var c: Vector2i = cell + Vector2i((way * (i / 8.0)).round())
		if c != was and _wall(was, c, p.z):
			return "a wall"
		was = c
	var there: Vector2i = s.covers.get(was, was)
	if there == cell or not s.buildings.has(there) or except != "" and there == at(except) or there == _under():
		return ""
	return "" if tall(s.buildings[there]["kind"]) < p.z else "the %s" % BuildingDB.display_name(s.buildings[there]["kind"]).to_lower()


## The machine its tool is in now: the way out of it leads through its door.
func _under() -> Vector2i:
	var p: Vector3 = RobotArm.place(core.prog.arm, core.s["j"])
	var c: Vector2i = cell + Vector2i((Vector2(BuildingDB.turned(Vector2i(1, 0), b["rot"])) * p.x + Vector2(BuildingDB.turned(Vector2i(0, 1), b["rot"])) * p.y).round())
	return plant.session.covers.get(c, c)


func _wall(a: Vector2i, c: Vector2i, up: float) -> bool:
	var d: Vector2i = c - a
	for side in 4:
		if d.x * BuildingDB.DIRS[side].x + d.y * BuildingDB.DIRS[side].y <= 0:
			continue
		var level: int = BuildingDB.storey_of(cell)
		for x: Array in [[BuildingDB.ground(a), side], [BuildingDB.ground(a) + BuildingDB.DIRS[side], (side + 2) % 4]]:
			var st: Dictionary = plant.session.structures.get(Vector3i(x[0].x, x[0].y, int(BuildParts.SLOTS["edge"]) + int(x[1]) + BuildParts.SLOT_COUNT * level), {})
			if not st.is_empty() and not st.get("open", false) and float(BuildingDB.STRUCTURES[st["kind"]].get("top", 0.0)) > up:
				return true
	return false


func sees(name: String, item: String) -> String:
	var c: Vector2i = at(name)
	var store: Variant = plant.sim.logistics.store_of(c)
	if store != null:
		if item != "any":
			return item if int((store as Dictionary).get(item, 0)) > 0 else ""
		var ids: Array = (store as Dictionary).keys()
		ids.sort()
		return ids[0] if not ids.is_empty() else ""
	if BuildingDB.MOVERS.has(plant.session.buildings.get(c, {}).get("kind", "")):
		for i: Array in Logistics.items_of(plant.session.buildings[c]):
			if int(i[1]) >= 200 and (item == "any" or i[0] == item):
				return i[0]
	return ""


func take(name: String, item: String, n: int) -> int:
	var c: Vector2i = at(name)
	var store: Variant = plant.sim.logistics.store_of(c)
	var got: int = 0
	if store != null:
		got = mini(n, int((store as Dictionary).get(item, 0)))
		Processing._change(store, item, -got)
	else:
		var items: Array = Logistics.items_of(plant.session.buildings[c])
		for i in range(items.size() - 1, -1, -1):
			if got < n and items[i][0] == item and int(items[i][1]) >= 200:
				items.remove_at(i)
				got += 1
	plant.session.dirty = true
	return got


func gives(name: String, item: String) -> bool:
	var ok: bool = plant.sim.logistics.give(at(name), item, cell)
	plant.session.dirty = plant.session.dirty or ok
	return ok


## A place counts by its cell, so that two robots that call it differently still mean the same.
func _key(name: String) -> Variant:
	return at(name) if core.prog.places.has(name) else "zone %d" % int(core.prog.zones.get(name, 0))


func reserve(name: String) -> bool:
	var k: Variant = _key(name)
	var who: Variant = plant.boards.reserved.get(k)
	if who != null and who != cell and plant.boards.runs.get(who) is RobotUnit:
		return false
	plant.boards.reserved[k] = cell
	return true


func release(name: String) -> void:
	if plant.boards.reserved.get(_key(name)) == cell:
		plant.boards.reserved.erase(_key(name))


func input(n: int) -> int:
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	return int(p != null and n <= p.posts.size() and p.posts[n - 1].volts > EraFour.GIVES * 0.5)


func tool(name: String, want: String, has: String) -> bool:
	var store: Variant = plant.sim.logistics.store_of(at(name))
	if store == null or int((store as Dictionary).get(want, 0)) == 0:
		return false
	Processing._change(store, want, -1)
	if has != "":
		Processing._change(store, has, 1)
	plant.session.count_stat("tool_changed", 1)
	return true


func work(name: String) -> int:
	var c: Vector2i = at(name)
	if plant.session.buildings.get(c, {}).get("kind", "") != "assembly_station":
		return 0
	var e: Dictionary = plant.session.crusher_entry(c)
	if not Processing.can_work(e):
		return 0
	if Processing.step(plant.session, e, 120.0, PlantSim.TICKS) > 0:
		plant.session.count_stat("robot_built", 1)
		return 2
	return 1


func looks(name: String, item: String) -> int:
	var store: Variant = plant.sim.logistics.store_of(at(name))
	var found: Dictionary = {}
	if store != null:
		found = store
	else:
		for i: Array in Logistics.items_of(plant.session.buildings[at(name)]) if BuildingDB.MOVERS.has(plant.session.buildings.get(at(name), {}).get("kind", "")) else []:
			found[i[0]] = 1
	plant.session.count_stat("robot_looked", 1)
	return -1 if found.is_empty() else int(found.size() == 1 and found.has(item) and sound(item))


## Whether a thing is what it should be. A board is, when its design passed its tests and is known.
static func sound(item: String) -> bool:
	return not item.begins_with("board_") or not Designs.of(item).is_empty() and Designs.of(item).get("ok", false) and not Designs.of(item).get("lost", false)


func energy(j: float) -> bool:
	if float(b.get("heat", 0.0)) < j:
		return false
	b["heat"] = float(b["heat"]) - j
	return true


func home() -> bool:
	return true


func drops(item: String, n: int) -> void:
	Processing._change(b.get_or_add("tray", {}), item, n)
	plant.session.dirty = true


# ---------------------------------------------------------------- weight, cable, save

## Kilograms of one piece, a round number for the game: a machine 40, a tool 5, a chip nearly nothing.
static func kilos(id: String) -> float:
	if not BuildingDB.is_placeable(id) and LIGHT.any(func(w: String) -> bool: return id.contains(w)):
		return 0.1
	if BuildingDB.is_placeable(id):
		return 40.0 if BuildingDB.INFO.has(id) and not BuildingDB.group(id) in ["Electronics", "Meters", "Switchgear"] else 12.0
	return {"tool": 5.0, "component": 0.1, "raw": 4.0, "material": 3.0, "part": 2.0}.get(ItemDB.group(id), 2.0)


func tag(name: String) -> Variant:
	match name:
		"BUSY":
			return int(core.busy())
		"FAULTY":
			return int(core.s["fault"] != "")
		"MOVED":
			return int(core.s["sum"])
	return core.core.get_(name) if core.prog.tags.has(name) else null


func put_tag(name: String, v: int) -> bool:
	if core.prog.tags.get(name, {}).get("k", "") != "num":
		return false
	core.core.put(name, v)
	return true


func post() -> Array:
	return talk.post() if fed() else []


func hear(_from: int, _code: int) -> void:
	pass


func hear_frame(from: int, frame: Dictionary) -> void:
	if fed():
		talk.hear(from, frame, self)


func keep() -> void:
	b["robot"] = core.s


func state() -> String:
	if not core.prog.good():
		return "NO PROGRAM: click it to write one" if b.get("text", "") == "" else "PROGRAM WITH MISTAKES: line %d, %s" % core.prog.faults[0]
	if not fed() and core.s["fault"] == "":
		return "WAITING FOR POWER: it stands still%s" % (" and holds on to %s" % ItemDB.item_name(core.s["held"]).to_lower() if core.s["held"] != "" else "")
	return core.state() + (" (stopped by hand)" if b.get("paused", false) else "")


## Kilograms of what lies in a crate or on a belt or axis, -1 for a machine that carries nothing.
static func weight(b_: Dictionary) -> float:
	var kg: float = 0.0
	if BuildingDB.is_crate(b_["kind"]):
		for id: String in Logistics.crate_items(b_):
			kg += kilos(id) * int(b_["items"][id])
	elif BuildingDB.MOVERS.has(b_["kind"]):
		for i: Array in Logistics.items_of(b_):
			kg += kilos(i[0])
	elif BuildingDB.INFO[b_["kind"]].has("motion"):
		for id: String in b_.get("tray", {}):
			kg += kilos(id) * int(b_["tray"][id])
		for id: String in b_.get("seats", []):
			kg += kilos(id) if id != "" else 0.0
	else:
		return -1.0
	return kg


## The tool at its flange and what it holds.
static func contents(s: Dictionary, out: Dictionary) -> void:
	if s.get("tool", "") != "":
		out[s["tool"]] = int(out.get(s["tool"], 0)) + 1
	if s.get("held", "") != "":
		out[s["held"]] = int(out.get(s["held"], 0)) + int(s["many"])


## A state from an untrusted file, {} when what it holds is not to be believed.
static func read_state(v: Variant, kind: String) -> Dictionary:
	if not v is Dictionary:
		return {}
	var s: Dictionary = RobotCore.fresh(kind)
	for k: String in ["at", "step", "many", "out", "pulse", "sum"]:
		if GameSession._int_in(v.get(k), 0, 1 << 30) != null:
			s[k] = int(v[k])
	for k: String in ["t", "long", "wait", "dark"]:
		if GameSession._number(v.get(k), 1.0e6):
			s[k] = maxf(float(v[k]), 0.0)
	for k: String in ["go", "homed", "good", "lost"]:
		s[k] = v.get(k) == true
	for k: String in ["src", "key", "fault"]:
		s[k] = String(v[k]).left(120) if v.get(k) is String else ""
	if v.get("tool") is String and RobotCore.LIFTS.has(v["tool"]):
		s["tool"] = v["tool"]
	if v.get("held") is String and v["held"] != "":
		if not ItemDB.is_item(v["held"]) or s["many"] < 1 or s["many"] > 20:
			return {}
		s["held"] = String(v["held"])
	else:
		s["many"] = 0
	for k: String in ["j", "from", "to"]:
		var a: Variant = v.get(k)
		if a is Array and (a as Array).size() == (s["j"] as Array).size() and (a as Array).all(func(x: Variant) -> bool: return GameSession._number(x, 400.0)):
			s[k] = (a as Array).map(func(x: Variant) -> float: return float(x))
	if (s["to"] as Array).is_empty() or (s["from"] as Array).is_empty():
		s["to"] = []
	if v.get("zones") is Array:
		s["zones"] = (v["zones"] as Array).filter(func(x: Variant) -> bool: return x is String).slice(0, 8)
	if v.get("loops") is Array:
		for x: Variant in v["loops"]:
			if x is Array and (x as Array).size() == 2 and GameSession._int_in(x[0], 0, 100000) != null and GameSession._int_in(x[1], 0, 1 << 30) != null and (s["loops"] as Array).size() < RobotText.DEEP:
				(s["loops"] as Array).append([int(x[0]), int(x[1])])
	if v.get("n") is Dictionary:
		for name: Variant in v["n"]:
			if name is String and GameSession._int_in(v["n"][name], -PlcText.BIG, PlcText.BIG) != null and (s["n"] as Dictionary).size() < 64:
				s["n"][name] = int(v["n"][name])
	return s
