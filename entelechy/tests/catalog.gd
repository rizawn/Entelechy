extends SceneTree
## Writes docs/design/MECHANICAL_CONTENT_CATALOG.md from the registries the game itself reads.
##   godot --headless --path <game> -s res://tests/catalog.gd

const OUT: String = "../docs/design/MECHANICAL_CONTENT_CATALOG.md"


func _initialize() -> void:
	var ids: PackedStringArray = ItemDB.ids()
	var by_hand: int = RecipeDB.RECIPES.keys().filter(RecipeDB.by_hand).size()
	var t: PackedStringArray = ["# Mechanical content catalogue", "",
		"Written by `entelechy/tests/catalog.gd` from the game's registries. Do not edit by hand.", "",
		"%d items in all: %d materials, parts and tools, %d machines, %d construction pieces. %d recipes: %d by hand or at the workbench, %d in machines." % [
			ids.size(), ItemDB.ITEMS.size(), BuildingDB.INFO.size(), BuildingDB.STRUCTURES.size(), RecipeDB.RECIPES.size(), by_hand, RecipeDB.RECIPES.size() - by_hand],
		"", "Stage: when it opens in a survival world. Stages 1 to 7 are Era I, 8 to 13 are the phases A to F of Era 1.5, 14 to 21 are Era II, 22 to 28 are the phases A to G of Era III, 29 to 35 those of Era IV."]
	for g: String in ItemDB.GROUPS:
		if g in ["machine", "structure"]:
			continue
		_table(t, ItemDB.GROUP_NAMES[ItemDB.GROUPS.find(g)], ItemDB.ITEMS.keys().filter(func(id: String) -> bool: return ItemDB.group(id) == g))
	for g: String in BuildingDB.GROUPS:
		_table(t, g, Array(ItemDB.placeables()).filter(func(id: String) -> bool: return BuildingDB.group(id) == g))
	t.append_array(["", "## Recipes of the machines", "", "| Machine | Makes | From | Work |", "|---|---|---|---|"])
	for id: String in RecipeDB.RECIPES:
		var r: Dictionary = RecipeDB.RECIPES[id]
		if not RecipeDB.by_hand(id):
			t.append("| %s | %s | %s | %s |" % [BuildingDB.display_name(r["at"]), ItemDB.cost_text(r["out"]),
				ItemDB.cost_text(r["in"]) if not (r["in"] as Dictionary).is_empty() else "the ground (%s)" % r["vein"], "%d kJ of fire" % int(r["heat"] / 1000.0) if r.has("heat") else "steam, 400 W" if r["at"] == "steam_assembler" else "cast on the spot, 5 to 180 s of curing" if not r.has("load") else "%s N·m, %d turns of the shaft" % [r["load"], RecipeDB.work(id) * int(RecipeDB.REVS)]])
	var f: FileAccess = FileAccess.open(ProjectSettings.globalize_path("res://").path_join(OUT), FileAccess.WRITE)
	f.store_string("\n".join(t) + "\n")
	f.close()
	print(t[4])
	quit()


func _table(t: PackedStringArray, title: String, ids: Array) -> void:
	t.append_array(["", "## %s (%d)" % [title, ids.size()], "", "| Item | Stage | Made from | Where | What for |", "|---|---|---|---|---|"])
	for id: String in ids:
		var found: bool = ItemDB.RESOURCES.values().any(func(r: Dictionary) -> bool: return r["item"] == id or (r["extra"] as Dictionary).has(id))
		var ways: Array = [] if found else RecipeDB.making(id)
		var from: String = "gathered"
		if not ways.is_empty():
			from = ItemDB.cost_text(RecipeDB.RECIPES[ways[0]]["in"])
		var where: Dictionary = {} # each station once
		for w: String in ways:
			where[RecipeDB.station_name(w)] = true
		t.append("| %s | %s | %s | %s | %s |" % [ItemDB.item_name(id), str(RecipeDB.stage(ways[0])) if not ways.is_empty() else "1", from,
			", ".join(where.keys()) if not ways.is_empty() else "world", ItemDB.desc(id)])
