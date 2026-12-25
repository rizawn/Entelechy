extends "res://tests/plant_case.gd"
## Custom worlds, the laboratory and the challenges: what they change, what they keep, and what may not leave them.


func test_every_rule_changes_the_world() -> void:
	var usual: GameSession = GameSession.create_new(42, GameSession.MODE_SURVIVAL)
	var own: GameSession = GameSession.create_new(42, GameSession.MODE_CUSTOM, {"ore": 5.0, "hand": 4.0, "load": 0.5, "wear": 0.0, "start": 2.0})
	check(not own.is_creative(), "goods are earned")
	eq(Quests.tier(own), int(Quests.ENDS[1]) + 1, "it starts after Era 1.5")
	var a: WorldGen = usual.make_gen()
	var b: WorldGen = own.make_gen()
	var seen: int = 0
	for x in range(-6, 7):
		for z in range(-6, 7):
			var one: Array = a.fields_in(Vector2i(x, z))
			var two: Array = b.fields_in(Vector2i(x, z))
			eq(two.size(), one.size(), "the same places")
			for n in one.size():
				near(two[n]["store"][0], one[n]["store"][0] * 5.0, 5.0, "five times")
				eq(two[n]["quality"], one[n]["quality"], "of the same ore")
				seen += 1
	check(seen > 5, "%d fields" % seen)
	near(a.height(55.0, 40.0), b.height(55.0, 40.0), 0.0001, "the land is the same")
	_world(own)
	var saw: Vector2i = Vector2i(0, 0)
	s.inventory.add("sawmill", 1)
	_put("sawmill", 0, 0)
	s.crusher_entry(saw)["in"] = {"wood": 9}
	near(sim.load_of(saw), float(Processing.recipe_of(s.crusher_entry(saw))["load"]) * 0.5, 0.001, "half the force")
	var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(s.to_payload())))
	check(r["ok"], r["error"])
	eq(r["session"].rules, own.rules, "it keeps its rules")
	var bad: Dictionary = s.to_payload()
	bad["rules"] = {"ore": 1000.0}
	check(not GameSession.from_payload(bad)["ok"], "no other values")
	bad["rules"] = {"gold": 1.0}
	check(not GameSession.from_payload(bad)["ok"], "no other rules")
	eq(GameSession.create_new(1, GameSession.MODE_SURVIVAL, {"ore": 5.0}).rules, WorldRules.usual(), "survival has no rules of its own")


func test_the_laboratory_is_level_and_empty() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_LAB), false)
	check(s.is_creative(), "machines cost nothing")
	near(cm.gen.height(0.0, 0.0), cm.gen.height(90.0, 120.0) if cm.gen.river_distance(90.0, 120.0) > 120.0 else 2.0, 0.001, "level")
	near(cm.gen.height(-300.0, 200.0), 2.0, 0.001, "as far as one sees")
	for x in range(-4, 5):
		check(cm.gen.chunk_resources(Vector2i(x, 2)).is_empty() and cm.gen.fields_in(Vector2i(x, 2)).is_empty(), "nothing grows or lies there")
	check(cm.gen.river_distance(150.0, 0.0) < 1.0, "but there is a river")


func test_fixtures_hold_a_machine_and_do_not_leave() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_LAB))
	var crank: Vector2i = _put("crank", -3, 0)
	_put("junction", -2, 0)
	var saw: Vector2i = _put("sawmill", -1, 0)
	var sink: Vector2i = _put("crate_small", 0, 0)
	var src: Vector2i = _put("crate_small", -1, -2)
	_put("hopper", -1, -1, 1)
	for x: Array in [[crank, {"k": "drive"}], [src, {"k": "source", "item": "wood"}], [sink, {"k": "sink"}]]:
		var f: Variant = Fixtures.read(x[1], s.buildings[x[0]]["kind"])
		check(f != null, "%s" % x[1])
		bm.configure(x[0], "fixture", f)
	_run(60.0)
	check(int(s.buildings[sink]["fixture"]["n"]) > 5, "a line under test runs: %s; %s" % [sim.diagnose(sink), sim.diagnose(saw)])
	eq(Logistics.crate_items(s.buildings[src])["wood"], 60, "the source stays full")
	check(sim.diagnose(sink).begins_with("TEST FIXTURE"), "and says what it is")
	eq(Fixtures.read({"k": "drive"}, "sawmill"), null, "a saw does not turn by itself")
	eq(Fixtures.read({"k": "level", "p": 400}, "boiler"), null, "nothing above its scale")
	check(not MachineSettings.of(s, src)["props"].has("fixture"), "no copied setting carries it")
	check(not JSON.stringify(Blueprints.capture(s, Vector2i(-5, -4), Vector2i(3, 3), "x")).contains("fixture"), "nor a plan")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(s.to_payload()))
	var back: GameSession = GameSession.from_payload(saved)["session"]
	eq(back.buildings[src]["fixture"], {"k": "source", "item": "wood"}, "the laboratory keeps it")
	for mode: String in [GameSession.MODE_SURVIVAL, GameSession.MODE_CREATIVE, GameSession.MODE_CUSTOM]:
		saved["mode"] = mode
		var r: Dictionary = GameSession.from_payload(saved)
		check(r["ok"] and not (r["session"] as GameSession).buildings.values().any(func(b: Dictionary) -> bool: return b.has("fixture")), "%s has none" % mode)


func test_levels_and_readings_can_be_set() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_LAB))
	var tank: Vector2i = _put("water_tank", 0, 0)
	var boiler: Vector2i = _put("boiler", 4, 0)
	var feeler: Vector2i = _put("level_sensor", 8, 0)
	bm.configure(tank, "fixture", {"k": "level", "p": 25})
	bm.configure(boiler, "fixture", {"k": "level", "p": 50})
	_run(1.0)
	near(s.buildings[tank]["water"], PlantSim.capacity(s.buildings[tank], "water") * 0.25, 0.5, "a quarter full")
	near(PlantSim.pressure(s.buildings[boiler]), 0.5, 0.05, "half the pressure")
	near(ElSensors.volts(sim.plant, feeler, s.buildings[feeler], 10.0), 0.0, 0.001, "a sensor on nothing is silent")
	bm.configure(feeler, "fixture", {"k": "reading", "p": 75})
	near(ElSensors.volts(sim.plant, feeler, s.buildings[feeler], 10.0), 7.0, 0.001, "three quarters of 1 to 9 V")
	near(ElSensors.volts(sim.plant, feeler, s.buildings[feeler], 0.0), 0.0, 0.001, "still nothing without a supply")


func test_every_challenge_opens_and_is_not_done_by_itself() -> void:
	for id: String in Challenges.LIST:
		var c: GameSession = GameSession.create_new(42, GameSession.MODE_CHALLENGE, {"id": id})
		check(not c.is_creative() and Quests.tier(c) > Quests.TIERS.size(), "%s: known, but not free" % id)
		for item: String in Challenges.LIST[id]["goods"]:
			check(ItemDB.is_item(item), "%s: %s" % [id, item])
		var have: Dictionary = {}
		for slot: Variant in c.inventory.slots:
			if slot != null:
				have[slot[0]] = int(have.get(slot[0], 0)) + int(slot[1])
		for b: Dictionary in c.buildings.values():
			for item: String in b.get("items", {}):
				have[item] = int(have.get(item, 0)) + int(b["items"][item])
		for item: String in Challenges.depot(id):
			check(int(have.get(item, 0)) >= mini(Challenges.depot(id)[item], 1), "%s: %s lies there" % [id, item])
		var r: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(c.to_payload())))
		if check(r["ok"], "%s: %s" % [id, r["error"]]):
			eq(r["session"].challenge["id"], id, "it comes back")
		_world(c)
		_run(3.0)
		eq(Challenges.watch(sim, 1000.0), "", "%s is not done without work" % id)
		check(not PlanBook.unlocked(s, Challenges.LIST[id]["from"][0]), "the book's layout stays closed")


func test_a_challenge_looks_at_what_was_made() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_CHALLENGE, {"id": "plate"}))
	var want: float = Challenges.LIST["plate"]["aims"][0][2]
	s.count_stat("crafted:steel_plate", 500)
	s.inventory.add("steel_plate", 50)
	eq(Challenges.watch(sim, 1.0), "", "plates in the bag do not count")
	sim.stats.made["steel_plate"] = PackedFloat32Array(range(29).map(func(_n: int) -> float: return want))
	eq(Challenges.watch(sim, 1.0), "", "not long enough")
	sim.stats.made["steel_plate"].append(want)
	s.play_seconds = 1200.0
	check(Challenges.watch(sim, 1.0).contains("20 minutes"), "five minutes above the rate")
	eq(Challenges.watch(sim, 1.0), "", "said once")
	_reload()
	near(s.challenge["done"], 1200.0, 0.1, "and kept")
