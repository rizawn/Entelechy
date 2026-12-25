class_name Orders
extends RefCounted
## What a machine that works by the order still has to make: a board, its revision and how many. The machine takes
## its parts one board at a time and only when all of them are there, so an order that is called off costs nothing
## and gives back what lies ready. In session.crushers:
##   left: boards still to make;  of: how many were asked for;  queue: [[recipe, how many], ...] that come after

const MOST: int = 200 # boards in one order
const QUEUE: int = 8


static func takes(kind: String) -> bool:
	return BuildingDB.INFO.has(kind) and BuildingDB.INFO[kind].has("orders")


## Every board that may be ordered here: recipe ids.
static func all(s: GameSession, kind: String) -> Array:
	return RecipeDB.at(kind).filter(func(r: String) -> bool: return Quests.unlocked_recipe(s, r))


## "" or why not.
static func add(s: GameSession, cell: Vector2i, recipe: String, many: int) -> String:
	if not RecipeDB.at(s.buildings[cell]["kind"]).has(recipe):
		return "This machine cannot make that"
	if many < 1 or many > MOST:
		return "1 to %d boards in one order" % MOST
	var e: Dictionary = s.crusher_entry(cell)
	if (e.get_or_add("queue", []) as Array).size() >= QUEUE:
		return "%d orders wait already" % QUEUE
	e["queue"].append([recipe, many])
	next(s, e)
	s.dirty = true
	return ""


## Starts the next order when there is none running.
static func next(s: GameSession, e: Dictionary) -> void:
	if int(e.get("left", 0)) > 0 or (e.get("queue", []) as Array).is_empty():
		return
	var x: Array = e["queue"].pop_front()
	if not RecipeDB.has(x[0]): # its design is gone
		return
	if e["recipe"] != x[0]:
		e["recipe"] = x[0]
		e["done"] = 0
		(e["state"] as PackedInt64Array).fill(0)
		_give_back(e)
	e["left"] = x[1]
	e["of"] = x[1]
	s.dirty = true


## What the running board does not need comes out again.
static func _give_back(e: Dictionary) -> void:
	for id: String in e["in"].keys():
		if not Processing.takes(e, id):
			Processing._change(e["out"], id, int(e["in"][id]))
			e["in"].erase(id)


## Calls off the running order (-1) or one that waits.
static func cancel(s: GameSession, cell: Vector2i, i: int) -> void:
	var e: Dictionary = s.crusher_entry(cell)
	if i >= 0:
		(e.get("queue", []) as Array).remove_at(i)
	else:
		e["left"] = 0
		e["done"] = 0
		(e["state"] as PackedInt64Array).fill(0)
		for id: String in e["in"].keys():
			Processing._change(e["out"], id, int(e["in"][id]))
			e["in"].erase(id)
	s.dirty = true


## After so many runs of the machine.
static func finished(s: GameSession, e: Dictionary, runs: int) -> void:
	s.count_stat("order_boards", runs)
	if int(e.get("left", 0)) <= 0:
		if int(e.get("of", 0)) >= 5:
			s.count_stat("orders_done", 1)
		next(s, e)


## What it still wants for the next board: {item: how many are missing}.
static func missing(e: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var need: Dictionary = Processing.recipe_of(e)["in"]
	for id: String in need:
		if int(e["in"].get(id, 0)) < int(need[id]):
			out[id] = int(need[id]) - int(e["in"].get(id, 0))
	return out


# ---------------------------------------------------------------- save

static func write(e: Dictionary, row: Dictionary) -> void:
	for k: String in ["left", "of", "queue"]:
		if e.has(k):
			row[k] = e[k].duplicate(true) if e[k] is Array else e[k]


static func read(e: Dictionary, into: Dictionary, kind: String) -> String:
	if not takes(kind):
		return ""
	for k: String in ["left", "of"]:
		var n: Variant = GameSession._int_in(e.get(k, 0), 0, MOST)
		if n == null:
			return "order out of range"
		into[k] = n
	into["queue"] = []
	for x: Variant in e.get("queue", []) if e.get("queue", []) is Array else []:
		if not x is Array or x.size() != 2 or not x[0] is String or GameSession._int_in(x[1], 1, MOST) == null or into["queue"].size() >= QUEUE:
			return "invalid order"
		if RecipeDB.at(kind).has(x[0]):
			into["queue"].append([x[0], int(x[1])])
	return ""
