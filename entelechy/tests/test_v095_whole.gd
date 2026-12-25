extends "res://tests/era5_case.gd"
## 0.9.5, what holds the eras together: goals that can be reached, plans that carry nonsense, and a line of old and
## new machines whose current fails in the middle of everything, saved and read at every step.

var _count: String = "" # all sources, for stats that somebody counts


func _sources(at: String) -> void:
	for f: String in DirAccess.get_files_at(at):
		if f.ends_with(".gd"):
			_count += FileAccess.get_file_as_string(at.path_join(f))
	for d: String in DirAccess.get_directories_at(at):
		_sources(at.path_join(d))


func test_every_goal_can_be_reached() -> void:
	_sources("res://scripts")
	var free: Dictionary = {}
	for t in Quests.TIERS.size():
		for id: String in Quests.TIERS[t]["unlocks"]:
			check(ItemDB.is_item(id) or BuildingDB.INFO.has(id), "stage %d unlocks %s" % [t + 1, id])
			free[id] = true
		for g: Array in Quests.TIERS[t]["goals"]:
			var stat: String = g[2]
			var what: String = stat.get_slice(":", 1)
			if what == "latex": # a tap gives it, no recipe
				continue
			if stat.get_slice(":", 0) in ["crafted", "made", "any"]:
				var ways: Array = RecipeDB.RECIPES.keys().filter(func(r: String) -> bool: return (RecipeDB.RECIPES[r]["out"] as Dictionary).has(what) and RecipeDB.stage(r) <= t + 1 and not RecipeDB.RECIPES[r].has("lost"))
				check(not ways.is_empty(), "goal %d.%s: nothing makes %s by then" % [t + 1, g[0], what])
				if stat.begins_with("crafted:"):
					check(ways.any(func(r: String) -> bool: return RecipeDB.by_hand(r) or RecipeDB.RECIPES[r]["at"] in RecipeDB.BENCHES), "goal %d.%s: %s is made by hand" % [t + 1, g[0], what])
			elif stat.begins_with("verified:"):
				check((PlanBook.has(what) or BlueprintBook.has(what)) and what in _count, "goal %d.%s names %s" % [t + 1, g[0], what])
			elif stat.begins_with("plan:"):
				check(Plans.SORTS.has(what), "goal %d.%s: sort %s" % [t + 1, g[0], what])
			elif stat.begins_with("research:") or stat.begins_with("gathered:") or stat in ["live", "made_board", "made_chip"]:
				pass
			else:
				check(_count.contains('count_stat("%s"' % stat) or _count.contains('"], "%s"' % stat) or _count.contains('", "%s"]' % stat) or _count.contains('else "%s"' % stat) or _count.contains('"%s"' % stat.get_slice(":", 0) + " +") or _count.contains('count_stat("%s:' % stat.get_slice(":", 0)), "goal %d.%s: nobody counts %s" % [t + 1, g[0], stat])


## Text out of a file may be anything. It is refused in words, soon, and nothing breaks.
func test_plans_that_carry_nonsense() -> void:
	var bad: Array = ["", "\n\n\n", "unit", "unit A", "unit A nothing", "= = =", "wire . .", "unit A plc\nX = ((((((((((((((((((((Y", "unit A robot\npick", "unit A lathe\nbar steel -5 0", "gear G steel teeth=0 module=0", "gear G steel teeth=99999999999 module=1e300",
		"cylinder C A B 0 0 0 mm", "pump P P P -1 l/min", "unit D drive\ngearbox 1:0 0 %", "join A A", "%s%d{}[]", "OS.execute(\"cmd\")", "place A crate 999999 -999999", "\u0000\u0001"]
	bad.append("(".repeat(Plans.TEXT))
	bad.append("X = A & B | C\n".repeat(Plans.TEXT / 14))
	bad.append("unit A plc\n".repeat(Plans.TEXT / 11))
	bad.append("a b 1:1 {x} \"".repeat(Plans.TEXT / 13))
	for sort: String in Plans.SORTS:
		var t0: int = Time.get_ticks_msec()
		for text: String in bad:
			var found: Dictionary = Plans.examine(sort, text, [{"n": "x", "x": "A=1 wait=1 B?1"}])
			check(not found["ok"], "%s: nonsense does not pass: %s" % [sort, text.left(40)])
			for x: String in ["=", "?", "wait=", "wait=999999999", "A?>", "=1 ?1 ~~~", "STAND.power=", "x*9999999"]:
				Plans.try(sort, Plans.FIRST[sort], x) if text == "" else null
		check(Time.get_ticks_msec() - t0 < 8000, "%s: refused soon: %d ms" % [sort, Time.get_ticks_msec() - t0])
		check(Plans.faults(sort, Plans.FIRST[sort]).is_empty(), "%s: what a new one begins with is right: %s" % [sort, Plans.faults(sort, Plans.FIRST[sort])])
	for raw: Variant in [{}, {"sort": "plc"}, {"sort": "x", "text": ""}, {"sort": "job", "text": "x".repeat(Plans.TEXT + 1)}, {"sort": 5, "text": 5}]:
		var g: GameSession = GameSession.create_new(1, GameSession.MODE_SURVIVAL)
		check(Designs.read({"d1": (raw as Dictionary).merged({"kind": "plan", "name": "n"})}, g) != "", "a design is refused: %s" % str(raw).left(40))
	var kept: Dictionary = Plans.read({"sort": "plc", "name": "n", "text": "x", "note": 5, "of": "BP-999", "v": [], "tests": [1, {"n": 1}], "revs": [1, {"n": "a"}, {"n": 2, "text": "y", "tests": null}]})
	eq([kept["of"], (kept["tests"] as Array).size(), (kept["revs"] as Array).size(), kept["next"]], ["", 0, 1, 3], "what is wrong inside is left out")


func _again() -> GameSession:
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	check(r["ok"], str(r.get("error", r.get("reason", ""))))
	return r.get("session")


## Every piece of steel of the line, wherever it is: stock, rods, misfits, in a hand or in the cut.
func _steel(g: GameSession, cells: Array) -> int:
	var n: int = 0
	for c: Vector2i in cells:
		var out: Dictionary = {}
		var b: Dictionary = g.buildings[c]
		if b.get("items") is Dictionary:
			out = b["items"]
		else:
			out = Logistics.contents(g, c)
		for id: String in ["steel_stock", "piston_rod", "misfit_part"]:
			n += int(out.get(id, 0))
	return n


func test_a_line_of_all_ages_without_current() -> void:
	_pad(-8, -8, 10, 8)
	var store: Vector2i = _put("crate", 2, -1)
	var lathe: Vector2i = _put("cnc_lathe", 2, 1)
	var arm: Vector2i = _put("sixaxis_robot", 0, 0) # a machine tool is loaded from the side
	s.buildings[store]["items"] = {"steel_stock": 5}
	s.crusher_entry(lathe)["recipe"] = "cnc_piston_rod"
	s.buildings[lathe]["bits"] = {"turning_tool": 0.0}
	bm.buildings_changed.emit()
	sim.refresh()
	var u: RobotUnit = sim.plant.boards.runs[arm]
	eq(u.deploy("arm sixaxis\nuse electric_gripper\nplace STOCK crate 2 -1\nplace LATHE any 2 1\nhome\nN:\npick STOCK steel_stock\nP:\nput LATHE\nhome\ngo N\nRECOVER:\nhome\nif HOLDS\ngo P\nend\ngo N"), "", "the arm feeds the lathe")
	u.core.s["tool"] = "electric_gripper"
	var line: Array = [store, lathe, arm]
	var made: Array = []
	for turn in 13: # current comes and goes, at another moment each time
		if sim.plant.boards.runs[lathe].stopped():
			sim.plant.boards.runs[lathe].serve("") # a click clears its alarm
		if u.core.s["fault"] != "":
			u.core.reset() # so does its button
		for _i in 20 + turn * 3 if turn < 12 else 1500:
			for c: Vector2i in [arm, lathe]:
				s.buildings[c]["heat"] = 1100.0 if turn % 3 != 2 else 0.0
			_go(0.1)
		s.to_payload() # machines write down what they hold
		eq(_steel(s, line), 5, "turn %d: five pieces, not one more or less: %s, %s" % [turn, u.state(), sim.plant.boards.runs[lathe].state()])
		var other: GameSession = _again()
		if other != null:
			eq(_steel(other, line), 5, "turn %d: also in the save" % turn)
		made.append(int(s.crusher_entry(lathe)["out"].get("piston_rod", 0)))
	check(made[-1] >= 1, "rods were made all the same: %s, %s, %s, %s" % [made, u.state(), sim.plant.boards.runs[lathe].state(), s.crusher_entry(lathe)])
