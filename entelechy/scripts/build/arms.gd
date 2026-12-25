class_name Arms
extends RefCounted
## Steam inserters: take one piece two cells ahead, swing, put it down beside or behind, swing back.
## The piece is in the gripper from the moment it left its place until the next place has it.
##
## Building fields: phase (WAIT over the pickup, CARRY, PLACE, BACK), cycle (seconds into the
## swing), held, drop (index of DROPS), reach (1 or 2), filter.

enum {WAIT, CARRY, PLACE, BACK}
const DROPS: Array[Vector2i] = [Vector2i(0, 1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(-1, 1)]
const DROP_NAMES: PackedStringArray = ["right", "left", "back", "back right"]
const SWING: float = 1.4 # seconds each way
const DT: float = 0.1

var logistics: Logistics = null
var plant: PlantSim = null
var cells: Array[Vector2i] = []


func _init(l: Logistics, p: PlantSim) -> void:
	logistics = l
	plant = p


func refresh() -> void:
	cells.clear()
	for c: Vector2i in logistics.session.buildings:
		if BuildingDB.like(logistics.session.buildings[c]["kind"]) == "steam_inserter":
			cells.append(c)
	cells.sort()


static func pickup(c: Vector2i, b: Dictionary) -> Vector2i:
	return c + BuildingDB.dir_of(b["rot"]) * int(b.get("reach", 2))


static func target(c: Vector2i, b: Dictionary) -> Vector2i:
	return c + BuildingDB.turned(DROPS[int(b.get("drop", 2))], b["rot"])


## What it lives on: steam, or joules that its cable has brought.
static func store_of(b: Dictionary) -> String:
	return EraThree.el_of(b["kind"]).get("into", "steam")


## Seconds each way.
static func time_of(b: Dictionary) -> float:
	return SWING if store_of(b) == "steam" else SWING * 0.5


func step() -> void:
	for c: Vector2i in cells:
		var b: Dictionary = logistics.session.buildings[c]
		match int(b.get("phase", WAIT)):
			WAIT:
				if b.get("halt", false): # what it already holds it still puts down
					continue
				var id: String = _grip(c, b)
				if id != "":
					b["held"] = id
					b["phase"] = CARRY
					b["cycle"] = 0.0
					logistics.session.dirty = true
			PLACE:
				var left: int = int(b.get("grip", 1))
				while left > 0 and logistics.give(target(c, b), b["held"], c):
					left -= 1
					b["grip"] = left
					b["sum_out"] = int(b.get("sum_out", 0)) + 1
					logistics.session.count_stat("arm_moves", 1)
				if left == 0:
					b.erase("held")
					b.erase("grip")
					b["phase"] = BACK
					b["cycle"] = 0.0
			_:
				var need: float = float(BuildingDB.INFO[b["kind"]]["watts"]) * DT
				if float(b.get(store_of(b), 0.0)) < need:
					continue # without power it stays exactly where it is
				if store_of(b) == "steam":
					plant.use_steam(b, need)
				else:
					b["heat"] = float(b["heat"]) - need
				b["cycle"] = float(b.get("cycle", 0.0)) + DT
				if float(b["cycle"]) >= time_of(b):
					b["cycle"] = 0.0
					b["phase"] = PLACE if int(b["phase"]) == CARRY else WAIT


## Takes one piece that the target has a use and room for. "" when there is none.
func _grip(c: Vector2i, b: Dictionary) -> String:
	if float(b.get(store_of(b), 0.0)) < 100.0:
		return ""
	var from: Vector2i = pickup(c, b)
	from = logistics.session.covers.get(from, from)
	var to: Vector2i = target(c, b)
	var store: Variant = logistics.store_of(from)
	if store != null:
		var ids: Array = store.keys()
		ids.sort()
		for id: String in ids:
			if b.get("filter", id) == id and logistics.accepts(to, id, c, true):
				var n: int = mini(3 if b["kind"] == "bulk_inserter" else 1, int(store[id]))
				Processing._change(store, id, -n)
				if n > 1:
					b["grip"] = n
				return id
	elif logistics.session.buildings.has(from) and BuildingDB.MOVERS.has(logistics.session.buildings[from]["kind"]):
		var items: Array = Logistics.items_of(logistics.session.buildings[from])
		for i in items.size():
			if int(items[i][1]) >= 200 and b.get("filter", items[i][0]) == items[i][0] and logistics.accepts(to, items[i][0], c, true):
				return items.pop_at(i)[0]
	return ""


## Whether something it may take lies where it takes from.
func sees(c: Vector2i, b: Dictionary) -> bool:
	var from: Vector2i = pickup(c, b)
	from = logistics.session.covers.get(from, from)
	var store: Variant = logistics.store_of(from)
	if store != null:
		return (store as Dictionary).has(b["filter"]) if b.has("filter") else not (store as Dictionary).is_empty()
	if not logistics.session.buildings.has(from) or not BuildingDB.MOVERS.has(logistics.session.buildings[from]["kind"]):
		return false
	return Logistics.items_of(logistics.session.buildings[from]).any(func(i: Array) -> bool: return b.get("filter", i[0]) == i[0])


## 0 over the pickup, 1 over the target, for the model.
static func swing(b: Dictionary) -> float:
	var t: float = smoothstep(0.0, time_of(b), float(b.get("cycle", 0.0)))
	return [0.0, t, 1.0, 1.0 - t][int(b.get("phase", WAIT))]


func diagnose(c: Vector2i) -> String:
	var b: Dictionary = logistics.session.buildings[c]
	if float(b.get(store_of(b), 0.0)) < 100.0:
		return "NO %s: the arm holds still until it comes back" % ("STEAM" if store_of(b) == "steam" else "CURRENT")
	match int(b.get("phase", WAIT)):
		WAIT:
			if b.get("halt", false):
				return "HELD: a machine interface does not let it take anything"
			if not logistics.session.buildings.has(logistics.session.covers.get(pickup(c, b), pickup(c, b))):
				return "NO SOURCE: nothing stands %d cells ahead" % int(b.get("reach", 2))
			if not logistics.session.buildings.has(logistics.session.covers.get(target(c, b), target(c, b))):
				return "NO TARGET: nothing stands to the %s" % DROP_NAMES[int(b.get("drop", 2))]
			return "WAITING FOR INPUT: nothing ahead that the target can use now"
		PLACE:
			return "OUTPUT BLOCKED: the target cannot take the %s" % ItemDB.item_name(b["held"]).to_lower()
	return "MOVING"
