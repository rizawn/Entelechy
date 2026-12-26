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
const CAPACITY: Dictionary = {"hopper": 1, "chute": 4, "conveyor": 4, "conveyor_corner": 4, "inclined_conveyor": 10, "splitter": 4, "merger": 4, "sorter": 4, "fast_conveyor": 4, "fast_corner": 4, "electric_conveyor": 4, "route_gate": 1,
	"rapid_conveyor": 4, "rapid_corner": 4, "precision_conveyor": 4, "heavy_conveyor": 4}

var session: GameSession = null
var arms: Arms = null
var _movers: Array[Vector2i] = []
var _feeders: Array[Vector2i] = []
var _speeds: Dictionary = {} # cell -> position units in the last step
var _over: int = -1 # units the piece that is handed on has left in this step, -1 when it waited at the edge


func _init(s: GameSession) -> void:
	session = s


## Call when buildings changed.
func refresh() -> void:
	_movers.clear()
	_feeders.clear()
	_speeds.clear()
	for c: Vector2i in session.buildings:
		if BuildingDB.MOVERS.has(session.buildings[c]["kind"]):
			_movers.append(c)
		elif BuildingDB.INFO[session.buildings[c]["kind"]].has("feeds"):
			_feeders.append(c)
	_movers.sort()
	_feeders.sort()
	if arms != null:
		arms.refresh()


## speed_fn(cell) -> rpm of a conveyor's drive shaft.
func step(speed_fn: Callable) -> void:
	for c: Vector2i in session.crushers:
		for _n in BuildingDB.INFO[session.buildings[c]["kind"]].get("gives", 1):
			_eject(c)
	var swift: Array[Vector2i] = [] # hand on more than one piece in a step, so they move in two halves, all together
	for c: Vector2i in _movers:
		var b: Dictionary = session.buildings[c]
		_speeds[c] = 0 if b.get("halt", false) else _speed(c, b, speed_fn)
		if _speeds[c] > gap_of(b):
			swift.append(c)
		_move(c, b, _speeds[c] if _speeds[c] <= gap_of(b) else _speeds[c] / 2)
		if b["kind"] == "hopper" and items_of(b).is_empty():
			_draw(c, b)
	for c: Vector2i in swift:
		_move(c, session.buildings[c], _speeds[c] - _speeds[c] / 2)
	for c: Vector2i in _feeders:
		_hand_on(c)
	if arms != null:
		arms.step()


static func items_of(b: Dictionary) -> Array:
	if not b.has("items"):
		b["items"] = []
	return b["items"]


## How fast a belt ran in the last step.
func speed_now(c: Vector2i) -> int:
	return _speeds.get(c, 0)


## A component feeder gives the machines beside it one piece of what they lack most.
func _hand_on(c: Vector2i) -> void:
	var store: Dictionary = crate_items(session.buildings[c])
	if store.is_empty():
		return
	for d in 4:
		var n: Vector2i = c + BuildingDB.DIRS[d]
		n = session.covers.get(n, n)
		if not session.buildings.has(n) or not BuildingDB.is_station(session.buildings[n]["kind"]):
			continue
		var e: Dictionary = session.crusher_entry(n)
		var need: Dictionary = Processing.recipe_of(e)["in"] if int(e.get("left", 1)) > 0 else {}
		var best: String = ""
		var least: float = 2.0 # enough for two runs lies ready
		for id: String in need:
			var has: float = float(e["in"].get(id, 0)) / float(need[id])
			if has < least and store.has(id):
				least = has
				best = id
		if best != "" and Processing.put(e, best, 1, Processing.feed_limit(e, best)) == 1:
			Processing._change(store, best, -1)
			session.dirty = true


## Position units per step.
func _speed(c: Vector2i, b: Dictionary, speed_fn: Callable) -> int:
	match String(b["kind"]):
		"hopper":
			return 100
		"splitter", "merger", "sorter":
			return 500
		"route_gate":
			return 125
		"chute":
			return 100 if chutes_before(c, b) < BuildingDB.MAX_CHUTES else 0
	return Belts.units(b["kind"], float(speed_fn.call(c)))


## Pieces a minute that a mover carries at the speed it has now.
func carries(c: Vector2i) -> float:
	return speed_now(c) * 600.0 / gap_of(session.buildings[c])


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
		"route_gate":
			var way: Array[Vector2i] = []
			if int(b.get("route", 0)) > 0:
				way.append(ElGadgets.gate_out(c, b, b["route"]))
			return way
	return [BuildingDB.ahead_of(c, b)]


func _move(c: Vector2i, b: Dictionary, speed: int) -> void:
	var items: Array = items_of(b)
	if speed <= 0 or items.is_empty():
		return
	session.dirty = true
	var limit: int = FULL
	var past: int = int(items[0][1]) + speed - FULL
	if past >= 0:
		items[0][1] = FULL
		if _hand_over(c, b, items[0][0], past):
			items.pop_front()
			limit = mini(FULL + past - gap_of(b), FULL) # the next one follows at its distance
	for it: Array in items:
		it[1] = maxi(int(it[1]), mini(int(it[1]) + speed, limit))
		limit = int(it[1]) - gap_of(b)


func _hand_over(c: Vector2i, b: Dictionary, id: String, past: int) -> bool:
	for to: Vector2i in outs(c, b, id):
		_over = past
		var went: bool = give(to, id, c)
		_over = -1
		if went:
			b["sum_out"] = int(b.get("sum_out", 0)) + 1
			if b["kind"] == "route_gate":
				session.count_stat("gate_moves", 1)
			if b["kind"] == "splitter":
				var side: int = posmod(BuildingDB.DIRS.find(to - c) - int(b["rot"]), 4)
				b["turn"] = ([0, 1, 3].find(side) + 1) % 3
			return true
	return false


## Hopper: fetch one piece the machine ahead can use.
func _draw(c: Vector2i, b: Dictionary) -> void:
	var store: Variant = store_of(c - BuildingDB.dir_of(b["rot"]))
	if store == null:
		return
	var ids: Array = store.keys()
	ids.sort()
	for id: String in ids:
		if accepts(c + BuildingDB.dir_of(b["rot"]), id, c, true):
			Processing._change(store, id, -1)
			items_of(b).append([id, 0])
			return


## What can be taken out of the building at `cell`: {item: n}, or null when it gives nothing.
func store_of(cell: Vector2i) -> Variant:
	var c: Vector2i = session.covers.get(cell, cell)
	if not session.buildings.has(c):
		return null
	var b: Dictionary = session.buildings[c]
	if BuildingDB.is_station(b["kind"]):
		return session.crusher_entry(c)["out"]
	return crate_items(b) if BuildingDB.is_crate(b["kind"]) else b.get("tray") if BuildingDB.like(b["kind"]) in ["boiler", "tree_tap"] or BuildingDB.INFO[b["kind"]].get("motion", "") == "axis" else null


## A machine pushes its products into a mover or crate on its output side.
func _eject(c: Vector2i) -> void:
	var made: Dictionary = session.crushers[c]["out"]
	if made.is_empty():
		return
	var ahead: Vector2i = BuildingDB.ahead_of(c, session.buildings[c])
	ahead = session.covers.get(ahead, ahead)
	if session.buildings.get(ahead, {}).get("kind") in ["hopper", "component_feeder"]: # a feeder holds what goes in, not what comes out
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
	if BuildingDB.INFO[b["kind"]].get("only", id) != id:
		return 0
	if BuildingDB.like(b["kind"]) == "bin" and not crate_items(b).is_empty() and not crate_items(b).has(id):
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
	var at: Vector2i = cell
	cell = session.covers.get(cell, cell)
	if not session.buildings.has(cell):
		if id == "wet_concrete" and Concrete.pour_at(session, cell, 0) > 0:
			return true
		return not seen.is_empty() # the open end of a mover still carries things; bare ground takes nothing
	if seen.has(cell):
		return false
	var b: Dictionary = session.buildings[cell]
	if BuildingDB.is_crate(b["kind"]):
		return crate_room(b, id) > 0 or not now
	if BuildingDB.INFO[b["kind"]].has("motion"):
		return MotionUnit.is_near(cell, b, at) and (not now or MotionUnit.takes(b))
	if EraEight.FEEDS.has(b["kind"]):
		return from == BuildingDB.beyond(cell, b, int(b["rot"]) + 2) and (not now or _feeds(b, id)) and (b["kind"] != "machine_stand" or b.has("built") and ShopUnit.wants(b).has(id))
	if BuildingDB.is_station(b["kind"]):
		var e: Dictionary = session.crusher_entry(cell)
		if Processing.takes(e, id) and (not now or int(e["in"].get(id, 0)) < Processing.feed_limit(e, id)):
			return true # a full tray is no refusal: coke may still go into the fire
	if BuildingDB.INFO[b["kind"]].has("fire") and burns(b["kind"], id):
		return not now or fuel_count(b) < BuildingDB.FUEL_MAX
	if not BuildingDB.MOVERS.has(b["kind"]): # a pipe or shaft in the way is an open end as well
		return not seen.is_empty() and not BuildingDB.is_station(b["kind"]) and not BuildingDB.INFO[b["kind"]].has("fire")
	if BuildingDB.ahead_of(cell, b) == from:
		return false
	seen[cell] = true
	for to: Vector2i in (outs(cell, b, id) if b["kind"] != "route_gate" else [ElGadgets.gate_out(cell, b, 1), ElGadgets.gate_out(cell, b, 2), ElGadgets.gate_out(cell, b, 3)]):
		if to != from and accepts(to, id, cell, now, seen):
			return true
	return false


static func _feeds(b: Dictionary, id: String) -> bool:
	return ShopUnit.room_for(b, id) if BuildingDB.INFO[b["kind"]].has("shop") else FluidNet.room_for(b)


## True when give() would take the piece at this moment.
func has_place(cell: Vector2i, id: String, from: Vector2i) -> bool:
	cell = session.covers.get(cell, cell)
	if not session.buildings.has(cell) or not BuildingDB.MOVERS.has(session.buildings[cell]["kind"]):
		return accepts(cell, id, from, true)
	return _has_gap(session.buildings[cell]) and accepts(cell, id, from, false)


func _has_gap(b: Dictionary) -> bool:
	var items: Array = items_of(b)
	return items.size() < int(CAPACITY[b["kind"]]) and (items.is_empty() or int(items[-1][1]) >= gap_of(b))


## Puts one piece into the building at `cell`. False (and nothing changes) when it does not fit.
func give(cell: Vector2i, id: String, from: Vector2i) -> bool:
	var at: Vector2i = cell
	cell = session.covers.get(cell, cell)
	if not session.buildings.has(cell):
		return id == "wet_concrete" and Concrete.pour_at(session, cell, 1) > 0
	var b: Dictionary = session.buildings[cell]
	if BuildingDB.is_crate(b["kind"]):
		if crate_room(b, id) <= 0:
			return false
		Processing._change(crate_items(b), id, 1)
		if ItemDB.group(id) != "raw":
			session.count_stat("stored_auto", 1)
		return true
	if BuildingDB.INFO[b["kind"]].has("motion"):
		return MotionUnit.is_near(cell, b, at) and MotionUnit.put(b, id)
	if EraEight.FEEDS.has(b["kind"]):
		if from != BuildingDB.beyond(cell, b, int(b["rot"]) + 2) or not _feeds(b, id):
			return false
		Processing._change(b.get_or_add("feed", {}), id, 1)
		return true
	if BuildingDB.INFO[b["kind"]].has("fire") and fuel_count(b) == 0 and stoke(b, id, 1) == 1:
		return true # a cold fire comes before the tray of what is fuel and material in one
	if BuildingDB.is_station(b["kind"]):
		if Processing.put(session.crusher_entry(cell), id, 1, Processing.feed_limit(session.crusher_entry(cell), id)) == 1:
			return true
	if BuildingDB.INFO[b["kind"]].has("fire"):
		return stoke(b, id, 1) == 1
	if not BuildingDB.MOVERS.has(b["kind"]):
		return false
	if not _has_gap(b):
		return false
	if b["kind"] == "merger" and not _my_turn(cell, b, from):
		return false
	if not accepts(cell, id, from, false): # never a piece the machine at the end could not use
		return false
	var before: Array = items_of(b) # what is left of its way in this step, as far as there is room
	var way: int = _over if _over >= 0 else 0 if before.is_empty() else speed_now(cell)
	before.append([id, clampi(way, 0, FULL if before.is_empty() else int(before[-1][1]) - gap_of(b))])
	return true


## A merger takes from its sides in turn: the next one around that is ready.
func _my_turn(cell: Vector2i, b: Dictionary, from: Vector2i) -> bool:
	var side: int = BuildingDB.DIRS.find(from - cell)
	if b.has("turn"):
		for k in range(1, 4):
			var d: int = (int(b["turn"]) + k) % 4
			if d == side:
				break
			var n: Vector2i = cell + BuildingDB.DIRS[d]
			if session.buildings.has(n) and BuildingDB.MOVERS.has(session.buildings[n]["kind"]):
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
	elif b["kind"] == "workbench":
		out = Bench.contents(b)
	for box: String in ["coals", "tray"]:
		for id: String in b.get(box, {}):
			out[id] = int(out.get(id, 0)) + int(b[box][id])
	if b.has("robot"):
		RobotUnit.contents(b["robot"], out)
	for id: String in b.get("seats", []):
		if id != "":
			out[id] = int(out.get(id, 0)) + 1
	WarehouseUnit.contents(b, out)
	if BuildingDB.INFO[b["kind"]].has("fluid"):
		FluidNet.contents(b, out)
	if BuildingDB.INFO[b["kind"]].has("shop"):
		ShopUnit.contents(b, out)
	if b.get("memory", false) and b["kind"] == "plc_cpu":
		out["plc_memory"] = 1
	if b.has("held"):
		out[b["held"]] = int(out.get(b["held"], 0)) + int(b.get("grip", 1))
	for id: String in b.get("gears", []):
		out[id] = int(out.get(id, 0)) + 1
	if b.get("fit", false):
		out[BuildingDB.INFO[b["kind"]]["fit"]] = 1
	for l: Dictionary in b.get("links", []):
		if not l.get("burnt", false):
			out[l["item"]] = int(out.get(l["item"], 0)) + int(l["n"])
	Board.contents(b, out)
	ElWork.contents(b, out)
	return out


static func gap_of(b: Dictionary) -> int:
	return GAP if b["kind"] != "inclined_conveyor" else GAP / 3


static func fuel_count(b: Dictionary) -> int:
	var n: int = 0
	for id: String in b.get("coals", {}):
		n += int(b["coals"][id])
	return n


## A firebox takes this as fuel.
static func burns(kind: String, id: String) -> bool:
	return BuildingDB.FUELS.has(id) and (BuildingDB.INFO[kind].get("burns", [id]) as Array).has(id)


## Puts fuel into a firebox. Returns how many pieces went in.
static func stoke(b: Dictionary, id: String, amount: int) -> int:
	var n: int = mini(amount, BuildingDB.FUEL_MAX - fuel_count(b)) if burns(b["kind"], id) else 0
	if n > 0:
		Processing._change(b.get_or_add("coals", {}), id, n)
	return maxi(n, 0)


func diagnose(cell: Vector2i) -> String:
	var b: Dictionary = session.buildings[cell]
	match String(b["kind"]):
		"storage_rack":
			return "HOLDS " + ", ".join(WarehouseUnit.bins(b).map(func(x: Array) -> String: return "%d %s" % [x[1], ItemDB.item_name(x[0]).to_lower()] if int(x[1]) > 0 else "nothing"))
		"agv_stop":
			return "STOP %d%s" % [int(b.get("stop", 0)), "" if FleetUnit.at(session, cell).is_empty() else ": vehicle %d is here" % FleetUnit.at(session, cell)["n"]]
		"agv_lane", "crane_rail":
			return "LANE" if b["kind"] == "agv_lane" else "RAIL"
	if BuildingDB.is_crate(b["kind"]):
		var size: int = int(b.get("limit", BuildingDB.CRATES[b["kind"]]))
		return "FULL: %d of %d" % [crate_total(b), size] if crate_total(b) >= size else "READY: %d of %d" % [crate_total(b), size]
	if b["kind"] == "chute" and chutes_before(cell, b) >= BuildingDB.MAX_CHUTES:
		return "FAULT: the slope ran out. Use a conveyor after %d chutes." % BuildingDB.MAX_CHUTES
	var items: Array = items_of(b)
	if b.get("halt", false):
		return "HELD: a machine interface keeps it still"
	if b["kind"] == "route_gate" and int(b.get("route", 0)) == 0:
		return "WAITING: ROUTE is 0, no board has told it where to" if not items.is_empty() else "EMPTY"
	var next: Array[Vector2i] = outs(cell, b, items[0][0] if not items.is_empty() else "")
	if b["kind"] == "splitter" and not items.is_empty(): # an engine beside it never was a way out
		var ways: Array[Vector2i] = next.filter(func(n: Vector2i) -> bool: return accepts(n, items[0][0], cell, false))
		next = ways if not ways.is_empty() else next
	var ahead: Vector2i = session.covers.get(next[0], next[0]) if not next.is_empty() else cell
	if next.is_empty() or not session.buildings.has(ahead):
		return "OPEN END: nothing %s to receive items" % ("to the right" if not next.is_empty() and next[0] != cell + BuildingDB.dir_of(b["rot"]) else "ahead")
	if not items.is_empty() and int(items[0][1]) >= FULL:
		return "OUTPUT BLOCKED: %s ahead cannot take more %s" % [
			BuildingDB.display_name(session.buildings[ahead]["kind"]).to_lower(), ItemDB.item_name(items[0][0]).to_lower()]
	if b["kind"] == "hopper" and items.is_empty():
		var back: Vector2i = cell - BuildingDB.dir_of(b["rot"])
		if not session.buildings.has(back) or not (BuildingDB.is_crate(session.buildings[back]["kind"]) or BuildingDB.is_station(session.buildings[back]["kind"])):
			return "NO SOURCE: needs a crate or machine behind it"
		return "WAITING FOR INPUT: nothing behind it that the machine ahead can use"
	if speed_now(cell) == 0:
		return "WAITING FOR POWER: the belt stands still"
	return "MOVING" if not items.is_empty() else "EMPTY"


## What a mover of this kind would be joined to at a free cell, in words: [does it lead somewhere, text].
func joins(cell: Vector2i, kind: String, rot: int) -> Array:
	var b: Dictionary = {"kind": kind, "rot": rot}
	var to: Vector2i = BuildingDB.ahead_of(cell, b)
	var ahead: Vector2i = session.covers.get(to, to)
	var takes: bool = false
	var text: String = "nothing ahead yet"
	if session.buildings.has(ahead):
		var a: Dictionary = session.buildings[ahead]
		var i: Dictionary = BuildingDB.INFO[a["kind"]]
		if BuildingDB.MOVERS.has(a["kind"]):
			takes = BuildingDB.ahead_of(ahead, a) != cell
		elif EraEight.FEEDS.has(a["kind"]):
			takes = cell == BuildingDB.beyond(ahead, a, int(a["rot"]) + 2)
		else:
			takes = BuildingDB.is_crate(a["kind"]) or BuildingDB.is_station(a["kind"]) or i.has("fire") or i.has("motion")
		text = ("leads into the %s" if takes else "the %s takes nothing from this side") % BuildingDB.display_name(a["kind"]).to_lower()
	var givers: Array = []
	for d in 4:
		var n: Vector2i = cell + BuildingDB.DIRS[d]
		n = session.covers.get(n, n)
		if n == ahead or not session.buildings.has(n) or givers.has(n):
			continue
		var g: Dictionary = session.buildings[n]
		if (BuildingDB.MOVERS.has(g["kind"]) or BuildingDB.is_station(g["kind"])) and BuildingDB.ahead_of(n, g) == cell or kind == "hopper" and d == (rot + 2) % 4 and store_of(n) != null:
			givers.append(n)
	return [takes, text + (", takes from the " + " and the ".join(givers.map(func(n: Vector2i) -> String: return BuildingDB.display_name(session.buildings[n]["kind"]).to_lower())) if not givers.is_empty() else "")]
