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
const CAPACITY: Dictionary = {"hopper": 1, "chute": 4, "conveyor": 4, "conveyor_corner": 4, "splitter": 1, "merger": 1, "sorter": 1}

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
		"splitter", "merger", "sorter":
			return 250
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


## Cells a mover may hand `id` to, best first.
func outs(c: Vector2i, b: Dictionary, id: String) -> Array[Vector2i]:
	var r: int = b["rot"]
	match String(b["kind"]):
		"splitter":
			var out: Array[Vector2i] = []
			for i in 3:
				var n: Vector2i = c + BuildingDB.dir_of(r + [0, 1, 3][(i + int(b.get("turn", 0))) % 3])
				if session.buildings.has(n):
					out.append(n)
			return out
		"sorter":
			if b.get("filter", id) != id:
				return [c + BuildingDB.dir_of(r + 1)]
	return [c + BuildingDB.dir_of(r)]


func _move(c: Vector2i, b: Dictionary, speed: int) -> void:
	var items: Array = items_of(b)
	if speed <= 0 or items.is_empty():
		return
	session.dirty = true
	var limit: int = FULL
	for it: Array in items:
		it[1] = maxi(int(it[1]), mini(int(it[1]) + speed, limit))
		limit = int(it[1]) - GAP
	if int(items[0][1]) < FULL:
		return
	for to: Vector2i in outs(c, b, items[0][0]):
		if give(to, String(items[0][0]), c):
			items.pop_front()
			if b["kind"] == "splitter":
				var side: int = posmod(BuildingDB.DIRS.find(to - c) - int(b["rot"]), 4)
				b["turn"] = ([0, 1, 3].find(side) + 1) % 3
			return


## Hopper: fetch one piece the machine ahead can use.
func _draw(c: Vector2i, b: Dictionary) -> void:
	var from: Vector2i = c - BuildingDB.dir_of(b["rot"])
	var to: Vector2i = c + BuildingDB.dir_of(b["rot"])
	if not session.buildings.has(from):
		return
	var kind: String = session.buildings[from]["kind"]
	var station: bool = BuildingDB.is_station(kind)
	if not station and not BuildingDB.is_crate(kind):
		return
	var store: Dictionary = session.crusher_entry(from)["out"] if station else crate_items(session.buildings[from])
	var ids: Array = store.keys()
	ids.sort()
	for id: String in ids:
		if accepts(to, id, c, true):
			Processing._change(store, id, -1)
			items_of(b).append([id, 0])
			return


## A machine pushes its products into a mover or crate on its output side.
func _eject(c: Vector2i) -> void:
	var made: Dictionary = session.crushers[c]["out"]
	if made.is_empty():
		return
	var ahead: Vector2i = c + BuildingDB.dir_of(session.buildings[c]["rot"])
	if not session.buildings.has(ahead) or session.buildings[ahead]["kind"] == "hopper":
		return
	for id: String in made.keys():
		if give(ahead, id, c):
			Processing._change(made, id, -1)
			session.dirty = true
			return


static func crate_items(b: Dictionary) -> Dictionary:
	if not b.has("items"):
		b["items"] = {}
	return b["items"]


static func crate_total(b: Dictionary) -> int:
	var n: int = 0
	for id: String in crate_items(b):
		n += int(crate_items(b)[id])
	return n


## How many more of `id` a crate takes from movers (its own limit) or by hand (its size).
static func crate_room(b: Dictionary, id: String, by_hand: bool = false) -> int:
	var size: int = BuildingDB.CRATES[b["kind"]]
	if b["kind"] == "bin" and not crate_items(b).is_empty() and not crate_items(b).has(id):
		return 0
	return maxi((size if by_hand else mini(size, int(b.get("limit", size)))) - crate_total(b), 0)


## Moves items between a crate and the player: positive into the crate. Returns how many moved.
static func hand_over(s: GameSession, b: Dictionary, id: String, amount: int) -> int:
	var n: int = 0
	if amount > 0:
		n = mini(mini(amount, s.inventory.count(id)), crate_room(b, id, true))
		if n > 0:
			s.inventory.spend({id: n})
			Processing._change(crate_items(b), id, n)
	else:
		n = s.inventory.add(id, mini(-amount, int(crate_items(b).get(id, 0))))
		if n > 0:
			Processing._change(crate_items(b), id, -n)
	s.dirty = s.dirty or n > 0
	return n


## True when `id` can go into `cell`, looking along the movers to what stands at their end.
## now: that place must also have room for it, not only a use.
func accepts(cell: Vector2i, id: String, from: Vector2i, now: bool, seen: Dictionary = {}) -> bool:
	if not session.buildings.has(cell):
		return not seen.is_empty() # the open end of a mover still carries things; bare ground takes nothing
	if seen.has(cell):
		return false
	var b: Dictionary = session.buildings[cell]
	if BuildingDB.is_crate(b["kind"]):
		return crate_room(b, id) > 0 or not now
	if BuildingDB.is_station(b["kind"]):
		var e: Dictionary = session.crusher_entry(cell)
		return Processing.takes(e, id) and (not now or int(e["in"].get(id, 0)) < BuildingDB.FEED_MAX)
	if not BuildingDB.MOVERS.has(b["kind"]) or cell + BuildingDB.dir_of(b["rot"]) == from:
		return false
	seen[cell] = true
	for to: Vector2i in outs(cell, b, id):
		if to != from and accepts(to, id, cell, now, seen):
			return true
	return false


## Puts one piece into the building at `cell`. False (and nothing changes) when it does not fit.
func give(cell: Vector2i, id: String, from: Vector2i) -> bool:
	if not session.buildings.has(cell):
		return false
	var b: Dictionary = session.buildings[cell]
	if BuildingDB.is_crate(b["kind"]):
		if crate_room(b, id) <= 0:
			return false
		Processing._change(crate_items(b), id, 1)
		if ItemDB.group(id) != "raw":
			session.count_stat("stored_auto", 1)
		return true
	if BuildingDB.is_station(b["kind"]):
		return Processing.put(session.crusher_entry(cell), id, 1, BuildingDB.FEED_MAX) == 1
	if not BuildingDB.MOVERS.has(b["kind"]):
		return false
	var items: Array = items_of(b)
	if items.size() >= int(CAPACITY[b["kind"]]) or (not items.is_empty() and int(items[-1][1]) < GAP):
		return false
	if b["kind"] == "merger" and not _my_turn(cell, b, from):
		return false
	if not accepts(cell, id, from, false): # never a piece the machine at the end could not use
		return false
	items.append([id, 0])
	return true


## A merger takes from its sides in turn: whoever came last waits while another one is ready.
func _my_turn(cell: Vector2i, b: Dictionary, from: Vector2i) -> bool:
	var side: int = BuildingDB.DIRS.find(from - cell)
	if int(b.get("turn", -1)) == side:
		for d in 4:
			var n: Vector2i = cell + BuildingDB.DIRS[d]
			if d != side and session.buildings.has(n) and BuildingDB.MOVERS.has(session.buildings[n]["kind"]):
				var waiting: Array = items_of(session.buildings[n])
				if not waiting.is_empty() and int(waiting[0][1]) >= FULL and outs(n, session.buildings[n], waiting[0][0]).has(cell):
					return false
	b["turn"] = maxi(side, 0)
	return true


## Everything inside a building, item id -> count (for refunds and conservation tests).
static func contents(s: GameSession, cell: Vector2i) -> Dictionary:
	var out: Dictionary = {}
	var b: Dictionary = s.buildings[cell]
	if BuildingDB.is_crate(b["kind"]):
		out = crate_items(b).duplicate()
	elif BuildingDB.MOVERS.has(b["kind"]):
		for it: Array in items_of(b):
			out[it[0]] = int(out.get(it[0], 0)) + 1
	elif s.crushers.has(cell):
		out = Processing.contents(s.crushers[cell])
	return out


func diagnose(cell: Vector2i) -> String:
	var b: Dictionary = session.buildings[cell]
	if BuildingDB.is_crate(b["kind"]):
		var size: int = int(b.get("limit", BuildingDB.CRATES[b["kind"]]))
		return "FULL: %d of %d" % [crate_total(b), size] if crate_total(b) >= size else "READY: %d of %d" % [crate_total(b), size]
	if b["kind"] == "chute" and chutes_before(cell, b) >= BuildingDB.MAX_CHUTES:
		return "STOPPED: the slope ran out. Use a conveyor after %d chutes." % BuildingDB.MAX_CHUTES
	var items: Array = items_of(b)
	var next: Array[Vector2i] = outs(cell, b, items[0][0] if not items.is_empty() else "")
	if next.is_empty() or not session.buildings.has(next[0]):
		return "OPEN END: nothing %s to receive items" % ("to the right" if not next.is_empty() and next[0] != cell + BuildingDB.dir_of(b["rot"]) else "ahead")
	if not items.is_empty() and int(items[0][1]) >= FULL:
		return "BLOCKED: %s ahead cannot take more %s" % [
			BuildingDB.display_name(session.buildings[next[0]]["kind"]).to_lower(), ItemDB.item_name(items[0][0]).to_lower()]
	if b["kind"] == "hopper" and items.is_empty():
		var back: Vector2i = cell - BuildingDB.dir_of(b["rot"])
		if not session.buildings.has(back) or not (BuildingDB.is_crate(session.buildings[back]["kind"]) or BuildingDB.is_station(session.buildings[back]["kind"])):
			return "NO SOURCE: needs a crate or machine behind it"
		return "WAITING: nothing behind it that the machine ahead can use"
	return "MOVING" if not items.is_empty() else "EMPTY"
