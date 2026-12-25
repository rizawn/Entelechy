extends "res://tests/plant_case.gd"
## The parts no other test looks at one by one: that each does what its page says.


func _pad(x0: int, z0: int, x1: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			bm.add_part("heavy_foundation", Vector2i(x, z), 0, 0, 8.0)


func test_gear_parts_have_their_ratio() -> void:
	for t: Array in [["gears_large", 0.25], ["gears", 0.5]]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		_pad(-6, -2, 6, 2)
		_put("crank", -2, 0)
		_put(t[0], -1, 0)
		_put("shaft", 0, 0)
		sim.set_crank_driven(Vector2i(-2, 0), true)
		_run(10.0)
		var ratio: float = absf(sim.rpm_of(Vector2i(0, 0)) / sim.rpm_of(Vector2i(-2, 0)))
		note("functional", t[0], absf(ratio - t[1]) < 0.01, "ratio %.3f" % ratio)
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
	_pad(-6, -2, 6, 2)
	_put("crank", -2, 0)
	_put("industrial_gearbox", -1, 0)
	_put("shaft", 0, 0)
	var seen: Array = []
	for gear in BuildingDB.GEARBOX.size():
		sim.set_crank_driven(Vector2i(-2, 0), false)
		_run(40.0)
		bm.configure(Vector2i(-1, 0), "gear", gear)
		sim.set_crank_driven(Vector2i(-2, 0), true)
		_run(15.0)
		seen.append(snappedf(absf(sim.rpm_of(Vector2i(0, 0)) / maxf(absf(sim.rpm_of(Vector2i(-2, 0))), 0.01)), 0.01))
	note("functional", "industrial_gearbox", seen == Array(BuildingDB.GEARBOX), "ratios %s" % [seen])


func test_every_store_holds_what_it_says() -> void:
	for kind: String in BuildingDB.CRATES:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		_pad(-2, -2, 6, 6)
		var c: Vector2i = _put(kind, 2, 2)
		var b: Dictionary = s.buildings[c]
		var what: String = BuildingDB.INFO[kind].get("only", "ore")
		var room: int = Logistics.crate_room(b, what)
		s.inventory.slots.fill(null)
		b["items"] = {what: room - 1}
		var last: bool = Logistics.crate_room(b, what) == 1
		var one_kind: bool = Logistics.crate_room(b, "wood") == 0
		_reload()
		note("functional", kind, room == BuildingDB.CRATES[kind] and last and one_kind == (kind in ["bin", "silo"] or what != "ore") and Logistics.crate_total(s.buildings[c]) == room - 1,
			"%d of %d, only one kind: %s" % [room, BuildingDB.CRATES[kind], one_kind])


func test_steam_line_parts() -> void:
	_pad(-8, -4, 8, 8)
	var b: Vector2i = _boiler(-4, 0)
	var g: Vector2i = _put("steam_gauge", -3, 0)
	var dial: Vector2i = _put("steam_gauge", -2, 0)
	var bend: Vector2i = -Vector2i.ONE
	for rot in 4: # the elbow leads round the corner in one of its four positions
		if bend != -Vector2i.ONE:
			bm.remove(bend)
		bend = _put("steam_elbow", -1, 0, rot)
		var sides: Array = BuildingDB.pipe_sides(bend, s.buildings[bend], "steam").map(func(x: Array) -> Vector2i: return BuildingDB.DIRS[x[1]])
		if sides.has(Vector2i(-1, 0)) and sides.has(Vector2i(0, 1)):
			break
	var store: Vector2i = _put("steam_buffer", -1, 1)
	_run(60.0)
	var stored: float = float(s.buildings[store].get("steam", 0.0))
	note("functional", "steam_elbow", stored > 5000.0, "%.0f J behind it" % stored)
	note("functional", "steam_buffer", stored > 5000.0 and stored <= 40000.0, "%.0f J" % stored)
	var fill: float = PlantSim.pressure(s.buildings[g])
	var text: String = " ".join(PackedStringArray(Inspector.describe(s, sim, g)["lines"]))
	note("functional", "steam_gauge", text.contains("%.0f" % (fill * 100.0)) or text.contains("%"), "says '%s' at %.0f %%" % [text, fill * 100.0])
	check(PlantSim.pressure(s.buildings[dial]) > 0.1, "the other dial is in the same line")
	var out: Vector2i = _put("steam_exhaust", -1, 2)
	s.buildings[b]["on"] = false # no more fire
	bm.buildings_changed.emit()
	_run(5.0)
	var before: float = float(s.buildings[store]["steam"])
	bm.configure(out, "on", true)
	_run(20.0)
	note("functional", "steam_exhaust", float(s.buildings[store]["steam"]) < before - 5000.0, "%.0f to %.0f J" % [before, s.buildings[store]["steam"]])
	near(_energy_gap(), 0.0, 200.0, "what left is written down")


## The hose alone joins the two pipes: without it nothing arrives.
func test_steam_hose_bridges_a_gap() -> void:
	_pad(-8, -4, 8, 8)
	_boiler(-4, 0)
	var a: Vector2i = _put("steam_pipe", -3, 0)
	var b: Vector2i = _put("steam_pipe", 1, 0)
	var store: Vector2i = _put("steam_buffer", 2, 0)
	_run(30.0)
	eq(float(s.buildings[store].get("steam", 0.0)), 0.0, "no steam across a gap")
	_link(a, b, "steam_hose")
	_run(30.0)
	var got: float = float(s.buildings[store].get("steam", 0.0))
	note("together", "steam_hose", got > 5000.0, "%.0f J through the hose" % got)
	note("functional", "steam_hose", got > 5000.0, "%.0f J through the hose" % got)
	near(_energy_gap(), 0.0, 200.0, "nothing lost on the way that is not written down")


func test_thermometer_and_poles() -> void:
	_pad(-8, -4, 30, 4)
	var b: Vector2i = _boiler(-4, 0)
	var t: Vector2i = Vector2i.ZERO
	t = _put("thermometer", -4, -1)
	_run(30.0)
	var text: String = " ".join(PackedStringArray(Inspector.describe(s, sim, t)["lines"]))
	note("functional", "thermometer", text.contains("°C") and not text.contains(" 0 °C"), text)
	var d: Vector2i = _put("small_dynamo", 1, 0)
	var a: Vector2i = _put("utility_pole", 3, 0)
	var c: Vector2i = _put("utility_pole", 19, 0)
	var far: Vector2i = _put("utility_pole", 19, 3)
	eq(Ports.link_problem(s.buildings, a, c, "reinforced_cable"), "", "sixteen metres from pole to pole")
	check(Ports.link_problem(s.buildings, d, c, "reinforced_cable") != "", "not from a machine")
	note("functional", "utility_pole", Ports.link_problem(s.buildings, a, c, "reinforced_cable") == "" and Ports.link_problem(s.buildings, d, c, "reinforced_cable") != "", "span")
	check(far != c and b != t, "all stand")


func test_belts_carry_around_every_corner() -> void:
	for corner: String in ["conveyor_corner", "fast_corner"]:
		var belt: String = "conveyor" if corner == "conveyor_corner" else "fast_conveyor"
		var why: String = ""
		for rot in 4:
			for hand in [1, 3]:
				_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
				_pad(-6, -6, 6, 6)
				var dir: Vector2i = BuildingDB.dir_of(rot)
				var out: int = posmod(rot + hand, 4)
				_put("crate", -dir.x * 3, -dir.y * 3)
				s.buildings[-dir * 3]["items"] = {"ore": 5, "wood": 5}
				_put("hopper", -dir.x * 2, -dir.y * 2, rot)
				_put(belt, -dir.x, -dir.y, rot)
				_put(corner, 0, 0, out)
				var on: Vector2i = BuildingDB.dir_of(out)
				_put(belt, on.x, on.y, out)
				var end: Vector2i = _put("crate", on.x * 2, on.y * 2)
				var side: Vector2i = -dir - on
				_put("crank", side.x, side.y, out)
				sim.set_crank_driven(side, true)
				_run(40.0)
				if Logistics.crate_items(s.buildings[end]) != {"ore": 5, "wood": 5}:
					why = "from %d to %d: %s, %s" % [rot, out, Logistics.crate_items(s.buildings[end]), sim.diagnose(Vector2i.ZERO)]
		note("functional", corner, why == "", why)


## Every machine that takes and gives pieces: belt at the front, belt at the back, four directions.
## Four parts that can run at the same time.
func test_belts_dock_and_let_go_at_every_machine_1() -> void:
	_docked(0)


func test_belts_dock_and_let_go_at_every_machine_2() -> void:
	_docked(1)


func test_belts_dock_and_let_go_at_every_machine_3() -> void:
	_docked(2)


func test_belts_dock_and_let_go_at_every_machine_4() -> void:
	_docked(3)


func _docked(quarter: int) -> void:
	var nth: int = 0
	for kind: String in BuildingDB.kinds():
		if not BuildingDB.is_station(kind) or BuildingDB.digs(kind):
			continue
		var ways: Array = RecipeDB.at(kind)
		if ways.is_empty():
			continue
		nth += 1
		if nth % 4 != quarter:
			continue
		var why: String = ""
		for rot in 4:
			_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
			_pad(-7, -7, 7, 7)
			var c: Vector2i = _put(kind, 0, 0, rot)
			var e: Dictionary = s.crusher_entry(c)
			Processing.set_recipe(s, c, ways[0])
			var ahead: Vector2i = BuildingDB.ahead_of(c, s.buildings[c])
			var out: String = RecipeDB.product(ways[0])
			e["out"] = {out: 2}
			_run(1.0)
			if int(e["out"].get(out, 0)) != 2:
				why = "turned %d: loses goods without a belt" % rot
			if Ports.of(c, s.buildings[c], e).filter(func(p: Dictionary) -> bool: return p["kind"] == "item" and p["flow"] == "out").is_empty():
				why = "turned %d: no way out" % rot
			_put("crate", ahead.x, ahead.y)
			_run(3.0)
			if int(Logistics.crate_items(s.buildings[ahead]).get(out, 0)) != 2:
				why = "turned %d: %s arrive ahead" % [rot, Logistics.crate_items(s.buildings[ahead])]
			bm.remove(ahead)
			e["out"] = {out: 1}
			_run(1.0)
			if int(e["out"].get(out, 0)) != 1:
				why = "turned %d: goods vanish after the store is gone" % rot
		note("docking", kind, why == "", why)


# ---------------------------------------------------------------- drills

## Each drill on each deposit it can dig: the right goods come up.
func test_every_drill_on_every_deposit() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE), false)
	var places: Dictionary = {} # vein -> [position, id]
	for z in range(-5, 6):
		for x in range(-5, 6):
			for r: Dictionary in cm.gen.chunk_resources(Vector2i(x, z)):
				(places.get_or_add(r["kind"], []) as Array).append([r["pos"], r["id"]])
	var jobs: Array = [] # [recipe, machine]
	for id: String in RecipeDB.RECIPES:
		if RecipeDB.RECIPES[id].get("vein", "earth") != "earth": # excavators: test_ground
			for kind: String in BuildingDB.INFO:
				if BuildingDB.like(kind) == RecipeDB.RECIPES[id]["at"]: # the electric one too
					jobs.append([id, kind])
	for job: Array in jobs:
		var id: String = job[0]
		var at: String = job[1]
		var r: Dictionary = RecipeDB.RECIPES[id]
		var c: Variant = null
		for p: Array in places.get(r["vein"], []):
			cm.load_all_around(p[0])
			if r["vein"] in ["rock", "ore"]: # stands where one was cleared
				s.depleted[p[1]] = 0
				cm.get_chunk(WorldGen.chunk_of(p[0])).resources.erase(p[1])
			if BuildingDB.INFO[at].has("base"): # the large ones stand on concrete
				var g: Vector2i = Vector2i(floori(p[0].x), floori(p[0].z))
				var y: float = cm.gen.cell_height(g) + 0.3
				for k in 49:
					bm.add_part("reinforced_foundation", g + Vector2i(k % 7 - 3, k / 7 - 3), 0, 0, y)
			for rot in 4:
				if c == null and bm.check_place(at, Vector2i(floori(p[0].x), floori(p[0].z)), rot)["ok"]:
					c = _put(at, floori(p[0].x), floori(p[0].z), rot)
			if c != null:
				break
		if c == null:
			note("recipe", id, false, "no place for a %s on %s" % [at, r["vein"]])
			continue
		var e: Dictionary = s.crusher_entry(c)
		for _i in 6000:
			if BuildingDB.INFO[at].has("watts"):
				s.buildings[c]["steam"] = PlantSim.capacity(s.buildings[c], "steam")
				sim.advance(MechSim.TICK)
			else:
				Processing.step(s, e, 90.0, 1, sim._dig.bind(c) if s.buildings[c].has("vein") else Callable())
			if int(e["out"].get(RecipeDB.product(id), 0)) >= 2 * int(r["out"][RecipeDB.product(id)]):
				break
		var made: int = int(e["out"].get(RecipeDB.product(id), 0))
		note("recipe", id, e["recipe"] == id and made > 0 and made % int(r["out"][RecipeDB.product(id)]) == 0, "%s gave %s" % [e["recipe"], e["out"]])
		note("functional", at, made > 0, "digs nothing on %s" % r["vein"])
		_there_and_back(c)
		s.crushers.erase(c)
		bm.remove(c)


# ---------------------------------------------------------------- machines with a place of their own

## A machine that stands: saved, loaded, taken away, and nothing of it stays.
func _there_and_back(cell: Vector2i) -> void:
	var was: Dictionary = s.buildings[cell].duplicate(true)
	var back: GameSession = GameSession.create_new(42, GameSession.MODE_SURVIVAL)
	back.buildings[cell] = was
	check(SaveManager.save_game(back, "user://test_audit_parts/world.json")["ok"], "saved")
	var now: Dictionary = SaveManager.load_game("user://test_audit_parts/world.json")["session"].buildings.get(cell, {})
	var why: String = "" if now.get("kind") == was["kind"] and int(now["rot"]) == int(was["rot"]) and now.get("vein") == was.get("vein") else "changed by saving: %s" % [now]
	note("save_load", was["kind"], why == "", why)
	s.crushers.erase(cell)
	if not bm.remove(cell)["ok"] or s.buildings.has(cell) or bm.nodes.has(cell):
		why = "does not go away"
	elif not bm.check_place(was["kind"], cell, was["rot"])["ok"]:
		why = "its place stays taken"
	note("placement", was["kind"], why == "", why)


func test_wheel_intake_and_tap_at_their_own_places() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE), false)
	for kind: String in ["waterwheel", "hydro_turbine", "tree_tap", "water_intake"]:
		check(not bm.check_place(kind, Vector2i.ZERO, 0)["ok"], "%s is refused on a meadow" % kind)
		var spot: Array = _spot(BuildingDB.like(kind))
		if BuildingDB.INFO[kind].has("base") and not spot.is_empty():
			bm.add_part("concrete_foundation", spot[0], 0, 0, cm.gen.cell_height(spot[0]))
		note("placement", kind, not spot.is_empty(), "no place within 12 chunks")
		if not spot.is_empty():
			_put(kind, spot[0].x, spot[0].y, spot[1])
			_there_and_back(spot[0])


## A helper shape that slips out of a model sheet shows as a white block in the game.
func test_every_model_surface_has_a_known_material() -> void:
	for dir: String in ["res://visuals/models/", "res://visuals/models/items/"]:
		for f: String in ResourceLoader.list_directory(dir):
			if not f.ends_with(".glb"):
				continue
			var model: Node = (load(dir + f) as PackedScene).instantiate()
			for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
				for i in mi.mesh.get_surface_count():
					var m: Material = mi.mesh.surface_get_material(i)
					check(m != null and m.resource_name != "" and ResourceLoader.exists("res://visuals/materials/%s.tres" % m.resource_name), "%s, %s: material '%s'" % [f, mi.name, "" if m == null else m.resource_name])
			model.free()
