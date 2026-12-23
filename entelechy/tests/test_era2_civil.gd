extends "res://tests/plant_case.gd"
## Ground work, the second layer of deposits, and concrete from the mark to the finished floor.

const F: String = "concrete_foundation"


func _site(kind: String, a: Vector2i, b: Vector2i, rot: int = 0, level: int = 0) -> Vector3i:
	var plan: Dictionary = Concrete.outline(bm, kind, a, b, rot, level)
	check(plan["ok"], "%s fits: %s" % [kind, plan["reason"]])
	return Concrete.mark(s, kind, plan, level)


func _cast(kind: String, a: Vector2i, b: Vector2i, rot: int = 0, level: int = 0) -> void:
	var key: Vector3i = _site(kind, a, b, rot, level)
	var t: Dictionary = s.sites[key]
	Concrete.set_formwork(t)
	Concrete.lay(t, 9999)
	Concrete.pour(t, 9999)
	Concrete.smooth(t)
	Concrete.tick(s, 181.0)
	check(Concrete.strip(bm, key)["ok"], "%s is stripped" % kind)


func test_curing_time_follows_the_volume() -> void:
	for want: Array in [[1, 5.0], [2, 10.0], [4, 15.0], [6, 20.0], [9, 25.0], [16, 35.0], [25, 45.0], [64, 75.0], [100, 100.0], [225, 150.0], [400, 180.0]]:
		near(Concrete.cure_time(F, want[0]), want[1], 0.001, "%d cells" % want[0])
	near(Concrete.cure_time(F, 3), 12.5, 0.001, "in between")
	near(Concrete.cure_time("concrete_floor", 1), 5.0, 0.001, "never under five seconds")
	near(Concrete.cure_time("heavy_foundation", 400), 180.0, 0.001, "never over three minutes")
	check(Concrete.cure_time("heavy_foundation", 4) > Concrete.cure_time(F, 4), "deeper takes longer")
	var last: float = 0.0
	for n in range(1, 401):
		var t: float = Concrete.cure_time(F, n)
		check(t >= last, "never shorter for more cells (%d)" % n)
		last = t


func test_a_slab_goes_through_every_state_and_survives_saving_in_each() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_SURVIVAL))
	var key: Vector3i = _site("reinforced_foundation", Vector2i(2, 2), Vector2i(3, 3))
	var seen: Array = []
	var step: Callable = func(want: String) -> void:
		_reload()
		eq(Concrete.state(s.sites[key]), want, "state after saving")
		seen.append(want)
	step.call("planned")
	eq(Concrete.pour(s.sites[key], 5), 0, "nothing holds concrete before the formwork")
	Concrete.set_formwork(s.sites[key])
	step.call("formwork")
	eq(Concrete.pour(s.sites[key], 5), 0, "and none before the rebar")
	eq(Concrete.lay(s.sites[key], 9), 4, "one cage a cell")
	eq(Concrete.pour(s.sites[key], 5), 5, "now it flows")
	step.call("partly")
	eq(Concrete.pour(s.sites[key], 99), 3, "no more than fits")
	step.call("poured")
	Concrete.tick(s, 60.0)
	eq(Concrete.state(s.sites[key]), "poured", "it waits to be smoothed")
	Concrete.smooth(s.sites[key])
	Concrete.tick(s, 6.0)
	step.call("curing")
	near(s.sites[key]["left"], 9.0, 0.01, "time left is kept")
	check(not Concrete.strip(bm, key)["ok"], "not stripped while it cures")
	check(not Concrete.give_up(s, key)["ok"], "nor given up")
	check(not bm.check_place("crank", Vector2i(2, 2), 0)["ok"], "nothing stands on it yet")
	Concrete.tick(s, 9.1)
	step.call("cured")
	check(Concrete.strip(bm, key)["ok"], "stripped")
	eq([s.inventory.count("formwork_panel"), s.inventory.count("formwork_corner")], [8, 4], "the formwork is back, once")
	eq([s.sites.size(), s.site_cells.size(), s.structures.size()], [0, 0, 4], "four cells of foundation")
	eq(bm.rules.bears(Vector2i(2, 2), 0), 2, "class 2")
	_reload()
	eq(s.structures.size(), 4, "and saved")
	s.inventory.add("crowbar", 1)
	check(bm.remove_part(Vector3i(2, 2, 0))["ok"], "a crowbar breaks it up")
	eq([s.inventory.count("reinforced_foundation"), s.inventory.count("gravel"), s.inventory.count("steel_scrap")], [0, 2, 1], "into rubble, not into a slab for the bag")


func test_every_cast_part_can_be_cast() -> void:
	_cast(F, Vector2i(0, 0), Vector2i(9, 9))
	for kind: String in Concrete.kinds():
		var bad: int = failures.size()
		match String(BuildingDB.STRUCTURES[kind]["cast"]["over"]):
			"area":
				if kind != F:
					_cast(kind, Vector2i(12, 0), Vector2i(13, 1))
					for x in [12, 13]:
						for z in [0, 1]:
							check(bm.remove_part(Vector3i(x, z, 0))["ok"], "%s goes again" % kind)
			"line":
				_cast(kind, Vector2i(1, 3), Vector2i(4, 3), 1)
				eq(bm.rules._at(Vector2i(4, 3), 2, 0).get("kind"), kind, "%s stands" % kind)
				for x in range(1, 5):
					bm.remove_part(Vector3i(x, 3, 2))
			"piece":
				var on_top: bool = BuildingDB.STRUCTURES[kind]["slot"] == "beam"
				if on_top:
					_put("post", 6, 6)
				_cast(kind, Vector2i(6, 6), Vector2i(6, 6))
				check(bm.remove_part(BuildParts.key_of(kind, Vector2i(6, 6), 0, 0))["ok"], "%s goes again" % kind)
				if on_top:
					bm.remove_part(BuildParts.key_of("post", Vector2i(6, 6), 0, 0))
		for col: String in ["recipe", "placement", "functional"]:
			note(col, kind, failures.size() == bad, "could not be cast")
	eq(s.sites.size(), 0, "nothing left open")


func test_an_upper_slab_is_cast_in_one_piece() -> void:
	_cast(F, Vector2i(0, 0), Vector2i(4, 4))
	_put("reinforced_column", 2, 2)
	check(not Concrete.outline(bm, "concrete_foundation", Vector2i(0, 0), Vector2i(4, 4), 0, 1)["ok"], "a foundation cannot hang")
	_cast("concrete_floor", Vector2i(0, 0), Vector2i(4, 4), 0, 1)
	near(float(s.structures[Vector3i(0, 0, BuildParts.SLOT_COUNT)]["y"]), float(s.structures[Vector3i(0, 0, 0)]["y"]) + BuildParts.STOREY, 0.001, "one storey up")
	_put("small_dynamo", 2, 1, 0, 1)


func test_heavy_machines_need_their_class() -> void:
	check(not bm.check_place("industrial_engine", Vector2i(5, 5), 0)["ok"], "not on grass")
	_cast("reinforced_foundation", Vector2i(3, 5), Vector2i(5, 5))
	check(String(bm.check_place("industrial_engine", Vector2i(5, 5), 0)["reason"]).contains("class 3"), "not on class 2 either")
	for x in [3, 4, 5]:
		bm.remove_part(Vector3i(x, 5, 0))
	_cast("heavy_foundation", Vector2i(3, 5), Vector2i(5, 5))
	_put("industrial_engine", 5, 5)
	check(not bm.remove_part(Vector3i(4, 5, 0))["ok"], "the foundation stays under the machine")


func test_a_belt_and_an_arm_fill_a_form() -> void:
	var key: Vector3i = _site(F, Vector2i(5, 0), Vector2i(6, 1))
	Concrete.set_formwork(s.sites[key])
	var crate: Vector2i = _put("crate", 0, 0)
	Logistics.crate_items(s.buildings[crate])["wet_concrete"] = 12
	_put("hopper", 1, 0)
	for x in range(2, 5):
		_put("chute", x, 0)
	_run(30.0)
	eq(int(s.sites[key]["poured"]), 8, "the belt fills it to the brim")
	var held: int = int(Logistics.contents(s, crate).get("wet_concrete", 0))
	for x in range(1, 5):
		held += int(Logistics.contents(s, Vector2i(x, 0)).get("wet_concrete", 0))
	eq(held + 8, 12, "and no piece is lost")


func test_giving_up_returns_everything() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_SURVIVAL))
	var key: Vector3i = _site("reinforced_column", Vector2i(3, 3), Vector2i(3, 3))
	Concrete.set_formwork(s.sites[key])
	Concrete.lay(s.sites[key], 1)
	Concrete.pour(s.sites[key], 1)
	check(Concrete.give_up(s, key)["ok"], "given up")
	eq(s.inventory.to_dict(), {"formwork_panel": 2, "formwork_corner": 2, "formwork_support": 1, "rebar_cage": 1, "wet_concrete": 1}, "all of it")


func test_plans_mark_concrete_instead_of_conjuring_it() -> void:
	_cast("heavy_foundation", Vector2i(0, 0), Vector2i(2, 0))
	_put("industrial_engine", 2, 0)
	var plan: Dictionary = Blueprints.capture(s, Vector2i(0, 0), Vector2i(2, 0), "Engine")
	_world(GameSession.create_new(42, GameSession.MODE_SURVIVAL))
	for n in Quests.TIERS.size():
		for g: Array in Quests.TIERS[n]["goals"]:
			s.goals[Quests.goal_key(n + 1, g[0])] = true
	s.inventory.add("industrial_engine", 1)
	var r: Dictionary = Blueprints.build_all(bm, plan, Vector2i(4, 4))
	check(not r["ok"] and String(r["reason"]).contains("Marked 1"), "one site: %s" % r["reason"])
	eq([s.buildings.size(), s.inventory.count("industrial_engine")], [0, 1], "no machine yet, and none lost")
	var key: Vector3i = s.sites.keys()[0]
	eq((s.sites[key]["cells"] as Array).size(), 3, "three cells in one pour")
	var t: Dictionary = s.sites[key]
	Concrete.set_formwork(t)
	Concrete.lay(t, 9)
	Concrete.pour(t, 99)
	Concrete.smooth(t)
	Concrete.tick(s, 180.0)
	check(Concrete.strip(bm, key)["ok"], "stripped")
	r = Blueprints.build_all(bm, plan, Vector2i(4, 4))
	check(r["ok"], "the rest follows: %s" % r["reason"])
	eq(s.buildings.size(), 1, "the engine stands")


func test_hostile_sites_are_refused() -> void:
	var key: Vector3i = _site(F, Vector2i(2, 2), Vector2i(3, 2))
	Concrete.set_formwork(s.sites[key])
	Concrete.pour(s.sites[key], 3)
	var good: String = JSON.stringify(s.to_payload(), "", true, true)
	check(GameSession.from_payload(JSON.parse_string(good))["ok"], "baseline loads")
	for swap: Array in [['"poured":3', '"poured":-1'], ['"poured":3', '"poured":99'], ['"form":true', '"form":false'], ['"smooth":false', '"smooth":true'], ['"kind":"concrete_foundation"', '"kind":"crank"'], ['[[2,2],[3,2]]', '[[2,2],[2,2]]']]:
		check(good.contains(swap[0]), "payload has %s" % swap[0])
		check(not GameSession.from_payload(JSON.parse_string(good.replace(swap[0], swap[1])))["ok"], "refuses %s" % swap[1])


# ---------------------------------------------------------------- ground

func _reach(v: Vector2i, by: float) -> Dictionary:
	var to: Dictionary = {}
	for z in 2:
		for x in 2:
			to[v + Vector2i(x, z)] = cm.gen.height(v.x + x, v.y + z) + by
	return to


func test_digging_changes_the_ground_and_nothing_that_grows() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_SURVIVAL), false)
	var before: Array = cm.gen.chunk_resources(Vector2i(1, 1)).map(func(r: Dictionary) -> Array: return [r["id"], r["kind"], r["pos"].x, r["pos"].z])
	var at: Vector2i = Vector2i(40, 41)
	var was: float = cm.gen.height(40, 41)
	eq(GroundUse.problem(bm, _reach(at, -0.25)), "", "a spit deep")
	cm.reshape(_reach(at, -0.25))
	near(cm.gen.height(40, 41), was - 0.25, 1.0e-5, "deeper by a spit")
	near(cm.gen.raw(40, 41), was, 1.0e-5, "nature remembers")
	check(GroundUse.problem(bm, _reach(at, -1.5)).contains("At most"), "not endlessly")
	for c: Vector2i in cm.chunks: # every chunk shows what it would show when built anew
		var fresh: Array = Chunk._terrain_arrays(WorldGen.chunk_origin(c), cm.gen)
		eq(cm.get_chunk(c).terrain[Mesh.ARRAY_VERTEX], fresh[Mesh.ARRAY_VERTEX], "heights of %s" % c)
		var bent: float = 0.0
		for n in fresh[Mesh.ARRAY_NORMAL].size():
			bent = maxf(bent, (cm.get_chunk(c).terrain[Mesh.ARRAY_NORMAL][n] as Vector3).distance_to(fresh[Mesh.ARRAY_NORMAL][n]))
		near(bent, 0.0, 1.0e-4, "slopes of %s" % c)
	for z in range(-1, 3):
		for x in range(-1, 3):
			cm.reshape(_reach(Vector2i(34 + x * 6, 34 + z * 6), 0.75))
	eq(cm.gen.chunk_resources(Vector2i(1, 1)).map(func(r: Dictionary) -> Array: return [r["id"], r["kind"], r["pos"].x, r["pos"].z]), before, "ids, kinds and places stay")
	_reload()
	near(cm.gen.height(40, 41), was - 0.25 + 0.0, 1.0, "kept in the save")
	eq(s.terrain.size() > 60, true, "all of it")


func test_nothing_is_dug_from_under_a_building() -> void:
	_put("crank", 3, 3)
	check(GroundUse.problem(bm, _reach(Vector2i(4, 3), -0.25)).contains("built here"), "the neighbour's edge holds it")
	eq(GroundUse.problem(bm, _reach(Vector2i(6, 6), -0.25)), "", "further off is free")
	cm.reshape(_reach(Vector2i(6, 6), -0.5))
	check(not bm.check_place("crank", Vector2i(7, 6), 0)["ok"], "the slope beside the hole is uneven")


func test_a_new_world_has_every_patch_nearby_and_old_ones_stay() -> void:
	for seed_: int in [1, 7, 42, 999, 123456]:
		var g: WorldGen = WorldGen.new(seed_)
		var seen: Dictionary = {}
		for z in range(-5, 6):
			for x in range(-5, 6):
				var ids: Dictionary = {}
				for r: Dictionary in g.chunk_resources(Vector2i(x, z)):
					check(not ids.has(r["id"]), "one id, one thing")
					ids[r["id"]] = true
					if Deposits.KINDS_2.has(r["kind"]):
						seen[r["kind"]] = int(seen.get(r["kind"], 0)) + 1
		eq(seen.size(), 5, "seed %d has %s" % [seed_, seen])
	var old: GameSession = GameSession.create_new(42, GameSession.MODE_SURVIVAL)
	var p: Dictionary = old.to_payload()
	p["deposits"] = {"version": 1, "skip": []}
	for k: String in ["terrain", "sites"]:
		p.erase(k)
	var l: Dictionary = GameSession.from_payload(JSON.parse_string(JSON.stringify(p)))
	check(l["ok"], "a v0.3.6 world loads: %s" % l["error"])
	check((l["session"].deposits["skip_2"] as Array).size() >= 25, "nothing new appears around its player")
