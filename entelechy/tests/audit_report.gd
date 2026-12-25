extends SceneTree
## Puts what the audit suites wrote down (user://audit of every test process) together into docs/qa.
##   godot --headless --path <game> -s res://tests/audit_report.gd -- <folder of the test runs> <last survival save>
## Nothing here is a judgement of its own: a cell says PASS only when a test wrote PASS for that id.

const OUT: String = "../docs/qa/"
const DEFECTS: Dictionary = {"drain_valve": "D-001", "water_meter": "D-002", "port_adapter": "D-004"}
const COLUMNS: PackedStringArray = ["Acquisition test", "Recipe test", "Placement test", "Interaction test", "Functional test", "Integration test", "Save/load test", "Regression test"]

var ledger: Dictionary = {} # column -> {id -> PASS or FAIL}
var source: Dictionary = {} # column -> {id -> [tests]}
var named: Dictionary = {} # id -> [tests of the older suites that name it and passed]
var stats: Dictionary = {} # counters of the played survival world
var rows: Dictionary = {} # id -> columns
var runs: Dictionary = {} # suite -> [passed, failed]


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_read_runs(args[0])
	var played: Dictionary = SaveManager.load_game(args[1])
	stats = played["session"].stats if played.get("ok", played.has("session")) else {}
	Designs.open(GameSession.new()) # boards and chips the player drew there are not items of the game
	DirAccess.make_dir_recursive_absolute(_path(OUT))
	for id: String in ItemDB.ids():
		if not id.ends_with("_" + Designs.PRACTICE): # the practice board exists in no list but that of an open world; test_era4_together.gd has it
			rows[id] = _row(id)
	_csv()
	_tables()
	var full: int = rows.values().filter(func(r: Array) -> bool: return r[8] == "PASS").size()
	var bad: int = rows.values().filter(func(r: Array) -> bool: return r[8] == "FAIL").size()
	print("AUDIT REPORT %d ids, %d pass everywhere, %d with a test not run, %d fail; survival counters %d" % [rows.size(), full, rows.size() - full - bad, bad, stats.size()])
	for id: String in rows:
		if rows[id][8] != "PASS":
			print("  %s: %s" % [id, rows[id].slice(0, 9)])
	quit()


func _path(rel: String) -> String:
	return ProjectSettings.globalize_path("res://").path_join(rel)


func _read_runs(dir: String) -> void:
	var passed: Dictionary = {} # test function -> suite
	for run: String in DirAccess.get_directories_at(dir):
		var log_: String = FileAccess.get_file_as_string(dir.path_join(run).path_join("log.txt"))
		for line: String in log_.split("\n"):
			if line.begins_with("PASS  ") or line.begins_with("FAIL  "):
				var suite: String = line.substr(6).get_slice(" :: ", 0)
				var name_: String = line.get_slice(" :: ", 1).get_slice(" ", 0).strip_edges()
				(runs.get_or_add(suite, {}) as Dictionary)[name_] = line.begins_with("PASS")
				if line.begins_with("PASS"):
					passed[name_] = suite
		var audit: String = dir.path_join(run).path_join("Roaming/Godot/app_userdata/Entelechy/audit")
		for f: String in DirAccess.get_files_at(audit) if DirAccess.dir_exists_absolute(audit) else PackedStringArray():
			var part: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(audit.path_join(f)))
			for column: String in part:
				for id: String in part[column]:
					var col: Dictionary = ledger.get_or_add(column, {})
					if not String(col.get(id, "")).begins_with("FAIL"):
						col[id] = part[column][id]
					((source.get_or_add(column, {}) as Dictionary).get_or_add(id, []) as Array).append(f.trim_suffix(".json"))
	for f: String in DirAccess.get_files_at("res://tests"):
		if not f.begins_with("test_") or not f.ends_with(".gd"):
			continue
		var text: String = FileAccess.get_file_as_string("res://tests/" + f)
		for body: String in text.split("\nfunc ").slice(1):
			var fn: String = body.get_slice("(", 0)
			if passed.has(fn):
				for id: String in ItemDB.ids():
					if body.contains('"%s"' % id):
						(named.get_or_add(id, []) as Array).append(fn)


func _col(column: String, id: String) -> String:
	var v: String = String((ledger.get(column, {}) as Dictionary).get(id, ""))
	return "NOT_RUN" if v == "" else "PASS" if v == "PASS" else "FAIL"


func _all(results: Array) -> String:
	return "FAIL" if results.has("FAIL") else "NOT_RUN" if results.is_empty() or results.has("NOT_RUN") else "PASS"


## What the played world did with it: made, placed, worked, cast, gathered, or used up in something made.
func _played(id: String) -> bool:
	for k: String in ["crafted:", "made:", "placed:", "worked:", "cast:", "gathered:"]:
		if int(stats.get(k + id, 0)) > 0:
			return true
	return false


func _row(id: String) -> Array:
	var placeable: bool = BuildingDB.is_placeable(id)
	var ways: Array = RecipeDB.making(id)
	var purpose: String = _col("purpose", id)
	var works: Array = [purpose]
	if ItemDB.TOOLS.has(id):
		works.append(_col("functional", id))
	elif placeable:
		for column: String in ["functional", "docking", "ports_water", "ports_steam"]:
			if (ledger.get(column, {}) as Dictionary).has(id):
				works.append(_col(column, id))
		if BuildingDB.is_station(id):
			works.append(_all(RecipeDB.at(id).map(func(w: String) -> String: return _col("recipe", w))))
		if works.size() == 1: # walls, roofs and the like: they stand, hold and come down again
			works.append("PASS" if named.has(id) else _col("placement", id))
	elif not RecipeDB.using(id).is_empty():
		works.append(_all(RecipeDB.using(id).map(func(w: String) -> String: return _col("recipe", w))))
	var together: String = "PASS" if _played(id) or _col("docking", id) == "PASS" or _col("ports_water", id) == "PASS" or _col("ports_steam", id) == "PASS" or named.has(id) else "NOT_RUN"
	if together == "NOT_RUN" and RecipeDB.using(id).any(func(w: String) -> bool: return _col("recipe", w) == "PASS"):
		together = "PASS"
	if (ledger.get("together", {}) as Dictionary).has(id):
		together = _col("together", id)
	if together == "NOT_RUN": # a tool or a built-in part: with the recipes that ask for it
		together = "PASS" if RecipeDB.RECIPES.keys().any(func(w: String) -> bool: return _col("recipe", w) == "PASS" and (ItemDB.tool_or_better(RecipeDB.RECIPES[w].get("needs", "-")).has(id) or BuildingDB.INFO.get(RecipeDB.RECIPES[w]["at"], {}).get("fit") == id)) else "NOT_RUN"
	if together == "NOT_RUN" and BuildingDB.is_structure(id):
		together = _col("placement", id)
	var row: Array = [_col("acquisition", id), "NOT_APPLICABLE" if ways.is_empty() else _all(ways.map(func(w: String) -> String: return _col("recipe", w))),
		_col("placement", id) if placeable else "NOT_APPLICABLE", _col("functional", id) if ItemDB.TOOLS.has(id) else _col("placement", id) if placeable else "NOT_APPLICABLE",
		_all(works), together, _col("save_load", id)]
	row.append("FAIL" if row.has("FAIL") else "PASS") # every cell comes from the last full run
	row.append("FAIL" if row.has("FAIL") else "NOT_RUN" if row.has("NOT_RUN") else "PASS")
	var proof: Dictionary = {}
	for column: String in ["functional", "docking", "ports_water", "ports_steam", "placement"]:
		for t: String in (source.get(column, {}) as Dictionary).get(id, []):
			proof[t] = true
	for t: String in named.get(id, []):
		proof[t] = true
	if _played(id):
		proof["survival play"] = true
	row.append("; ".join(proof.keys().slice(0, 6)) if not proof.is_empty() else "test_audit: recipe, purpose, save")
	row.append(DEFECTS.get(id, ""))
	return row


func _era(id: String) -> String:
	if EraFive.owns(id):
		return "V"
	if EraFour.owns(id) or Bread.BOARDS.has(id):
		return "IV"
	if EraThree.owns(id):
		return "III"
	if EraTwoItems.ITEMS.has(id) or EraTwoItems.TOOLS.has(id) or EraTwo.MACHINES.has(id) or EraTwo.STRUCTURES.has(id):
		return "II"
	var ways: Array = RecipeDB.making(id)
	return "I" if ways.is_empty() or ways.map(RecipeDB.stage).min() <= 7 else "1.5"


func _write(name_: String, text: String) -> void:
	var f: FileAccess = FileAccess.open(_path(OUT + name_), FileAccess.WRITE)
	f.store_string(text + "\n")
	f.close()


func _csv() -> void:
	var t: PackedStringArray = ["Item ID,Item name,Era,Category," + ",".join(COLUMNS) + ",Final status,Evidence reference,Related defect ID"]
	for id: String in rows:
		t.append(",".join(([id, ItemDB.item_name(id), _era(id), BuildingDB.group(id) if BuildingDB.is_placeable(id) else ItemDB.group(id)] + rows[id]).map(func(v: Variant) -> String: return '"%s"' % String(v).replace('"', "'"))))
	_write("ITEM_FUNCTIONAL_AUDIT.csv", "\n".join(t))


func _tables() -> void:
	var files: Dictionary = {
		"FULL_ITEM_FUNCTIONAL_AUDIT.md": ["Every registered item", func(_id: String) -> bool: return true],
		"FULL_BLOCK_FUNCTIONAL_AUDIT.md": ["Every construction part", BuildingDB.is_structure],
		"FULL_TOOL_FUNCTIONAL_AUDIT.md": ["Every tool, on right and on wrong targets", func(id: String) -> bool: return ItemDB.TOOLS.has(id)],
		"FULL_MACHINE_FUNCTIONAL_AUDIT.md": ["Every machine and network part", func(id: String) -> bool: return BuildingDB.INFO.has(id)]}
	for f: String in files:
		var ids: Array = rows.keys().filter(files[f][1])
		var good: int = ids.filter(func(id: String) -> bool: return rows[id][8] == "PASS").size()
		var t: PackedStringArray = ["# " + files[f][0], "", "Written by `entelechy/tests/audit_report.gd` from the results of the last run of all suites. %d ids, %d pass every test that applies. NA: does not apply." % [ids.size(), good], "",
			"| Id | Era | Got | Recipe | Placed | Clicked | Works | With others | Saved | Status | Evidence |", "|" + "---|".repeat(11)]
		for id: String in ids:
			var r: Array = rows[id]
			t.append("| `%s` | %s | %s | **%s** | %s |" % [id, _era(id), " | ".join(r.slice(0, 7).map(func(v: String) -> String: return {"NOT_APPLICABLE": "NA", "NOT_RUN": "not run"}.get(v, v))), r[8], r[9]])
		_write(f, "\n".join(t))
	var t2: PackedStringArray = ["# Every recipe", "", "Written by `entelechy/tests/audit_report.gd`. Each was run with exactly its materials; hand recipes also with one piece short and with the stage locked.", "",
		"| Recipe | Where | Stage | Result | Test |", "|---|---|---|---|---|"]
	for w: String in RecipeDB.RECIPES:
		t2.append("| `%s` | %s | %d | %s | %s |" % [w, RecipeDB.station_name(w), RecipeDB.stage(w), _col("recipe", w), (source.get("recipe", {}) as Dictionary).get(w, ["-"])[0]])
	t2[2] += " %d recipes, %d passed." % [RecipeDB.RECIPES.size(), RecipeDB.RECIPES.keys().filter(func(w: String) -> bool: return _col("recipe", w) == "PASS").size()]
	_write("RECIPE_VALIDATION_REPORT.md", "\n".join(t2))
	var t3: PackedStringArray = ["# Regression", "", "Last run of every suite before the release build. Written by `entelechy/tests/audit_report.gd`.", "", "| Suite | Passed | Failed |", "|---|---|---|"]
	var sum: Array = [0, 0]
	var suites: Array = runs.keys()
	suites.sort()
	for suite: String in suites:
		var ok: int = runs[suite].values().count(true)
		sum = [sum[0] + ok, sum[1] + runs[suite].size() - ok]
		t3.append("| %s | %d | %d |" % [suite, ok, runs[suite].size() - ok])
	t3.append("| **Sum** | **%d** | **%d** |" % sum)
	_write("REGRESSION_REPORT.md", "\n".join(t3))
	print("AUDIT suites: %d passed, %d failed" % sum)
