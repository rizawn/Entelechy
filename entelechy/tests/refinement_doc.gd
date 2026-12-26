extends SceneTree
## Writes the tables of 1.0.1 out of the data of the game: docs/refinement/MINING_DRILLS.md and PRODUCTION_CHAINS.md.
##   godot --headless --path <game> -s res://tests/refinement_doc.gd -- <file with the MEASURED lines of test_drills.gd and test_drill_rates.gd and the COMBO lines of test_starters.gd>

const OUT: String = "../docs/refinement/"
## Goods whose way from the ground is written out.
const CHAINS: PackedStringArray = ["iron_plate", "steel_plate", "copper_wire", "gears", "conveyor", "steam_drill", "cement", "wet_concrete", "ic_nand", "microcontroller", "plc_cpu", "sixaxis_robot", "extraction_station"]


func _initialize() -> void:
	var log: String = FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0])
	_drills(log)
	_templates(log)
	_chains()
	quit()


func _write(name: String, lines: PackedStringArray) -> void:
	var f: FileAccess = FileAccess.open(ProjectSettings.globalize_path("res://") + OUT + name, FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	print(name, " ", lines.size(), " lines")


## Every template on every device it is offered for, as test_starters.gd found it.
func _templates(log: String) -> void:
	var out: PackedStringArray = ["device,template,name,language,level,settings_read,benches_run,tests_run,faults,result"]
	var count: Dictionary = {}
	var good: int = 0
	for l: String in log.split("\n"):
		if not l.begins_with("COMBO "):
			continue
		var w: PackedStringArray = l.strip_edges().split(" ")
		var ok: bool = w[7] == "0" and int(w[4]) > 0
		good += int(ok)
		count[w[2]] = int(count.get(w[2], 0)) + 1
		out.append('%s,%s,"%s",%s,%d,%s,%s,%s,%s,%s' % [w[2], w[1], Starters.of(w[1])["name"], w[3], Starters.of(w[1])["level"], w[4], w[5], w[6], w[7], "FAIL" if not ok else "PASS" if int(w[5]) > 0 else "PASS (same program and bench as another device)"])
	_write("PROGRAM_TEMPLATE_AUDIT.csv", out)
	print("TEMPLATES devices %d, with three or more %d, templates %d, combinations %d, good %d" % [Starters.devices().size(), Array(Starters.devices()).filter(func(k: String) -> bool: return int(count.get(k, 0)) >= 3).size(), Starters.all().size(), out.size() - 1, good])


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
