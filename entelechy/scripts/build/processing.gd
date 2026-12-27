class_name Processing
extends RefCounted
## Runs recipes in machines. One entry of session.crushers per machine:
##   {state: native progress, recipe: id, done: standard pieces finished of this run,
##    in: {item: n}, out: {item: n}}
## A run takes all its inputs and gives all its outputs in the same instant, and only starts
## when both are possible, so a machine never holds half a product.

const BUFFER_MAX: int = 99
const NOBODY: Dictionary = {}


static func recipe_of(e: Dictionary) -> Dictionary:
	return RecipeDB.RECIPES[e["recipe"]]


static func has_inputs(e: Dictionary) -> bool:
	var need: Dictionary = recipe_of(e)["in"]
	for id: String in need:
		if int(e["in"].get(id, 0)) < int(need[id]):
			return false
	return true


## Pieces a movers may bring before they wait: more when one run takes many.
static func feed_limit(e: Dictionary, id: String) -> int:
	return clampi(int(recipe_of(e)["in"].get(id, 0)) * 2, BuildingDB.FEED_MAX, most(e, id))


## Pieces of one kind that find room in a machine.
static func limit(e: Dictionary) -> int:
	return BuildingDB.INFO.get((e.get("host", NOBODY) as Dictionary).get("kind", ""), NOBODY).get("holds", BUFFER_MAX)


## The largest pile of one thing inside a machine.
static func most(e: Dictionary, id: String) -> int:
	return maxi(limit(e), int(recipe_of(e)["in"].get(id, 0)))


static func has_room(e: Dictionary) -> bool:
	var r: Dictionary = recipe_of(e)
	if r.get("vein") == "earth": # what finds no room is tipped away
		return true
	var out: Dictionary = r["out"]
	var most_here: int = limit(e)
	for id: String in out:
		if int(e["out"].get(id, 0)) + int(out[id]) > most_here:
			return false
	return true


## Asked of every machine several times in every tick, so it looks nothing up twice.
static func can_work(e: Dictionary) -> bool:
	if e.get("spent", false) or int(e.get("left", 1)) <= 0:
		return false
	var r: Dictionary = RecipeDB.RECIPES[e["recipe"]]
	var need: Dictionary = r["in"]
	var has: Dictionary = e["in"]
	for id: String in need:
		if int(has.get(id, 0)) < int(need[id]):
			return false
	var host: Dictionary = e.get("host", NOBODY)
	return not r.has("lost") and not host.get("halt", false) and not host.get("loose", false) and has_room(e) and float(r.get("litres", 0.0)) <= float(host.get("water", 0.0))


## Litres one run takes out of the machine's own tank are there.
static func has_water(e: Dictionary) -> bool:
	return float(recipe_of(e).get("litres", 0.0)) <= float((e.get("host", {}) as Dictionary).get("water", 0.0))


## Takes the water of one run out of the machine's tank.
static func drink(session: GameSession, e: Dictionary) -> void:
	var litres: float = recipe_of(e).get("litres", 0.0)
	if litres > 0.0:
		e["host"]["water"] = maxf(0.0, float(e["host"]["water"]) - litres)
		session.ledger["used"] = float(session.ledger.get("used", 0.0)) + litres


## Advances one machine by native ticks. `dig` takes one hit out of the patch below a drill. Returns how many runs it finished.
static func step(session: GameSession, e: Dictionary, rpm: float, ticks: int, dig: Callable = Callable()) -> int:
	if rpm == 0.0 or not can_work(e):
		return 0
	var state: PackedInt64Array = e["state"]
	var next: PackedInt64Array = SimBridge.crusher_step(state, rpm, ticks)
	if next.size() != GameSession.CRUSHER_STATE_SIZE:
		return 0
	e["state"] = next
	e["done"] = int(e["done"]) + int(next[2]) - int(state[2])
	session.dirty = true
	var runs: int = 0
	while int(e["done"]) >= RecipeDB.work(e["recipe"]) and can_work(e) and (not dig.is_valid() or dig.call()):
		e["done"] = int(e["done"]) - RecipeDB.work(e["recipe"])
		runs += 1
		finish(e)
		drink(session, e)
	return runs


## One run: all inputs become all outputs.
static func finish(e: Dictionary) -> void:
	var r: Dictionary = recipe_of(e)
	for id: String in r["in"]:
		_change(e["in"], id, -int(r["in"][id]))
	for id: String in r["out"]:
		_change(e["out"], id, int(r["out"][id]) if r.get("vein") != "earth" else clampi(limit(e) - int(e["out"].get(id, 0)), 0, int(r["out"][id])))
		e["sum"] = int(e.get("sum", 0)) + int(r["out"][id]) # for whoever counts along, see ElGadgets
	if e.has("left"):
		e["left"] = int(e["left"]) - 1


static func _change(box: Dictionary, id: String, by: int) -> void:
	box[id] = int(box.get(id, 0)) + by
	if int(box[id]) == 0:
		box.erase(id)


static func takes(e: Dictionary, id: String) -> bool:
	return (recipe_of(e)["in"] as Dictionary).has(id)


static func put(e: Dictionary, id: String, amount: int, limit: int = 0) -> int:
	var n: int = mini(amount, (limit if limit > 0 else most(e, id)) - int(e["in"].get(id, 0))) if takes(e, id) else 0
	if n > 0:
		_change(e["in"], id, n)
	return maxi(n, 0)


static func take_out(e: Dictionary, id: String, amount: int) -> int:
	var n: int = mini(amount, int(e["out"].get(id, 0)))
	if n > 0:
		_change(e["out"], id, -n)
	return n


## Progress of the current run, 0..1.
static func progress(e: Dictionary) -> float:
	if recipe_of(e).has("heat"):
		return clampf(float(e.get("joule", 0.0)) / float(recipe_of(e)["heat"]), 0.0, 1.0)
	var full: int = SimBridge.crush_full()
	if full <= 0:
		return 0.0
	return clampf((int(e["done"]) + float(int(e["state"][1])) / full) / RecipeDB.work(e["recipe"]), 0.0, 1.0)


## Everything inside, inputs and outputs together.
static func contents(e: Dictionary) -> Dictionary:
	var all: Dictionary = (e["in"] as Dictionary).duplicate()
	for id: String in e["out"]:
		all[id] = int(all.get(id, 0)) + int(e["out"][id])
	return all


## Chooses another recipe. What is inside goes back to the player first, all or nothing.
static func set_recipe(session: GameSession, cell: Vector2i, id: String) -> Dictionary:
	var kind: String = session.buildings[cell]["kind"]
	if not RecipeDB.at(kind).has(id) or RecipeDB.RECIPES[id].has("vein"):
		return {"ok": false, "reason": "This machine cannot make that"}
	if not Quests.unlocked_recipe(session, id):
		return {"ok": false, "reason": "Locked: reach stage %d first" % RecipeDB.stage(id)}
	var e: Dictionary = session.crusher_entry(cell)
	if e["recipe"] == id:
		return {"ok": true, "reason": ""}
	if not session.is_creative():
		if not session.inventory.fits(contents(e)):
			return {"ok": false, "reason": "No room in your inventory for what is in the machine"}
		var back: Dictionary = contents(e)
		for item: String in back:
			session.inventory.add(item, int(back[item]))
	session.crushers.erase(cell)
	session.crusher_entry(cell)["recipe"] = id
	session.dirty = true
	return {"ok": true, "reason": ""}


## Why a machine with enough power does not work, "" when it could.
static func problem(e: Dictionary) -> String:
	if (e.get("host", {}) as Dictionary).get("loose", false):
		return "NOT CLAMPED: the clamp beside it is open"
	if (e.get("host", {}) as Dictionary).get("halt", false):
		return "HELD: a machine interface keeps it still. Its key can set it to work by hand."
	if recipe_of(e).has("lost"):
		return "DESIGN MISSING: nobody knows how to make this board. Read in the file of its design."
	if int(e.get("left", 1)) <= 0:
		return "NO ORDER: open it and tell it which board and how many"
	if e.get("spent", false) and recipe_of(e)["vein"] == "earth":
		return "LEVEL: nothing here stands above it any more. Open it to set another level."
	if e.get("spent", false):
		return "USED UP: this patch has nothing left. Move the drill to another one."
	if not has_room(e):
		for id: String in recipe_of(e)["out"]:
			if int(e["out"].get(id, 0)) + int(recipe_of(e)["out"][id]) > limit(e):
				return "OUTPUT BLOCKED: full, %d of %d %s. Collect it or lead it away." % [e["out"][id], limit(e), ItemDB.item_name(id).to_lower()]
	if not has_water(e):
		return "WAITING FOR FLUID: needs %d litres of water for a run. Pour a bucket in or lead a pipe to it." % int(recipe_of(e)["litres"])
	var missing: Dictionary = {}
	var need: Dictionary = recipe_of(e)["in"]
	for id: String in need:
		if int(e["in"].get(id, 0)) < int(need[id]):
			missing[id] = int(need[id]) - int(e["in"].get(id, 0))
	return "" if missing.is_empty() else "WAITING FOR INPUT: needs %s" % ItemDB.cost_text(missing)
