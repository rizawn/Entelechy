extends "res://tests/era5_case.gd"
## Each official blueprint all the way: copied, proved, laid out, ordered at the industrial electronics assembler with
## exactly the parts of its bill, put into a housing with current, saved and opened again. What happened is written to
## user://book for the audit of the release (blueprint_audit.gd).

const BOOK: String = "user://book"


func _five(from: int) -> void:
	_pad(0, 0, 2, 1)
	var m: Vector2i = _put("industrial_electronics_assembler", 0, 0)
	var bat: Vector2i = _battery(2, 8)
	for n in range(from, from + 5):
		_all_the_way("BP-%03d" % n, m, bat, n - from)


func _all_the_way(id: String, m: Vector2i, bat: Vector2i, nth: int) -> void:
	var did: Dictionary = {"made": "FAIL", "housed": "FAIL", "saved": "FAIL"}
	var own: String = SheetDesigns.from_official(s, id)
	if not check(SheetDesigns.freeze(s, own, SheetDesigns.examine(s.designs[own]["sheet"], s.designs[own]["tests"], own)) == 1, "%s passes its tests" % id):
		return _note(id, did)
	var b: Dictionary = SheetDesigns.board(s, own, 1)
	if not check(b.has("id"), "%s becomes a board: %s" % [id, b.get("why", "")]):
		return _note(id, did)
	var d: Dictionary = s.designs[b["id"]]
	check(Pcb.make_all(d["pcb"]), "%s finds room: %s" % [id, str(Pcb.check(d["pcb"])).left(200)])
	eq(SheetDesigns.compare_board(s, b["id"]), PackedStringArray(), "%s: copper joins what the drawing joins" % id)
	for t: Dictionary in SheetDesigns.test_board(s, b["id"]):
		check(t["ok"], "%s: the copper passes '%s': %s" % [id, t["n"], t["why"]])
	if not check(Designs.release(s, b["id"]), "%s is released" % id):
		return _note(id, did)
	# made with exactly its bill, one piece short first
	var item: String = "board_" + b["id"]
	var e: Dictionary = s.crusher_entry(m)
	e["out"] = {}
	eq(Orders.add(s, m, "make_" + b["id"], 1), "", "%s is ordered" % id)
	var need: Dictionary = RecipeDB.RECIPES["make_" + b["id"]]["in"]
	var parts: Dictionary = Pcb.bill(d["pcb"])
	for k: String in parts:
		check(int(need.get(k, 0)) >= int(parts[k]), "%s: %s is on the bill of the machine" % [id, k])
	for k: String in need:
		Processing.put(e, k, int(need[k]))
	var short: String = parts.keys()[0]
	e["in"][short] -= 1
	check(not Processing.can_work(e), "%s: not without its last %s" % [id, short])
	e["in"][short] += 1
	for _i in 900:
		var runs: int = Processing.step(s, e, 120.0, 3)
		if runs > 0:
			sim.finished(m, runs)
		if int(e["left"]) == 0:
			break
	did["made"] = "PASS" if check(int(e["out"].get(item, 0)) == 1 and e["in"].is_empty(), "%s: one board, nothing over, nothing missing: %s %s" % [id, e["out"], e["in"]]) else "FAIL"
	did["parts"] = parts.values().reduce(func(a: int, x: int) -> int: return a + x, 0)
	# in a housing with 24 V
	var h: Vector2i = _house(nth * 2 - 2, 4, bat)
	_on_board(h, item)
	_go(2.0)
	var run: ElHouse = _run_of(h)
	var sound: bool = check(run != null and run.fed(), "%s has current: %s" % [id, sim.diagnose(h)])
	sound = check(not (s.buildings[h]["live"] as Array).any(func(x: Dictionary) -> bool: return x.get("burnt", false)), "%s: nothing burnt" % id) and sound
	sound = check(float(s.buildings[h].get("took", 0.0)) > 0.0, "%s takes current" % id) and sound
	did["housed"] = "PASS" if sound else "FAIL"
	did["watts"] = snappedf(float(s.buildings[h].get("took", 0.0)), 0.001)
	# saved and opened again
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	if check(r["session"] != null, "a save with %s opens: %s" % [id, r.get("error", "")]):
		var back: GameSession = r["session"]
		var same: bool = eq(back.buildings[h].get("made", ""), item, "%s is still in its housing" % id)
		same = eq((back.buildings[h]["live"] as Array).size(), (s.buildings[h]["live"] as Array).size(), "%s with all its parts" % id) and same
		same = eq(JSON.stringify(back.designs[b["id"]]["pcb"]), JSON.stringify(d["pcb"]), "%s: the same copper" % id) and same
		same = check(not Designs.revision(own, 1).is_empty() and not Designs.revision(own, 1).get("old", false), "%s: its revision stands" % id) and same
		did["saved"] = "PASS" if same else "FAIL"
	Designs.open(s)
	_note(id, did)


func _note(id: String, did: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BOOK))
	var f: FileAccess = FileAccess.open("%s/%s.json" % [BOOK, id], FileAccess.WRITE)
	f.store_string(JSON.stringify(did))


func test_gates_all_the_way() -> void:
	_five(1)


func test_sums_and_choices_all_the_way() -> void:
	_five(6)


func test_memories_all_the_way() -> void:
	_five(11)


func test_interfaces_all_the_way() -> void:
	_five(16)


func test_controls_all_the_way() -> void:
	_five(21)


func test_a_works_all_the_way() -> void:
	_five(26)
