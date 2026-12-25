class_name Crafting
extends RefCounted
## Making things by hand. Recipes live in RecipeDB; this applies them to a session.


## at: the benches the player stands at.
static func check(session: GameSession, id: String, at: Array = RecipeDB.BENCHES) -> Dictionary:
	if not RecipeDB.has(id):
		return _no("Unknown recipe")
	var r: Dictionary = RecipeDB.RECIPES[id]
	if not RecipeDB.by_hand(id):
		return _no("Made by a %s" % RecipeDB.station_name(id).to_lower())
	if session.is_creative():
		return _no("Creative mode: everything is free, no crafting needed")
	if not Quests.unlocked_recipe(session, id):
		var stage: int = RecipeDB.stage(id)
		return _no("Locked: reach %s, %s" % [Quests.place_name(stage), Quests.TIERS[stage - 1]["name"]])
	if RecipeDB.BENCHES.has(r["at"]) and not at.has(r["at"]):
		return _no("Needs a %s within reach" % BuildingDB.display_name(r["at"]).to_lower())
	if r.has("needs") and not ItemDB.tool_or_better(r["needs"]).any(func(t: String) -> bool: return session.inventory.count(t) > 0):
		return _no("Needs a %s in your inventory" % ItemDB.item_name(r["needs"]).to_lower())
	if Bench.BY_HAND.has(id) and not session.stats.has("by_hand:" + id):
		return _no("Do this once with your own hands: look at the workbench and press E")
	var missing: Dictionary = {}
	for item: String in r["in"]:
		if session.inventory.count(item) < int(r["in"][item]):
			missing[item] = int(r["in"][item]) - session.inventory.count(item)
	if not missing.is_empty():
		return _no("Missing %s" % ItemDB.cost_text(missing))
	return {"ok": true, "reason": ""}


## All or nothing: the ingredients are spent only when the result fits.
static func craft(session: GameSession, id: String, at: Array = RecipeDB.BENCHES) -> Dictionary:
	var c: Dictionary = check(session, id, at)
	if not c["ok"]:
		return c
	var r: Dictionary = RecipeDB.RECIPES[id]
	var inv: Inventory = session.inventory
	var before: Array = inv.slots.duplicate(true)
	inv.spend(r["in"])
	if not inv.fits(r["out"]):
		inv.slots = before
		inv.changed.emit()
		return _no("No room in your inventory")
	for item: String in r["out"]:
		inv.add(item, int(r["out"][item]))
		session.count_stat("crafted:" + item, int(r["out"][item]))
		Designs.counted(session, item, int(r["out"][item]))
	session.dirty = true
	return c


## Recipes that a grid of item ids makes ("" = empty cell), row by row. A recipe with a pattern
## needs that pattern anywhere in the grid; the others need just their ingredients, one cell each.
static func match_grid(grid: PackedStringArray, width: int, at: Array) -> Array:
	var used: Dictionary = {}
	var lo: Vector2i = Vector2i(width, width)
	var hi: Vector2i = -Vector2i.ONE
	for i in grid.size():
		if grid[i] != "":
			used[grid[i]] = int(used.get(grid[i], 0)) + 1
			lo = lo.min(Vector2i(i % width, i / width))
			hi = hi.max(Vector2i(i % width, i / width))
	if used.is_empty():
		return []
	var rows: Array = []
	for y in range(lo.y, hi.y + 1):
		rows.append(Array(grid.slice(y * width + lo.x, y * width + hi.x + 1)))
	return RecipeDB.RECIPES.keys().filter(func(id: String) -> bool:
		var r: Dictionary = RecipeDB.RECIPES[id]
		if not RecipeDB.by_hand(id) or (RecipeDB.BENCHES.has(r["at"]) and not at.has(r["at"])):
			return false
		if r.has("grid"):
			return pattern(id) == rows
		return used.size() == (r["in"] as Dictionary).size() and used.values().max() == 1 and used.has_all((r["in"] as Dictionary).keys()))


## The pattern of a shaped recipe as rows of item ids, "" for a gap.
static func pattern(id: String) -> Array:
	var r: Dictionary = RecipeDB.RECIPES[id]
	return (r["grid"] as Array).map(func(row: String) -> Array:
		return Array(row.split("")).map(func(c: String) -> String: return r["key"].get(c, "")))


## Item ids that show a recipe in a grid of the given width.
static func layout(id: String, width: int) -> PackedStringArray:
	var out: PackedStringArray = []
	out.resize(width * width)
	var r: Dictionary = RecipeDB.RECIPES[id]
	if r.has("grid"):
		var rows: Array = pattern(id)
		for y in rows.size():
			for x in rows[y].size():
				out[y * width + x] = rows[y][x]
	else:
		for i in (r["in"] as Dictionary).size():
			out[i] = r["in"].keys()[i]
	return out


static func _no(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}
