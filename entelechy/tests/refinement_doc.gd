extends SceneTree
## Writes the tables of 1.0.1 out of the data of the game: docs/refinement/MINING_DRILLS.md and PRODUCTION_CHAINS.md.
##   godot --headless --path <game> -s res://tests/refinement_doc.gd -- <file with the MEASURED lines of test_drills.gd and test_drill_rates.gd>

const OUT: String = "../docs/refinement/"
## Goods whose way from the ground is written out.
const CHAINS: PackedStringArray = ["iron_plate", "steel_plate", "copper_wire", "gears", "conveyor", "steam_drill", "cement", "wet_concrete", "ic_nand", "microcontroller", "plc_cpu", "robot_arm", "extraction_station"]


func _initialize() -> void:
	_drills(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	_chains()
	quit()


func _write(name: String, lines: PackedStringArray) -> void:
	var f: FileAccess = FileAccess.open(ProjectSettings.globalize_path("res://") + OUT + name, FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	print(name, " ", lines.size(), " lines")


func _drills(log: String) -> void:
	var got: Dictionary = {}
	for l: String in log.split("\n"):
		if l.begins_with("MEASURED "):
			var w: PackedStringArray = l.strip_edges().split(" ")
			got[w[1]] = [" ".join(w.slice(2, w.size() - 4)).replace("_", " "), w[w.size() - 4], w[w.size() - 3]]
	var out: PackedStringArray = ["# The fifteen drills", "", "Written by `tests/refinement_doc.gd` out of the data of the game. The rates of the plan (8 to 600 a minute) were kept as they are.", "",
		"*Measured*: pieces a minute on iron ore, calculated for quality 1.0, in a simulated minute by `test_drills.gd` (steam and 400 V in the housing, energy kept up) and `test_drill_rates.gd` (a real engine, battery, alternator or oil unit on the shaft). A drill with a shaft follows its speed: what is faster or slower than the table gives more or less.", "",
		"| Tier | Drill | Opens with | Nominal a minute | Measured | driven by | at rpm (table) | Layers | Store | Speaks to a controller |", "|---|---|---|---|---|---|---|---|---|---|"]
	for kind: String in Drills.TIERS:
		var m: Array = got.get(kind, ["-", "NOT TESTED", "-"])
		var info: Dictionary = BuildingDB.INFO[kind]
		out.append("| %d | %s `%s` | %s | %.0f | %s | %s | %s (%.0f) | %s | %d | %s |" % [Drills.tier(kind), BuildingDB.display_name(kind), kind, _stage(kind), Drills.rate(kind), m[1], m[0], m[2], Drills.TIERS[kind][4],
			["surface", "surface, middle", "surface, middle, deep"][Drills.depth(kind) - 1], int(info.get("holds", 0)), "yes" if info.has("unit") else "no"])
	out.append_array(["", "## Recipes", ""])
	for kind: String in Drills.TIERS:
		var id: String = RecipeDB.making(kind)[0]
		var r: Dictionary = RecipeDB.RECIPES[id]
		out.append("- **%s**, at the %s: %s" % [BuildingDB.display_name(kind), ItemDB.item_name(r["at"]).to_lower() if ItemDB.is_item(r.get("at", "")) else "crafting grid", _goods(r["in"])])
	out.append_array(["", "## What each is for", ""])
	for kind: String in Drills.TIERS:
		out.append("- **%s**: %s" % [BuildingDB.display_name(kind), ItemDB.desc(kind)])
	_write("MINING_DRILLS.md", out)


func _stage(kind: String) -> String:
	for t: Dictionary in Quests.TIERS:
		if (t["unlocks"] as Array).has(kind):
			return t["name"]
	return "from the beginning"


func _goods(d: Dictionary) -> String:
	return ", ".join(d.keys().map(func(i: String) -> String: return "%s %s" % [d[i], ItemDB.item_name(i).to_lower()]))


func _chains() -> void:
	var out: PackedStringArray = ["# Production chains", "", "Written by `tests/refinement_doc.gd` out of the recipes: the way of a few goods from the ground up, each good once, always by the first recipe that makes it.", ""]
	for id: String in CHAINS:
		if not ItemDB.is_item(id):
			continue
		out.append_array(["## %s" % ItemDB.item_name(id), "", "| Good | Made at | Out of |", "|---|---|---|"])
		var open: Array = [id]
		var seen: Dictionary = {}
		while not open.is_empty():
			var i: String = open.pop_front()
			if seen.has(i):
				continue
			seen[i] = true
			var ways: Array = Array(RecipeDB.making(i)).filter(func(r: String) -> bool: return not RecipeDB.RECIPES[r].has("vein"))
			if ways.is_empty():
				out.append("| %s | in the wild, from a field or a well | |" % ItemDB.item_name(i))
				continue
			var r: Dictionary = RecipeDB.RECIPES[ways[0]]
			out.append("| %s | %s | %s |" % [ItemDB.item_name(i), ItemDB.item_name(r["at"]) if ItemDB.is_item(r.get("at", "")) else "by hand", _goods(r["in"])])
			open.append_array((r["in"] as Dictionary).keys())
		out.append("")
	_write("PRODUCTION_CHAINS.md", out)
