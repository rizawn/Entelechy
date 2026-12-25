extends "res://tests/plant_case.gd"
## Every machine recipe of the game is made once in its real machine, driven, watered and fired
## as a player would do it. Checks speed, buffers and that nothing appears or goes missing.

const FAST: float = 120.0 # rpm held at the shaft by the test


func _pad(kind: String, c: Vector2i, rot: int = 0) -> void:
	var base: int = BuildingDB.INFO[kind].get("base", 0)
	if base > 0:
		for cell: Vector2i in BuildingDB.cells_of(c, {"kind": kind, "rot": rot}):
			bm.add_part("heavy_foundation", cell, 0, 0, 8.0)


## Runs one recipe in an existing machine. Returns seconds it took, or -1.
func _make(c: Vector2i, id: String) -> float:
	var r: Dictionary = RecipeDB.RECIPES[id]
	var b: Dictionary = s.buildings[c]
	var set_to: Dictionary = Processing.set_recipe(s, c, id)
	check(set_to["ok"], "%s can be chosen: %s" % [id, set_to["reason"]])
	if Orders.takes(b["kind"]):
		eq(Orders.add(s, c, id, 1), "", "%s can be ordered" % id)
	var e: Dictionary = s.crusher_entry(c)
	for item: String in r["in"]:
		eq(Processing.put(e, item, int(r["in"][item])), int(r["in"][item]), "%s takes %s" % [id, item])
	e["host"] = b
	if r.has("litres"):
		b["water"] = float(r["litres"])
	if BuildingDB.INFO[b["kind"]].has("fit"):
		b["fit"] = true
	var electric: bool = (BuildingDB.INFO[b["kind"]].get("burns", ["coal"]) as Array).is_empty() # test_era3_works and test_era4_world give those current
	if r.has("heat") and not electric:
		var fuel: String = BuildingDB.INFO[b["kind"]].get("burns", ["coal"])[0]
		Logistics.stoke(b, fuel, 10)
		check(Logistics.fuel_count(b) > 0, "%s burns %s" % [b["kind"], fuel])
	var made: Dictionary = {}
	var on: Callable = func(cell: Vector2i, item: String, n: int) -> void:
		if cell == c:
			made[item] = int(made.get(item, 0)) + n
	sim.produced.connect(on)
	var t: float = 0.0
	while made.is_empty() and t < 400.0:
		for _i in 30:
			if r.has("heat"):
				if electric:
					b["fuel"] = float(EraThree.el_of(b["kind"])["store"])
				sim.advance(MechSim.TICK)
			else:
				if BuildingDB.INFO[b["kind"]].has("watts"):
					b["steam"] = PlantSim.capacity(b, "steam")
					sim.advance(MechSim.TICK)
					continue
				var runs: int = Processing.step(s, e, FAST, 1)
				if runs > 0:
					sim.finished(c, runs)
		t += 0.5
	sim.produced.disconnect(on)
	note("recipe", id, made == r["out"] and (e["in"] as Dictionary).is_empty(), "%s instead of %s" % [made, r["out"]])
	eq(made, r["out"], "%s gives what its page says" % id)
	eq(e["in"], {}, "%s uses up what it takes" % id)
	var got: Dictionary = (e["out"] as Dictionary).duplicate()
	if not (r["out"] as Dictionary).has("ash"):
		got.erase("ash")
	eq(got, r["out"], "%s holds the product and nothing else" % id)
	if r.has("litres"):
		near(b["water"], 0.0, 0.001, "%s uses its water" % id)
	return t if not made.is_empty() else -1.0


func _every_machine_recipe(part: int) -> void:
	var by: Dictionary = {}
	for id: String in RecipeDB.RECIPES:
		var at: String = RecipeDB.RECIPES[id]["at"]
		if not RecipeDB.by_hand(id) and at != RecipeDB.SITE and not RecipeDB.RECIPES[id].has("vein"):
			(by.get_or_add(at, []) as Array).append(id)
	var n: int = 0
	var slow: Array = []
	var kinds: Array = by.keys()
	for k in range(part, kinds.size(), 4):
		var kind: String = kinds[k]
		var c: Vector2i = Vector2i(0, 0)
		if kind.contains("alternator") or not BuildingDB.is_kind(kind):
			check(false, "%s is no machine" % kind)
			continue
		_pad(kind, c)
		_put(kind, c.x, c.y)
		for id: String in by[kind]:
			var t: float = _make(c, id)
			n += 1
			if t > 90.0:
				slow.append("%s %.0f s" % [id, t])
		s.crushers.erase(c)
		bm.remove(c)
	print("  AUDIT recipes made in machines: %d, longer than 90 s: %s" % [n, slow])
	check(n > 20, "a quarter of them: %d" % n)
	eq(slow, [], "none takes longer than a minute and a half")


func test_machine_recipes_one() -> void:
	_every_machine_recipe(0)


func test_machine_recipes_two() -> void:
	_every_machine_recipe(1)


func test_machine_recipes_three() -> void:
	_every_machine_recipe(2)


func test_machine_recipes_four() -> void:
	_every_machine_recipe(3)


## The iron line from ore to a rolled plate, with only what the earlier machine gave.
func test_ore_to_steel_plate() -> void:
	var bag: Dictionary = {"iron_ore": 24, "limestone": 6, "coal": 24}
	for step: Array in [["industrial_kiln", "kiln_coke", 1], ["ore_crusher", "crush_iron_fast", 6], ["ore_washer", "iron_concentrate", 0], ["ore_crusher", "crushed_limestone", 0], ["blast_furnace", "cast_iron", 2], ["steel_furnace", "steel_ingot", 2], ["rolling_mill", "steel_plate", 3]]:
		var id: String = step[1]
		if not RecipeDB.RECIPES.has(id):
			check(false, "no recipe %s" % id)
			continue
		var r: Dictionary = RecipeDB.RECIPES[id]
		var kind: String = r["at"]
		_pad(kind, Vector2i.ZERO)
		_put(kind, 0, 0)
		var runs: int = 99
		for item: String in r["in"]:
			runs = mini(runs, int(bag.get(item, 0)) / int(r["in"][item]))
		check(runs > 0, "%s: the line has what it needs out of %s" % [id, bag])
		for _i in mini(runs, 4 if int(step[2]) == 0 else int(step[2])):
			_make(Vector2i.ZERO, id)
			for item: String in r["in"]:
				bag[item] = int(bag[item]) - int(r["in"][item])
			for item: String in r["out"]:
				bag[item] = int(bag.get(item, 0)) + int(r["out"][item])
			s.crusher_entry(Vector2i.ZERO)["out"].clear()
		s.crushers.erase(Vector2i.ZERO)
		bm.remove(Vector2i.ZERO)
	check(int(bag.get("steel_plate", 0)) >= 1, "steel plate at the end: %s" % bag)


## Concentrate, coke and limestone in a crate, steel in another: steam arms do all of the carrying and stoking.
func test_metal_line_works_by_itself() -> void:
	for x in range(-1, 13):
		for z in range(-4, 6):
			bm.add_part("heavy_foundation", Vector2i(x, z), 0, 0, 8.0)
	var ore: Vector2i = _put("steel_crate", 0, 0)
	s.buildings[ore]["items"] = {"iron_concentrate": 24, "coke": 40, "crushed_limestone": 6}
	var blast: Vector2i = _put("blast_furnace", 4, 0)
	Processing.set_recipe(s, blast, "cast_iron")
	var steel: Vector2i = _put("steel_furnace", 8, 0)
	Processing.set_recipe(s, steel, "steel_ingot")
	var side: Vector2i = _put("steel_crate", 8, -3)
	s.buildings[side]["items"] = {"coke": 20, "crushed_limestone": 8}
	var slag: Vector2i = _put("steel_crate", 4, 4)
	var last: Vector2i = _put("steel_crate", 11, 0)
	for a: Array in [[2, 0, 2, 2, -1, 1], [6, 0, 2, 6, -1, 1], [4, 3, 3, 3, 3, 0], [8, -1, 3, 7, -1, 0], [10, 0, 2, 10, -1, 1]]: # arm, its boiler
		_put("steam_inserter", a[0], a[1], a[2])
		var b: Dictionary = s.buildings[_put("boiler", a[3], a[4], a[5])]
		b.merge({"water": 20.0, "heat": 240000.0}, true)
		Logistics.stoke(b, "coal", 10)
	s.buildings[Vector2i(4, 3)]["filter"] = "slag"
	_run(900.0)
	var got: Dictionary = Logistics.crate_items(s.buildings[last])
	print("  AUDIT metal line, 15 minutes: %s at the end, %s beside the blast furnace, left %s; blast %s, steel %s" % [got, Logistics.crate_items(s.buildings[slag]), Logistics.crate_items(s.buildings[ore]), sim.diagnose(blast), sim.diagnose(steel)])
	eq(int(got.get("steel_ingot", 0)), 24, "all of the iron became steel")


func test_fires_only_burn_what_they_may() -> void:
	_pad("blast_furnace", Vector2i.ZERO)
	var c: Vector2i = _put("blast_furnace", 0, 0)
	eq(Logistics.stoke(s.buildings[c], "coal", 5), 0, "coal is no fuel for a blast furnace")
	check(Logistics.stoke(s.buildings[c], "coke", 5) > 0, "coke is")
	check(BuildingDB.FUELS["coke"] > BuildingDB.FUELS["coal"], "and gives more heat")
	_put("stone_furnace", 4, 0)
	check(Processing.set_recipe(s, Vector2i(4, 0), "cast_iron")["ok"] == false, "no cast iron in a stone furnace")


func test_foundry_needs_frame_and_sand() -> void:
	var c: Vector2i = _put("foundry", 0, 0)
	Processing.set_recipe(s, c, "gear_casting")
	var e: Dictionary = s.crusher_entry(c)
	Processing.put(e, "cast_iron", 2)
	Processing.put(e, "foundry_sand", 2)
	Logistics.stoke(s.buildings[c], "coke", 5)
	_run(40.0)
	eq(int(e["out"].get("gear_casting", 0)), 0, "nothing without a casting frame")
	check(PlantText.diagnose(sim, c).to_lower().contains("casting frame"), "and it says so: %s" % PlantText.diagnose(sim, c))
	s.buildings[c]["fit"] = true
	_run(90.0)
	eq(int(e["out"].get("gear_casting", 0)), 2, "two gears from two pieces of iron")
	eq(int(e["out"].get("foundry_waste", 0)), 2, "with their burnt sand")


## Machines wait instead of losing anything: no input, full output, taken away in the middle of a run.
func test_blocked_and_interrupted_machines_keep_everything() -> void:
	var c: Vector2i = _put("fastener_machine", 0, 0)
	Processing.set_recipe(s, c, "cut_anchor")
	var e: Dictionary = s.crusher_entry(c)
	Processing.put(e, "steel_rod", 5)
	e["out"] = {"anchor_bolt": Processing.BUFFER_MAX - 1}
	for _i in 600:
		Processing.step(s, e, FAST, 1)
	eq(e["in"], {"steel_rod": 5}, "a full tray takes no steel")
	e["out"].clear()
	for _i in 40:
		Processing.step(s, e, FAST, 1)
	var before: Dictionary = Processing.contents(e)
	_reload()
	e = s.crusher_entry(c)
	eq(Processing.contents(e), before, "half a run is saved with its material")
	for _i in 3000:
		Processing.step(s, e, FAST, 1)
	eq(e["out"], {"anchor_bolt": 20}, "five rods give twenty anchor bolts")
