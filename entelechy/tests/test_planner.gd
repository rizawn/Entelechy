extends "res://tests/plant_case.gd"
## The planner against the factory, the history of goods, settings given on, and what the overlays say.


func _saw() -> Vector2i:
	_put("crank", -3, 0)
	_put("junction", -2, 0)
	var saw: Vector2i = _put("sawmill", -1, 0)
	_put("crate_small", 0, 0)
	sim.set_crank_driven(Vector2i(-3, 0), true)
	return saw


func test_every_good_can_be_planned_and_circles_end() -> void:
	var circles: int = 0
	for id: String in RecipeDB._index("out"):
		var p: Dictionary = FactoryStats.plan(id, 10.0, 60.0)
		circles += (p["circles"] as Array).size()
		for step: Dictionary in p["steps"]:
			check(int(step["machines"]) >= 1 and is_finite(step["runs"]), "%s: %s" % [id, step["recipe"]])
	print("  goods that go into themselves somewhere: %d" % circles)


func test_another_way_can_be_chosen() -> void:
	var item: String = ""
	for id: String in RecipeDB._index("out"):
		if FactoryStats.ways(id).size() > 1:
			item = id
			break
	var ways: Array = FactoryStats.ways(item)
	eq(FactoryStats.plan(item, 6.0, 60.0)["steps"].any(func(x: Dictionary) -> bool: return x["recipe"] == ways[0]), true, "the usual way of %s" % item)
	var other: Dictionary = FactoryStats.plan(item, 6.0, 60.0, {item: ways[1]})
	check(other["steps"].any(func(x: Dictionary) -> bool: return x["recipe"] == ways[1]) and not other["steps"].any(func(x: Dictionary) -> bool: return x["recipe"] == ways[0]), "the other way")
	var bought: Dictionary = FactoryStats.plan(item, 6.0, 60.0, {item: ""})
	check(bought["steps"].is_empty(), "brought in: nothing to make")
	near(bought["raw"][item], 6.0, 0.001, "all of it from elsewhere")


func test_the_plan_is_held_against_what_stands() -> void:
	var saw: Vector2i = _saw()
	var recipe: String = s.crusher_entry(saw)["recipe"]
	var made: String = RecipeDB.product(recipe)
	_run(5.0)
	s.crusher_entry(saw)["in"] = {"wood": 99}
	_run(60.0)
	var p: Dictionary = FactoryStats.plan(made, 1000.0, 60.0)
	var a: Dictionary = sim.stats.against(p)
	var row: Dictionary = a["steps"].filter(func(x: Dictionary) -> bool: return x["recipe"] == recipe)[0]
	eq(row["stand"], 1, "one saw")
	near(row["does"], sim.stats.measured(saw), 0.001, "measured")
	near(row["can"], sim.stats.possible(saw), 0.001, "and possible are two numbers")
	check(a["share"] < 1.0 and a["first"] == recipe, "1000 a minute are too many for it: %.3f, %s" % [a["share"], a["first"]])
	sim.set_crank_driven(Vector2i(-3, 0), false)
	_run(20.0)
	a = sim.stats.against(p)
	eq(a["steps"][0]["cell"], saw, "which machine")
	check(a["steps"][0]["why"] != "", "and why it stands: " + a["steps"][0]["why"])
	near(a["share"], 0.0, 0.001, "nothing without speed")


func test_history_is_measured_and_bounded() -> void:
	var saw: Vector2i = _saw()
	s.crusher_entry(saw)["in"] = {"wood": 99}
	_run(35.0)
	var made: String = RecipeDB.product(s.crusher_entry(saw)["recipe"])
	var row: PackedFloat32Array = sim.stats.made[made]
	check(row.size() >= 1 and FactoryStats.now_and_mean(row)[1] > 0.0, "%s" % row)
	check(sim.stats.used.has("wood"), "and what went in")
	for _i in 200:
		sim.stats.sample()
	check(not sim.stats.made.has(made), "forgotten after ten empty minutes")
	eq(FactoryStats.now_and_mean([]), [0.0, 0.0], "nothing measured yet")


func test_settings_are_given_on_without_what_is_inside() -> void:
	var a: Vector2i = _put("crusher", 5, 5)
	var b: Vector2i = _put("crusher", 9, 5)
	Processing.set_recipe(s, a, "gravel")
	s.crusher_entry(a)["in"] = {"stone": 9}
	s.crusher_entry(a)["progress"] = 0.5
	var from: Dictionary = MachineSettings.of(s, a)
	check(MachineSettings.give(bm, sim.plant, b, from)["ok"], "set alike")
	eq(s.crusher_entry(b)["recipe"], "gravel", "the recipe")
	check((s.crusher_entry(b)["in"] as Dictionary).is_empty() and float(s.crusher_entry(b).get("progress", 0.0)) == 0.0, "but nothing in it")
	eq(s.crusher_entry(a)["in"], {"stone": 9}, "the first keeps its own")
	check(not MachineSettings.give(bm, sim.plant, _put("sawmill", 5, 9), from)["ok"], "a saw cannot make gravel")
	var x: Vector2i = _put("crate_small", 13, 5)
	var y: Vector2i = _put("crate_small", 13, 8)
	bm.configure(x, "limit", 30)
	Logistics.crate_items(s.buildings[x])["stone"] = 7
	check(MachineSettings.give(bm, sim.plant, y, MachineSettings.of(s, x))["ok"], "a crate")
	eq([s.buildings[y].get("limit"), Logistics.crate_total(s.buildings[y])], [30, 0], "its limit, not its stones")


func test_survival_cannot_win_goods_by_it() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_SURVIVAL))
	s.inventory.add("crusher", 2)
	for t in Quests.TIERS.size():
		for g: Array in Quests.TIERS[t]["goals"]:
			s.goals[Quests.goal_key(t + 1, g[0])] = true
	var a: Vector2i = _put("crusher", 5, 5)
	var b: Vector2i = _put("crusher", 9, 5)
	Processing.set_recipe(s, a, "gravel")
	s.crusher_entry(b)["in"] = {"ore": 4}
	var had: int = s.inventory.count("ore")
	check(MachineSettings.give(bm, sim.plant, b, MachineSettings.of(s, a))["ok"], "set")
	eq(s.inventory.count("ore"), had + 4, "what was in it comes back, once")


func test_overlays_say_what_the_simulation_says() -> void:
	var saw: Vector2i = _saw()
	_run(5.0)
	eq(StateOverlay.states(sim, [saw], false)[saw][1], StateOverlay.WAIT, "it waits: " + sim.diagnose(saw))
	s.crusher_entry(saw)["in"] = {"wood": 99}
	_run(5.0)
	eq(StateOverlay.states(sim, [saw], false)[saw][1], StateOverlay.GOOD, "it works: " + sim.diagnose(saw))
	eq(StateOverlay.states(sim, [saw], true), {}, "and is no bottleneck")
	Logistics.crate_items(s.buildings[Vector2i(0, 0)])["stone"] = 60 - Logistics.crate_total(s.buildings[Vector2i(0, 0)])
	s.crusher_entry(saw)["out"] = {"planks": 99}
	_run(1.0)
	var stuck: Array = StateOverlay.states(sim, [saw], true).get(saw, ["", null])
	eq(stuck[1], StateOverlay.BAD, "stuck: %s" % stuck[0])
	check(String(stuck[0]).contains("In front of it is the") and String(stuck[0]).contains("FULL"), "and where: %s" % stuck[0])
	bm.remove(Vector2i(0, 0))
	_run(0.2)
	var belt: Vector2i = _put("conveyor", 5, 0)
	check(sim.logistics.diagnose(belt).begins_with("OPEN END") and StateOverlay.way_color(sim.logistics, belt) == StateOverlay.BAD, "a belt to nowhere is red")
	_put("crate_small", 6, 0)
	eq(StateOverlay.way_color(sim.logistics, belt), StateOverlay.WAIT, "an empty one yellow")


func test_words_have_the_right_colour() -> void:
	for x: Array in [["OUTPUT BLOCKED: full", StateOverlay.BAD], ["WAITING FOR POWER: it wants 230 V", StateOverlay.WAIT], ["RUNS: 4 rungs", StateOverlay.GOOD], ["SENSOR MISSING: x", StateOverlay.BAD],
			["NO STEAM", StateOverlay.BAD], ["PICK bolt", StateOverlay.GOOD], ["RUNS BEHIND", StateOverlay.BAD], ["PROCESSING: 40 %", StateOverlay.GOOD], ["FAULT: PART: out of reach", StateOverlay.BAD]]:
		eq(StateOverlay.color_of(x[0]), x[1], x[0])


func test_the_inspector_tells_what_went_in_and_out() -> void:
	var saw: Vector2i = _saw()
	s.crusher_entry(saw)["in"] = {"wood": 99}
	_run(70.0)
	var said: String = Inspector.rates(sim, saw)
	check(said.contains("wood to") and said.contains("planks") and said.contains("busy") and said.contains("W at its shaft"), said)
	print("  ", said)


func test_a_program_goes_to_the_next_controller() -> void:
	var text: String = "switch AUTO \"Auto\"\nbit P\nP = AUTO"
	var a: Vector2i = _put("plc_cpu", 5, 5)
	sim.refresh()
	eq(sim.plant.boards.runs[a].deploy(text), "", "the first takes it")
	var b: Vector2i = _put("plc_cpu", 9, 5)
	sim.refresh()
	var r: Dictionary = MachineSettings.give(bm, sim.plant, b, MachineSettings.of(s, a))
	check(r["ok"], r["reason"])
	eq(s.buildings[b].get("text", ""), text, "the same program")
	check(not s.buildings[b].has("node") or s.buildings[b]["node"] != s.buildings[a].get("node", -1), "not the same address")
