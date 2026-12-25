extends "res://tests/plant_case.gd"
## Era II mining, upgrades in place, line view, energy history and bottlenecks.


## Stands this drill on the nearest patch it accepts.
func _any_patch(kind: String) -> Vector2i:
	var old: GameSession = GameSession.create_new(42, GameSession.MODE_CREATIVE)
	for x in range(-9, 10):
		for z in range(-9, 10):
			old.deposits["skip_3"].append([x, z])
	_world(old, false)
	var veins: Array = RecipeDB.at(kind).map(func(id: String) -> String: return RecipeDB.RECIPES[id]["vein"])
	for z in range(-3, 4):
		for x in range(-3, 4):
			for r: Dictionary in Deposits.of_chunk(cm.gen, Vector2i(x, z), []):
				if not veins.has(r["kind"]):
					continue
				cm.load_all_around(r["pos"])
				var c: Vector2i = Vector2i(floori(r["pos"].x), floori(r["pos"].z))
				for rot in 4:
					if bm.check_place(kind, c, rot)["ok"]:
						_put(kind, c.x, c.y, rot)
						return c
	check(false, "%s finds a patch near the start" % kind)
	return Vector2i.ZERO


## The patches of worlds from before v1.0.1; the fields that came after them are in test_fields.
func test_drills_take_from_the_patch_and_stop() -> void:
	for kind: String in ["steam_drill", "industrial_drill", "quarry_machine"]:
		var c: Vector2i = _any_patch(kind)
		if not s.buildings.has(c):
			continue
		var e: Dictionary = s.crusher_entry(c)
		var r: Dictionary = Processing.recipe_of(e)
		var id: String = s.buildings[c].get("vein", "")
		check(id != "", "%s knows its patch" % kind)
		var before: int = cm.left(id, r["vein"])
		var runs: int = 0
		var out: String = (r["out"] as Dictionary).keys()[0]
		var made: int = 0
		for _i in 4000:
			if runs >= 5:
				break
			if BuildingDB.INFO[kind].has("watts"):
				s.buildings[c]["steam"] = PlantSim.capacity(s.buildings[c], "steam")
				sim.advance(MechSim.TICK)
				runs = before - cm.left(id, r["vein"])
			else:
				var n: int = Processing.step(s, e, 90.0, 1, sim._dig.bind(c))
				runs += n
				if n > 0:
					sim.finished(c, n)
		made = int(e["out"].get(out, 0))
		eq(before - cm.left(id, r["vein"]), runs, "%s: every run takes one hit from the patch" % kind)
		eq(made, runs * int(r["out"][out]), "%s: %d %s" % [kind, made, out])
		var text: String = "\n".join(PackedStringArray(Inspector.describe(s, sim, c)["lines"]))
		check(text.contains("Patch:") and text.contains("runs left"), "%s tells what is left: %s" % [kind, text])
		print("  AUDIT %s on %s: %d runs, %d left" % [kind, r["vein"], runs, cm.left(id, r["vein"])])
		cm.get_resource(id)["remaining"] = 1
		s.depleted[id] = 1
		for _i in 3000:
			if BuildingDB.INFO[kind].has("watts"):
				s.buildings[c]["steam"] = PlantSim.capacity(s.buildings[c], "steam")
				sim.advance(MechSim.TICK)
			else:
				Processing.step(s, e, 90.0, 1, sim._dig.bind(c))
		eq(int(e["out"].get(out, 0)), made + int(r["out"][out]), "%s: one hit left gives one run" % kind)
		check(sim.diagnose(c).contains("USED UP") or Processing.problem(e).contains("USED UP"), "%s says that the patch is used up" % kind)


func test_newer_part_takes_the_place_of_an_older_one() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_SURVIVAL))
	Quests.grant_legacy(s)
	s.inventory.slots.fill(null)
	for id: String in ["shaft_bearing", "steel_shaft", "crate", "steel_crate", "steam_engine", "industrial_engine"]:
		s.inventory.add(id, 1)
	_put("shaft_bearing", 0, 0, 1)
	_put("crate", 2, 0)
	s.buildings[Vector2i(2, 0)]["items"] = {"ore": 200}
	check(bm.place("steel_shaft", Vector2i.ZERO, 0)["ok"], "over the old shaft")
	eq(s.buildings[Vector2i.ZERO], {"kind": "steel_shaft", "rot": 1}, "it keeps its direction")
	eq([s.inventory.count("shaft_bearing"), s.inventory.count("steel_shaft")], [1, 0], "the old one is back in the bag")
	check(bm.place("steel_crate", Vector2i(2, 0), 0)["ok"], "a bigger crate")
	eq(Logistics.crate_total(s.buildings[Vector2i(2, 0)]), 200, "nothing falls out")
	check(not bm.place("crate", Vector2i(2, 0), 0)["ok"], "never back to an older one this way")
	_put("steam_engine", 6, 0)
	check(not bm.place("industrial_engine", Vector2i(6, 0), 0)["ok"], "an engine of another size does not fit")
	eq(s.inventory.count("industrial_engine"), 1, "and is not lost")
	for i in Inventory.SIZE:
		s.inventory.slots[i] = ["stone_axe", 1]
	s.inventory.slots[0] = ["steel_crate", 2]
	check(bm.remove(Vector2i(6, 0))["ok"] == false, "full bag")
	_put_free("crate", 4, 4)
	check(String(bm.place("steel_crate", Vector2i(4, 4), 0)["reason"]).contains("room"), "no room for the old crate")
	eq(s.inventory.count("steel_crate"), 2, "nothing is spent")


func _put_free(kind: String, x: int, z: int) -> void:
	s.buildings[Vector2i(x, z)] = {"kind": kind, "rot": 0}
	s.index_covers()
	bm._spawn(Vector2i(x, z))


func test_line_view_and_history_show_real_values() -> void:
	var boiler: Vector2i = _boiler(-6, 0)
	_put("steam_pipe", -5, 0)
	var crank: Vector2i = _put("steam_crank", -4, 0)
	_put("load", -3, 0)
	_put("water_tank", 2, 2)
	_run(31.0)
	var steam: Dictionary = PlantLines.of(sim.plant, "steam")
	check(steam.has(boiler) and steam.has(crank), "boiler and crank are in the steam view")
	check((steam[boiler][1] as Array).has(Vector2i(-5, 0)), "joined to the pipe")
	eq(PlantLines.of(sim.plant, "water").has(Vector2i(2, 2)), true, "the tank in the water view")
	eq(PlantLines.of(sim.plant, "wire"), {}, "no current here")
	var h: Dictionary = sim.stats.history
	check((h["steam used"] as PackedFloat32Array).size() >= 2, "a value every ten seconds")
	var mean: float = 0.0
	for v: float in h["steam used"]:
		mean += v * 10.0
	check(mean > 0.0 and mean <= float(s.ledger["steam_used"]) + 1.0, "as much as the books say: %.0f of %.0f J" % [mean, s.ledger["steam_used"]])
	for _i in 100:
		sim.stats.sample()
	eq((sim.stats.history["steam used"] as PackedFloat32Array).size(), FactoryStats.SAMPLES, "never more than ten minutes")


func test_bottlenecks_name_the_cause() -> void:
	var kiln: Vector2i = _put("industrial_kiln", 0, 0)
	Processing.set_recipe(s, kiln, "kiln_brick")
	Processing.put(s.crusher_entry(kiln), "clay", 12)
	_put("boiler", 4, 0)
	_run(1.0)
	var text: String = "\n".join(sim.stats.bottlenecks())
	check(text.contains("no fire"), "a cold kiln: %s" % text)
	check(text.contains("LOW WATER"), "an empty boiler: %s" % text)
	Logistics.stoke(s.buildings[kiln], "coal", 5)
	_run(5.0)
	check(not "\n".join(sim.stats.bottlenecks()).contains("Industrial kiln has"), "a burning kiln is no bottleneck")
