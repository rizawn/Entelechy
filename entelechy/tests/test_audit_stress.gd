extends "res://tests/plant_case.gd"
## Rough treatment: saving in the middle of everything, walking away, building and tearing down at
## random, and an hour of factory work. Books of pieces, water and energy have to close every time.


func _pad(x0: int, z0: int, x1: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			bm.add_part("heavy_foundation", Vector2i(x, z), 0, 0, 8.0)


## Every piece in machines, crates, belts, arms and the bag.
func _pieces() -> Dictionary:
	var out: Dictionary = s.inventory.to_dict() if not s.is_creative() else {}
	for c: Vector2i in s.buildings:
		var inside: Dictionary = Logistics.contents(s, c)
		for id: String in inside:
			out[id] = int(out.get(id, 0)) + int(inside[id])
	return out


## Boiler, engine, two mills on one shaft, belts, an arm, crates, a furnace on fire, concrete curing.
func _factory() -> Dictionary:
	_pad(-12, -4, 14, 12)
	var w: Dictionary = {}
	w["tank"] = _put("water_tank", -12, 0)
	s.buildings[w["tank"]]["water"] = 150.0
	_put("water_pipe", -11, 0)
	w["boiler"] = _boiler(-10, 0)
	_put("steam_junction", -9, 0)
	w["engine"] = _put("steam_engine", -7, 0)
	for x in range(-6, 3):
		_put("junction" if x in [-4, -1, 1] else "shaft", x, 0)
	w["mill"] = _put("crusher", -4, 1, 1)
	w["saw"] = _put("sawmill", 1, 1, 1)
	s.crusher_entry(w["mill"])["in"] = {"ore": 60}
	s.crusher_entry(w["saw"])["in"] = {"wood": 60}
	_put("shaft", -1, 1, 1) # turns the belt that both drop on
	for x in range(-4, 3):
		_put("conveyor", x, 2)
	w["store"] = _put("crate", 3, 2)
	for z in range(1, 5):
		_put("steam_junction", -9, z)
	_put("steam_junction", -8, 4)
	w["arm"] = _put("steam_inserter", -8, 5)
	w["full"] = _put("crate", -6, 5)
	s.buildings[w["full"]]["items"] = {"iron_ore": 80}
	w["next"] = _put("crate", -9, 5)
	w["oven"] = _put("stone_furnace", 10, 8)
	s.buildings[w["oven"]]["fit"] = true
	Processing.set_recipe(s, w["oven"], "refined_iron")
	s.crusher_entry(w["oven"])["in"] = {"iron_ore": 30}
	Logistics.stoke(s.buildings[w["oven"]], "coal", 8)
	return w


func _state() -> Dictionary:
	var out: Dictionary = {}
	for c: Vector2i in s.buildings:
		var b: Dictionary = s.buildings[c]
		out[c] = [b["kind"], b["rot"], snappedf(float(b.get("water", 0.0)), 0.01), snappedf(float(b.get("steam", 0.0)), 1.0), b.get("held", ""), JSON.stringify(b.get("items", {})), Logistics.fuel_count(b)]
	return out


## Twelve times in the middle of the work: what was saved is what is loaded, and it goes on.
func test_saving_again_and_again_in_the_middle_of_the_work() -> void:
	var w: Dictionary = _factory()
	var why: PackedStringArray = []
	var held: int = 0
	for turn in 12:
		_run(7.3)
		if turn % 4 == 0:
			Logistics.stoke(s.buildings[w["boiler"]], "coal", 10)
		var before: Array = [_state(), _pieces(), snappedf(sim.plant.stocks()["water"], 0.01)]
		held += int(String(s.buildings[w["arm"]].get("held", "")) != "")
		var speed: float = absf(sim.rpm_of(w["engine"]))
		_reload()
		sim.refresh()
		var after: Array = [_state(), _pieces(), snappedf(sim.plant.stocks()["water"], 0.01)]
		for i in 3:
			if before[i] != after[i] and not (i == 1 and _same(before[1], after[1])):
				why.append("turn %d, %s changed" % [turn, ["machines", "pieces", "water"][i]])
				for k: Variant in before[i] if i < 2 else []:
					if str(before[i][k]) != str(after[i].get(k)):
						why.append("%s: %s, then %s" % [k, before[i][k], after[i].get(k)])
		_run(3.0)
		if turn > 4 and absf(sim.rpm_of(w["engine"])) < speed * 0.3:
			why.append("turn %d: engine from %.0f to %.0f rpm" % [turn, speed, sim.rpm_of(w["engine"])])
	print("  AUDIT saved 12 times while working, the arm held a piece %d times" % held)
	check(why.is_empty(), ", ".join(why))
	check(held > 0, "at least once with a piece in the arm")
	note("save_state", "machine processing, fire burning, belt carrying, arm holding, boiler heating, tank and pipes full, engine turning", why.is_empty(), ", ".join(why))
	near(_energy_gap(), 0.0, 300.0, "the energy book closes over all of it")


func _same(a: Dictionary, b: Dictionary) -> bool:
	return a.size() == b.size() and a.keys().all(func(k: String) -> bool: return int(a[k]) == int(b.get(k, 0)))


## The same factory twice: beside the player, and with the player 600 m away. Same result.
func test_a_factory_works_on_while_nobody_is_near() -> void:
	var results: Array = []
	for away in [false, true]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		_factory()
		if away:
			cm.load_all_around(Vector3(600, 0, 600))
			for _i in 40:
				cm.update_focus(Vector3(600, 0, 600), 8)
			check(not cm.has_chunk(Vector2i(-1, 0)), "the ground under it is gone")
		_run(60.0)
		if away:
			cm.load_all_around(Vector3.ZERO)
			for _i in 40:
				cm.update_focus(Vector3.ZERO, 8)
			_run(1.0 / 60.0)
			for c: Vector2i in s.buildings:
				if not bm.nodes.has(c) or not (bm.nodes[c] as Node3D).visible:
					check(false, "%s at %s is not drawn again" % [s.buildings[c]["kind"], c])
		else:
			_run(1.0 / 60.0)
		results.append([_state(), _pieces()])
	check(results[0][0] == results[1][0], "same machines")
	check(_same(results[0][1], results[1][1]), "same pieces: %s / %s" % [results[0][1], results[1][1]])
	note("save_state", "factory out of sight", results[0][0] == results[1][0], "differs")


const TOYS: PackedStringArray = ["crate", "crate_small", "bin", "hopper", "conveyor", "conveyor_corner", "splitter", "merger", "crank", "shaft", "junction", "gears", "crusher", "water_tank", "water_pipe", "fluid_junction",
	"water_valve", "steam_pipe", "steam_junction", "steam_buffer", "boiler", "steam_crank", "steam_inserter", "fill_funnel", "industrial_pump", "steel_crate", "fast_conveyor", "steam_main", "check_valve", "electric_lamp", "small_dynamo", "power_pole"]


## Places, turns, links, fills, switches, feeds, takes, tears down, saves and loads at random, for one
## seed. Pieces and water are counted after every step.
func _chaos(seed_: int, steps: int) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_
	var g: GameSession = GameSession.create_new(42, GameSession.MODE_SURVIVAL)
	_world(g)
	_pad(-6, -6, 6, 6)
	s.inventory.slots.fill(null)
	for kind: String in TOYS:
		s.inventory.add(kind, 3)
	s.inventory.add("water_hose", 100)
	s.inventory.add("ore", 60)
	var want: Dictionary = _pieces()
	var count_all: Callable = func() -> Dictionary:
		var out: Dictionary = _pieces()
		for cell: Vector2i in s.buildings:
			out[s.buildings[cell]["kind"]] = int(out.get(s.buildings[cell]["kind"], 0)) + 1
		return out
	var poured: float = 0.0
	var done: Dictionary = {}
	for n in steps:
		var c: Vector2i = Vector2i(rng.randi_range(-5, 5), rng.randi_range(-5, 5))
		var all: Array = s.buildings.keys()
		var b: Vector2i = all[rng.randi() % all.size()] if not all.is_empty() else c
		var what: int = rng.randi() % 12
		match what:
			0, 1, 2, 3:
				bm.place(TOYS[rng.randi() % TOYS.size()], c, rng.randi() % 4)
			4:
				bm.remove(b)
			5:
				if s.buildings.has(b) and PlantSim.has(s.buildings[b]["kind"], "water"):
					var room: float = PlantSim.capacity(s.buildings[b], "water") - float(s.buildings[b].get("water", 0.0))
					if room >= 5.0:
						s.buildings[b]["water"] = float(s.buildings[b].get("water", 0.0)) + 5.0
						poured += 5.0
			6:
				var to: Vector2i = all[rng.randi() % all.size()] if not all.is_empty() else c
				if s.buildings.has(b) and Ports.link_problem(s.buildings, b, to, "water_hose") == "":
					var len_: int = Ports.link_length(b, to)
					if s.inventory.spend({"water_hose": len_}):
						_link(b, to, "water_hose")
			7:
				if s.buildings.has(b):
					bm.configure(b, "on", rng.randi() % 2 == 0)
			8:
				if s.buildings.has(b) and BuildingDB.is_crate(s.buildings[b]["kind"]):
					Logistics.hand_over(s, s.buildings[b], "ore", rng.randi_range(-10, 10))
			9:
				if s.buildings.has(b) and s.buildings[b]["kind"] == "crank":
					sim.set_crank_driven(b, rng.randi() % 3 > 0)
			10:
				if rng.randi() % 6 == 0:
					_reload()
			11:
				_run(rng.randf_range(0.1, 1.5))
		done[what] = int(done.get(what, 0)) + 1
		var now: Dictionary = count_all.call()
		for id: String in want: # a mill may turn ore into crushed ore, one for one
			var have: int = int(now.get(id, 0)) + (int(now.get("crushed_ore", 0)) if id == "ore" else 0)
			if have != int(want[id]):
				check(false, "seed %d, step %d (%d): %d %s instead of %d" % [seed_, n, what, have, id, want[id]])
				return
		var water: float = sim.plant.stocks()["water"] if sim.plant != null else 0.0
		var gone: float = float(s.ledger.get("spilled", 0.0)) + float(s.ledger.get("boiled", 0.0))
		if absf(water + gone - poured) > 0.05:
			check(false, "seed %d, step %d (%d): %.2f l and %.2f l gone, poured %.2f l" % [seed_, n, what, water, gone, poured])
			return
		for cell: Vector2i in s.buildings:
			for k: String in ["water", "steam", "heat"]:
				var v: float = float(s.buildings[cell].get(k, 0.0))
				if not is_finite(v) or v < -0.001:
					check(false, "seed %d, step %d: %s of %s is %s" % [seed_, n, k, s.buildings[cell]["kind"], v])
					return
	# everything down again: the bag holds what it held at first
	for cell: Vector2i in s.buildings.keys():
		check(bm.remove(cell)["ok"], "taken down")
	check(s.buildings.is_empty() and s.covers.is_empty() and bm.nodes.is_empty(), "no ghosts")
	print("  AUDIT random building, seed %d: %d steps, %s" % [seed_, steps, done])


func test_random_building_seed_1() -> void:
	_chaos(1, 700)


func test_random_building_seed_2() -> void:
	_chaos(2, 700)


func test_random_building_seed_3() -> void:
	_chaos(3, 700)


func test_random_building_seed_4() -> void:
	_chaos(4, 700)


## An hour of work, fed every minute: nothing drifts, nothing grows.
func test_one_hour_of_factory_work() -> void:
	var w: Dictionary = _factory()
	_run(60.0)
	var mem: float = Performance.get_monitor(Performance.MEMORY_STATIC)
	var nodes: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var ore: int = 0
	var t0: int = Time.get_ticks_msec()
	for minute in 60:
		Logistics.stoke(s.buildings[w["boiler"]], "coal", 10)
		s.buildings[w["tank"]]["water"] = float(s.buildings[w["tank"]]["water"]) + 1.0
		s.crusher_entry(w["mill"])["in"] = {"ore": 60}
		s.crusher_entry(w["mill"])["out"] = {}
		s.crusher_entry(w["saw"])["in"] = {"wood": 60}
		s.crusher_entry(w["saw"])["out"] = {}
		for c: Vector2i in [w["store"], w["next"]]:
			ore += Logistics.crate_total(s.buildings[c])
			s.buildings[c]["items"] = {}
		s.buildings[w["full"]]["items"] = {"iron_ore": 80}
		_run(60.0)
	var more: float = (Performance.get_monitor(Performance.MEMORY_STATIC) - mem) / 1048576.0
	print("  AUDIT one hour of a %d machine factory in %.0f s: %d pieces moved, memory %+.2f MB, objects %+d, energy off by %.1f J of %.0f kJ" % [
		s.buildings.size(), (Time.get_ticks_msec() - t0) / 1000.0, ore, more, int(Performance.get_monitor(Performance.OBJECT_COUNT)) - nodes, _energy_gap(), float(s.ledger["fuel"]) / 1000.0])
	check(absf(sim.rpm_of(w["engine"])) > 10.0, "it still runs")
	check(more < 5.0, "memory grows by %.1f MB" % more)
	near(_energy_gap(), 0.0, float(s.ledger["fuel"]) * 0.0001 + 100.0, "the energy book closes")


# ---------------------------------------------------------------- the world kept for later checks

const FIXTURE: String = "res://../docs/qa/fixture/qa_world_101.json"
const OLDER: Dictionary = {5: "res://../docs/qa/fixture/qa_world.json", 6: "res://../docs/qa/fixture/qa_world_050.json", 7: "res://../docs/qa/fixture/qa_world_060.json"} # as 0.4.0, 0.5.0 and 0.6.0 wrote them


## Every machine and part there is, a crate with every item, and a factory at work. Built once and kept;
## later versions have to open it. Delete the file to build it anew.
func _build_qa_world() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
	_clear_at(Vector3.ZERO)
	_factory()
	var n: int = 0
	for kind: String in BuildingDB.kinds():
		if BuildingDB.digs(kind) or kind in ["waterwheel", "hydro_turbine", "tree_tap", "water_intake"]:
			continue
		var at: Vector2i = Vector2i(-40 + n % 14 * 6, 22 + n / 14 * 6)
		n += 1
		_clear_at(Vector3(at.x, 0, at.y))
		for x in range(-5, 6):
			for z in range(-5, 6):
				if BuildingDB.cells_of(at, {"kind": kind, "rot": 0}).has(at + Vector2i(x, z)) or maxi(absi(x), absi(z)) < 2: # a world holds only so many parts
					bm.add_part("heavy_foundation", at + Vector2i(x, z), 0, 0, 8.0)
		_put(kind, at.x, at.y)
	n = 0
	for kind: String in BuildingDB.STRUCTURES:
		var at: Vector2i = Vector2i(-40 + n % 20 * 4, -60 + n / 20 * 6)
		n += 1
		_clear_at(Vector3(at.x, 0, at.y))
		if BuildingDB.STRUCTURES[kind]["slot"] in ["beam", "roof"]:
			bm.add_part("post", at, 0, 0, 8.0)
		bm.add_part(kind, at, 0, 0, 8.0)
	n = 0
	var ids: PackedStringArray = ItemDB.ids()
	for i in range(0, ids.size(), 12):
		var c: Vector2i = Vector2i(-40 + n * 2, -30)
		_clear_at(Vector3(c.x, 0, c.y))
		bm.add_part("foundation", c, 0, 0, 8.0)
		_put("crate", c.x, c.y)
		n += 1
		s.buildings[c]["items"] = {}
		for id: String in ids.slice(i, i + 12):
			s.buildings[c]["items"][id] = 5
	_world(s, false) # patches, trees and the lake as nature made them
	var fields: Array[Dictionary] = []
	for i in 625:
		fields.append_array(cm.gen.fields_in(Vector2i(i % 25 - 12, i / 25 - 12)))
	for kind: String in BuildingDB.kinds():
		if BuildingDB.digs(kind):
			check(_on_a_field(kind, fields), "a place for %s" % kind)
		elif kind in ["waterwheel", "hydro_turbine", "tree_tap", "water_intake"]:
			var spot: Array = _spot("waterwheel" if kind == "hydro_turbine" else kind)
			if check(not spot.is_empty(), "a place for %s" % kind):
				if kind == "hydro_turbine":
					bm.add_part("concrete_foundation", spot[0], 0, 0, cm.gen.cell_height(spot[0]))
				_put(kind, spot[0].x, spot[0].y, spot[1])
	_run(5.0)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FIXTURE).get_base_dir())
	var kept: Dictionary = SaveManager.save_game(s, FIXTURE)
	check(kept["ok"], "kept: %s" % kept.get("error", ""))


## A drill in the middle of a field of its own, on a floor that carries the heaviest.
func _on_a_field(kind: String, fields: Array[Dictionary]) -> bool:
	for f: Dictionary in fields:
		var mid: Vector2i = Vector2i(floori(f["pos"].x), floori(f["pos"].y))
		if BuildingDB.like(kind) == "quarry_machine" and not Drills.QUARRY_VEINS.has(f["kind"]) or f["r"] < 4.0 or s.buildings.has(mid):
			continue
		_clear_at(Vector3(mid.x, 0, mid.y))
		var y: float = bm.base_y(mid) + 0.3
		for c: Vector2i in BuildingDB.cells_of(mid, {"kind": kind, "rot": 0}):
			bm.add_part("reinforced_foundation", c, 0, 0, y)
		fields.erase(f)
		if bm.check_place(kind, mid, 0)["ok"]:
			_put(kind, mid.x, mid.y)
			return true
	return false


## Felled for good, so that nothing grows through a machine when the world is opened.
func _clear_at(at: Vector3) -> void:
	cm.load_all_around(at)
	for c: Vector2i in cm.chunks:
		for id: String in cm.get_chunk(c).resources:
			if not Deposits.is_patch(cm.get_chunk(c).resources[id]["kind"]): # that would be the end of the field
				s.depleted[id] = 0
		cm.get_chunk(c).resources.clear()


func test_qa_world_opens_whole_and_works() -> void:
	if not FileAccess.file_exists(FIXTURE):
		_build_qa_world()
	var r: Dictionary = SaveManager.load_game(FIXTURE)
	if not check(r["ok"], "opens: %s" % r.get("error", "")):
		return
	_world(r["session"], false)
	var kinds: Dictionary = {}
	for b: Dictionary in s.buildings.values() + s.structures.values():
		kinds[b["kind"]] = true
	var pieces: Dictionary = _pieces()
	for id: String in ItemDB.ids():
		if BuildingDB.is_placeable(id):
			check(kinds.has(id), "%s stands in it" % id)
		check(int(pieces.get(id, 0)) >= 5, "%s lies in a crate" % id)
	var before: int = pieces.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
	_run(20.0)
	var mill: float = 0.0
	for c: Vector2i in s.buildings:
		if s.buildings[c]["kind"] == "crusher":
			mill = maxf(mill, absf(sim.rpm_of(c)))
	check(mill > 10.0, "its factory works: %.0f rpm" % mill)
	check(before > 2000, "%d pieces" % before)


## The same world as older versions left it: it opens, nothing in it is lost, its machines run on, and the first
## save over it keeps the old file beside it.
func test_a_world_of_0_4_0_moves_on() -> void:
	_moves_on(5)


func test_a_world_of_0_5_0_moves_on() -> void:
	_moves_on(6)


func test_a_world_of_0_6_0_moves_on() -> void:
	_moves_on(7)


func _moves_on(version: int) -> void:
	var file: String = "user://test_saves/old_world.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(file).get_base_dir())
	for old: String in DirAccess.get_files_at("user://test_saves"):
		if old.begins_with("old_world"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_saves/" + old))
	DirAccess.copy_absolute(ProjectSettings.globalize_path(OLDER[version]), ProjectSettings.globalize_path(file))
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
	eq(int(raw["version"]), version, "written by format %d" % version)
	var was: Dictionary = JSON.parse_string(raw["payload"]) if raw["payload"] is String else raw["payload"]
	var r: Dictionary = SaveManager.load_game(file)
	if not check(r["ok"], "opens: %s" % r.get("error", "")):
		return
	_world(r["session"], false)
	eq([s.buildings.size(), s.structures.size()], [(was["buildings"] as Array).size(), (was["structures"] as Array).size()], "every machine and part")
	var held: Dictionary = {}
	for b: Dictionary in was["buildings"]:
		if BuildingDB.is_crate(b["kind"]):
			for id: String in b.get("items", {}):
				held[id] = int(held.get(id, 0)) + int(b["items"][id])
	var pieces: Dictionary = _pieces()
	for id: String in held:
		check(int(pieces.get(id, 0)) >= int(held[id]), "%s: %d of %d" % [id, int(pieces.get(id, 0)), int(held[id])])
	_run(20.0)
	check(sim.plant.current.status == 0, "its circuits are solved")
	check(SaveManager.save_game(s, file)["ok"], "saved again")
	eq(int(JSON.parse_string(FileAccess.get_file_as_string(file))["version"]), SaveManager.VERSION, "in the new format")
	var copies: Array = Array(DirAccess.get_files_at("user://test_saves")).filter(func(f: String) -> bool: return f.begins_with("old_world") and f != "old_world.json" and int(JSON.parse_string(FileAccess.get_file_as_string("user://test_saves/" + f))["version"]) == version)
	check(not copies.is_empty(), "the file of the last version is kept: %s" % [copies])
	check(SaveManager.load_game(file)["ok"], "and opens again")
