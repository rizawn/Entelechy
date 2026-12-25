extends SceneTree
## Counts what is registered and how deep the recipes go, as tables for docs: -- <file to write>
## A recipe is as deep as the longest chain of recipes under it; wood, ore and the like are 0.

var _deep: Dictionary = {}


func _depth(id: String, seen: Array) -> int:
	if _deep.has(id):
		return _deep[id]
	if id in seen:
		return 9999
	var best: int = 9999
	for r: String in RecipeDB.making(id):
		var most: int = 0
		for x: String in RecipeDB.RECIPES[r]["in"]:
			most = maxi(most, _depth(x, seen + [id]))
		best = mini(best, most + 1)
	if RecipeDB.making(id).is_empty():
		best = 0
	if best < 9999 or seen.is_empty():
		_deep[id] = best
	return best


func _initialize() -> void:
	var out: PackedStringArray = ["# Inventory of 1.0.0", "", "Written by `entelechy/tests/inventory.gd` from the registries.", "", "| What | Number |", "|---|---|"]
	var goals: int = 0
	for t: Dictionary in Quests.TIERS:
		goals += (t["goals"] as Array).size()
	for row: Array in [["Items and placeable things", ItemDB.ids().size()], ["of these to place", ItemDB.placeables().size()], ["Recipes", RecipeDB.RECIPES.size()], ["Places where recipes are made", _places().size()], ["Stages", Quests.TIERS.size()], ["Goals", goals], ["Official circuits, BP-001 to BP-070", BlueprintBook.all().size()], ["Official plans, from BP-071", PlanBook.all().size()]]:
		out.append("| %s | %d |" % row)
	out.append_array(["", "## Items by group", "", "| Group | Number |", "|---|---|"])
	var groups: Dictionary = {}
	for id: String in ItemDB.ids():
		groups[ItemDB.group(id)] = int(groups.get(ItemDB.group(id), 0)) + 1
	for g: String in groups:
		out.append("| %s | %d |" % [g, groups[g]])
	var used: Dictionary = {}
	for r: String in RecipeDB.RECIPES:
		for id: String in RecipeDB.RECIPES[r]["in"]:
			used[id] = int(used.get(id, 0)) + 1
	var deep: Array = Array(ItemDB.ids())
	for id: String in deep:
		_depth(id, [])
	deep.sort_custom(func(a: String, b: String) -> bool: return _deep[a] > _deep[b])
	out.append_array(["", "## Longest chains", "", "Without a chain (would be a circle): %s." % (", ".join(deep.filter(func(id: String) -> bool: return _deep[id] >= 9999)) if _deep.values().has(9999) else "none"), "", "| Thing | Recipes one after another |", "|---|---|"])
	for id: String in deep.filter(func(x: String) -> bool: return _deep[x] < 9999).slice(0, 15):
		out.append("| %s | %d |" % [ItemDB.item_name(id), _deep[id]])
	var most: Array = used.keys()
	most.sort_custom(func(a: String, b: String) -> bool: return used[a] > used[b])
	out.append_array(["", "## Asked for most often", "", "| Thing | Recipes that need it |", "|---|---|"])
	for id: String in most.slice(0, 15):
		out.append("| %s | %d |" % [ItemDB.item_name(id), used[id]])
	out.append_array(["", "## The official blueprints one by one", "", "| Number | Name | Part | Settings | Tests |", "|---|---|---|---|---|"])
	for book: Dictionary in [BlueprintBook.all(), PlanBook.all()]:
		for id: String in book:
			var e: Dictionary = book[id]
			out.append("| %s | %s | %d | %d | %d |" % [id, e["name"], e["tier"], (e.get("params", {}) as Dictionary).size(), (e.get("tests", []) as Array).size()])
	var f: FileAccess = FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string("\n".join(out) + "\n")
	f.close()
	quit()


func _places() -> Dictionary:
	var d: Dictionary = {}
	for r: String in RecipeDB.RECIPES:
		d[RecipeDB.RECIPES[r]["at"]] = true
	return d
