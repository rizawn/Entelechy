class_name Logistics
extends RefCounted
## Moves items between crates, machines and movers in whole pieces, ten times a second, in a
## fixed cell order. An item is always in exactly one place: it leaves one only when the next
## has taken it, so nothing is lost or copied when a line stops, fills up or is taken apart.
##
## A mover keeps its load in buildings[cell]["items"]: [[item id, position 0..FULL], ...],
## front item first. A crate keeps {item id: count} under the same key.

const TICKS: int = 6
const FULL: int = 1000
const GAP: int = 250
const CAPACITY: Dictionary = {"hopper": 1, "chute": 4, "conveyor": 4}

var session: GameSession = null
var _movers: Array[Vector2i] = []


func _init(s: GameSession) -> void:
	session = s


## Call when buildings changed.
func refresh() -> void:
	_movers.clear()
	for c: Vector2i in session.buildings:
		if BuildingDB.MOVERS.has(session.buildings[c]["kind"]):
			_movers.append(c)
	_movers.sort()


## speed_fn(cell) -> rpm of a conveyor's drive shaft.
func step(speed_fn: Callable) -> void:
	for c: Vector2i in session.crushers:
		_eject(c)
	for c: Vector2i in _movers:
		var b: Dictionary = session.buildings[c]
		_move(c, b, _speed(c, b, speed_fn))
		if b["kind"] == "hopper" and items_of(b).is_empty():
			_draw(c, b)


static func items_of(b: Dictionary) -> Array:
	if not b.has("items"):
		b["items"] = []
	return b["items"]


## Position units per step.
func _speed(c: Vector2i, b: Dictionary, speed_fn: Callable) -> int:
	match String(b["kind"]):
		"hopper":
			return 100
		"chute":
			return 100 if chutes_before(c, b) < BuildingDB.MAX_CHUTES else 0
	var rpm: float = float(speed_fn.call(c))
	return clampi(int(rpm / 60.0 * 100.0), 0, GAP) if rpm >= 5.0 else 0


func chutes_before(c: Vector2i, b: Dictionary) -> int:
	var n: int = 0
	var back: Vector2i = c - BuildingDB.dir_of(b["rot"])
	while n < BuildingDB.MAX_CHUTES and session.buildings.has(back) and session.buildings[back]["kind"] == "chute" \
			and session.buildings[back]["rot"] == b["rot"]:
		n += 1
		back -= BuildingDB.dir_of(b["rot"])
	return n


func _move(c: Vector2i, b: Dictionary, speed: int) -> void:
	var items: Array = items_of(b)
	if speed <= 0 or items.is_empty():
		return
	session.dirty = true
	var limit: int = FULL
	for it: Array in items:
		it[1] = maxi(int(it[1]), mini(int(it[1]) + speed, limit))
		limit = int(it[1]) - GAP
	if int(items[0][1]) >= FULL and give(c + BuildingDB.dir_of(b["rot"]), String(items[0][0]), c):
		items.pop_front()


## Hopper: fetch one piece the machine ahead can use.
func _draw(c: Vector2i, b: Dictionary) -> void:
	var from: Vector2i = c - BuildingDB.dir_of(b["rot"])
	var to: Vector2i = c + BuildingDB.dir_of(b["rot"])
	if not session.buildings.has(from):
		return
	var kind: String = session.buildings[from]["kind"]
	if kind == "crate":
		var store: Dictionary = crate_items(session.buildings[from])
		var ids: Array = store.keys()
		ids.sort()
		for id: String in ids:
			if wants(to, id, c):
				store[id] = int(store[id]) - 1
				if int(store[id]) <= 0:
					store.erase(id)
				items_of(b).append([id, 0])
				return
	elif BuildingDB.PROCESS.has(kind):
		var e: Dictionary = session.crusher_entry(from)
		var id: String = BuildingDB.PROCESS[kind]["out"]
		if int(e["output"]) > 0 and wants(to, id, c):
			e["output"] = int(e["output"]) - 1
			items_of(b).append([id, 0])


## A machine pushes its product into a mover or crate on its output side.
func _eject(c: Vector2i) -> void:
	var e: Dictionary = session.crushers[c]
	if int(e["output"]) <= 0:
		return
	var b: Dictionary = session.buildings[c]
	var ahead: Vector2i = c + BuildingDB.dir_of(b["rot"])
	if session.buildings.has(ahead) and session.buildings[ahead]["kind"] != "hopper" \
			and give(ahead, BuildingDB.PROCESS[b["kind"]]["out"], c):
		e["output"] = int(e["output"]) - 1
		session.dirty = true


static func crate_items(b: Dictionary) -> Dictionary:
	if not b.has("items"):
		b["items"] = {}
	return b["items"]


static func crate_total(b: Dictionary) -> int:
	var n: int = 0
	for id: String in crate_items(b):
		n += int(crate_items(b)[id])
	return n


## True when `id` could go to `cell` now or as soon as there is room (looks along the movers).
func wants(cell: Vector2i, id: String, from: Vector2i) -> bool:
	for _i in 64:
		if not session.buildings.has(cell):
			return _i > 0 # the open end of a mover still carries things; bare ground takes nothing
		var b: Dictionary = session.buildings[cell]
		if b["kind"] == "crate":
			return crate_total(b) < BuildingDB.CRATE_MAX
		if BuildingDB.PROCESS.has(b["kind"]):
			return BuildingDB.PROCESS[b["kind"]]["in"] == id and int(session.crusher_entry(cell)["hopper"]) < BuildingDB.FEED_MAX
		if not BuildingDB.MOVERS.has(b["kind"]) or cell + BuildingDB.dir_of(b["rot"]) == from:
			return false
		from = cell
		cell += BuildingDB.dir_of(b["rot"])
	return true


## Puts one piece into the building at `cell`. False (and nothing changes) when it does not fit.
func give(cell: Vector2i, id: String, from: Vector2i) -> bool:
	if not session.buildings.has(cell):
		return false
	var b: Dictionary = session.buildings[cell]
	if b["kind"] == "crate":
		if crate_total(b) >= BuildingDB.CRATE_MAX:
			return false
		crate_items(b)[id] = int(crate_items(b).get(id, 0)) + 1
		if ItemDB.ITEMS[id]["group"] != "raw":
			session.count_stat("stored_auto", 1)
		return true
	if BuildingDB.PROCESS.has(b["kind"]):
		var e: Dictionary = session.crusher_entry(cell)
		if BuildingDB.PROCESS[b["kind"]]["in"] != id or int(e["hopper"]) >= BuildingDB.FEED_MAX:
			return false
		e["hopper"] = int(e["hopper"]) + 1
		return true
	if not BuildingDB.MOVERS.has(b["kind"]) or not _type_fits(cell, id, from):
		return false
	var items: Array = items_of(b)
	if items.size() >= int(CAPACITY[b["kind"]]) or (not items.is_empty() and int(items[-1][1]) < GAP):
		return false
	items.append([id, 0])
	return true


## A mover takes any piece except one its machine at the end could never use.
func _type_fits(cell: Vector2i, id: String, from: Vector2i) -> bool:
	for _i in 64:
		if not session.buildings.has(cell):
			return true
		var b: Dictionary = session.buildings[cell]
		if BuildingDB.PROCESS.has(b["kind"]):
			return BuildingDB.PROCESS[b["kind"]]["in"] == id
		if not BuildingDB.MOVERS.has(b["kind"]):
			return true
		if cell + BuildingDB.dir_of(b["rot"]) == from:
			return false
		from = cell
		cell += BuildingDB.dir_of(b["rot"])
	return true


## Everything inside a building, item id -> count (for refunds and conservation tests).
static func contents(s: GameSession, cell: Vector2i) -> Dictionary:
	var out: Dictionary = {}
	var b: Dictionary = s.buildings[cell]
	if b["kind"] == "crate":
		out = crate_items(b).duplicate()
	elif BuildingDB.MOVERS.has(b["kind"]):
		for it: Array in items_of(b):
			out[it[0]] = int(out.get(it[0], 0)) + 1
	elif s.crushers.has(cell):
		var p: Dictionary = BuildingDB.PROCESS[b["kind"]]
		if int(s.crushers[cell]["hopper"]) > 0:
			out[p["in"]] = int(s.crushers[cell]["hopper"])
		if int(s.crushers[cell]["output"]) > 0:
			out[p["out"]] = int(s.crushers[cell]["output"])
	return out


func diagnose(cell: Vector2i) -> String:
	var b: Dictionary = session.buildings[cell]
	if b["kind"] == "crate":
		return "FULL" if crate_total(b) >= BuildingDB.CRATE_MAX else "READY"
	var ahead: Vector2i = cell + BuildingDB.dir_of(b["rot"])
	if b["kind"] == "chute" and chutes_before(cell, b) >= BuildingDB.MAX_CHUTES:
		return "STOPPED: the slope ran out. Use a conveyor after %d chutes." % BuildingDB.MAX_CHUTES
	if not session.buildings.has(ahead):
		return "OPEN END: nothing ahead to receive items"
	var items: Array = items_of(b)
	if not items.is_empty() and int(items[0][1]) >= FULL:
		return "BLOCKED: %s ahead cannot take more %s" % [
			BuildingDB.display_name(session.buildings[ahead]["kind"]).to_lower(), ItemDB.item_name(items[0][0]).to_lower()]
	if b["kind"] == "hopper" and items.is_empty():
		var back: Vector2i = cell - BuildingDB.dir_of(b["rot"])
		if not session.buildings.has(back) or not (session.buildings[back]["kind"] == "crate" or BuildingDB.PROCESS.has(session.buildings[back]["kind"])):
			return "NO SOURCE: needs a crate or machine behind it"
		return "WAITING: nothing behind it that the machine ahead can use"
	return "MOVING" if not items.is_empty() else "EMPTY"
