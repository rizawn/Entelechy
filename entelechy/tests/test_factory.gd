extends TestCase
## Recipes in machines, buffers, splitters, mergers, sorters, statistics, parts of a building.

var cm: ChunkManager = null
var bm: BuildManager = null
var sim: MechSim = null
var s: GameSession = null
const SAVE: String = "user://test_factory/world.json"


func before_each() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))


func after_each() -> void:
	_drop()
	SaveManager.delete_all(SAVE)


func _drop() -> void:
	for n: Variant in [sim, bm, cm]:
		if n != null:
			n.free()
	sim = null
	bm = null
	cm = null


func _world(session: GameSession) -> void:
	_drop()
	s = session
	cm = ChunkManager.new()
	tree.root.add_child(cm)
	cm.setup(WorldGen.new(s.world_seed, s.world_version), s.depleted, 1)
	cm.load_all_around(Vector3.ZERO)
	for c: Vector2i in cm.chunks:
		cm.get_chunk(c).resources.clear()
	bm = BuildManager.new()
	tree.root.add_child(bm)
	bm.setup(s, cm)
	sim = MechSim.new()
	tree.root.add_child(sim)
	sim.setup(s, bm)


func _put(kind: String, x: int, z: int, rot: int = 0) -> Vector2i:
	var r: Dictionary = bm.place(kind, Vector2i(x, z), rot)
	check(r["ok"], "place %s at %d,%d: %s" % [kind, x, z, r["reason"]])
	return Vector2i(x, z)


func _run(seconds: float) -> void:
	for _i in int(seconds * 60.0):
		sim.advance(MechSim.TICK)


func _total(id: String) -> int:
	var n: int = 0
	for c: Vector2i in s.buildings:
		n += int(Logistics.contents(s, c).get(id, 0))
	return n


func _entry(recipe: String) -> Dictionary:
	return {"state": SimBridge.crusher_initial_state(), "recipe": recipe, "done": 0, "in": {}, "out": {}}


func test_runs_are_atomic_and_conserve_material() -> void:
	var e: Dictionary = _entry("build_frame") # 2 timber + 2 nails -> 1 frame, 3 pieces of work
	e["in"] = {"timber": 5, "nails": 3}
	var ticks: int = 0
	while Processing.step(s, e, 60.0, 1) == 0 and ticks < 3000:
		ticks += 1
		if e["out"] != {} or e["in"] != {"timber": 5, "nails": 3}:
			check(false, "touched its buffers at tick %d" % ticks)
			return
	eq(ticks + 1, 720, "3 pieces at 60 rpm take 12 s")
	eq([e["in"], e["out"]], [{"timber": 3, "nails": 1}, {"frame": 1}], "one whole run")
	eq(Processing.step(s, e, 60.0, 3000), 0, "one nail is not enough")
	check(Processing.problem(e).to_lower().contains("nail"), Processing.problem(e))
	e["in"] = {"timber": 90, "nails": 90}
	e["out"] = {"frame": Processing.BUFFER_MAX - 1}
	eq(Processing.step(s, e, 60.0, 3000), 1, "one more fits")
	check(Processing.problem(e).contains("output full"), Processing.problem(e))
	eq(e["in"], {"timber": 88, "nails": 88}, "a full machine uses nothing")


func test_measured_rate_equals_the_recipe() -> void:
	for id: String in ["planks", "copper_plate", "build_wall", "timber"]:
		var e: Dictionary = _entry(id)
		for item: String in RecipeDB.RECIPES[id]["in"]:
			e["in"][item] = 99
		var runs: int = 0
		for _i in 3600:
			runs += Processing.step(s, e, 60.0, 1)
		eq(runs, int(RecipeDB.rate(id, 60.0)), "%s per minute at 60 rpm" % id)


func test_switching_a_recipe_gives_the_content_back() -> void:
	s.mode = GameSession.MODE_SURVIVAL
	Quests.grant_legacy(s)
	s.buildings[Vector2i(0, 0)] = {"kind": "sawmill", "rot": 0}
	var e: Dictionary = s.crusher_entry(Vector2i(0, 0))
	eq(e["recipe"], "planks", "a new sawmill saws planks")
	e["in"] = {"wood": 6}
	e["out"] = {"planks": 4}
	check(Processing.set_recipe(s, Vector2i(0, 0), "shingle")["ok"], "to shingles")
	eq([s.inventory.count("wood"), s.inventory.count("planks")], [6, 4], "content returned")
	eq(s.crusher_entry(Vector2i(0, 0))["in"], {}, "and gone from the machine")
	check(not Processing.set_recipe(s, Vector2i(0, 0), "blade")["ok"], "a sawmill cannot grind")


func test_splitter_deals_evenly_and_skips_full_sides() -> void:
	var src: Vector2i = _put("crate", -2, 0)
	_put("hopper", -1, 0)
	_put("splitter", 0, 0)
	var a: Vector2i = _put("crate", 1, 0)
	var b: Vector2i = _put("crate", 0, 1)
	var c: Vector2i = _put("crate", 0, -1)
	Logistics.crate_items(s.buildings[src])["stone"] = 90
	_run(75.0)
	var got: Array = [a, b, c].map(func(x: Vector2i) -> int: return Logistics.crate_total(s.buildings[x]))
	eq(_total("stone"), 90, "90 stones")
	check(got.max() - got.min() <= 1 and got.min() > 10, "even: %s" % [got])
	bm.configure(a, "limit", 10)
	Logistics.crate_items(s.buildings[a])["stone"] = 10
	var all: int = _total("stone")
	_run(60.0)
	eq(Logistics.crate_total(s.buildings[a]), 10, "a crate at its limit takes nothing")
	eq(_total("stone"), all, "nothing lost")


func test_merger_takes_turns_and_sorter_filters() -> void:
	for z: int in [-1, 1]:
		var box: Vector2i = _put("crate", 0, z * 3, 0)
		Logistics.crate_items(s.buildings[box])["ore" if z < 0 else "wood"] = 40
		_put("hopper", 0, z * 2, 1 if z < 0 else 3)
		_put("chute", 0, z, 1 if z < 0 else 3)
	_put("merger", 0, 0)
	var so: Vector2i = _put("sorter", 1, 0)
	bm.configure(so, "filter", "ore")
	var ahead: Vector2i = _put("crate", 2, 0)
	var right: Vector2i = _put("crate", 1, 1)
	_run(20.0)
	var ore: int = int(Logistics.crate_items(s.buildings[ahead]).get("ore", 0))
	var wood: int = int(Logistics.crate_items(s.buildings[right]).get("wood", 0))
	check(ore > 4 and absi(ore - wood) <= 2, "both lines move: %d ore, %d wood" % [ore, wood])
	eq([Logistics.crate_total(s.buildings[ahead]), Logistics.crate_total(s.buildings[right])], [ore, wood], "sorted")
	eq([_total("ore"), _total("wood")], [40, 40], "conserved")


func test_conveyor_corner_is_driven_and_carries() -> void:
	_put("crate", -2, 0)
	_put("hopper", -1, 0)
	_put("conveyor", 0, 0)
	_put("conveyor_corner", 1, 0, 1)
	_put("conveyor", 1, 1, 1)
	var end: Vector2i = _put("crate", 1, 2)
	_put("crank", 0, -1, 1)
	Logistics.crate_items(s.buildings[Vector2i(-2, 0)])["planks"] = 20
	sim.set_crank_driven(Vector2i(0, -1), true)
	_run(25.0)
	check(absf(sim.rpm_of(Vector2i(1, 1))) > 5.0, "the corner drives the next belt")
	check(Logistics.crate_total(s.buildings[end]) > 5, "planks around the corner: %d" % Logistics.crate_total(s.buildings[end]))
	eq(_total("planks"), 20, "conserved")


## Hammer -> assembler chain: starve it, block it, cut its power, repair it.
func test_bottlenecks_are_named_and_go_away() -> void:
	_put("crank", -3, 0)
	_put("junction", -2, 0)
	var saw: Vector2i = _put("sawmill", -1, 0)
	var box: Vector2i = _put("crate_small", 0, 0)
	sim.set_crank_driven(Vector2i(-3, 0), true)
	_run(3.0)
	var said: Callable = func() -> String: return "\n".join(sim.stats.bottlenecks())
	s.crusher_entry(saw)
	check(said.call().contains("waits for wood"), "starved: " + said.call())
	s.crusher_entry(saw)["in"] = {"wood": 99}
	_run(60.0)
	var does: float = sim.stats.measured(saw)
	var can: float = sim.stats.possible(saw)
	check(can > 1.0 and absf(does - can) < 0.25 * can, "measured %.1f of %.1f" % [does, can])
	Logistics.crate_items(s.buildings[box])["stone"] = 60 - Logistics.crate_total(s.buildings[box])
	s.crusher_entry(saw)["out"] = {"planks": 99}
	_run(1.0)
	check(said.call().contains("output is full"), "blocked: " + said.call())
	s.crusher_entry(saw)["out"] = {}
	sim.set_crank_driven(Vector2i(-3, 0), false)
	_run(20.0)
	check(said.call().contains("no speed"), "no power: " + said.call())
	sim.set_crank_driven(Vector2i(-3, 0), true)
	_run(4.0)
	eq(said.call(), "", "and all is well again")


## Crate -> hopper -> sawmill -> hopper -> assembler -> crate on one crank, measured. Each cause is
## made on purpose, named by the factory page and mended; more capacity shows the next limit.
func test_a_measured_chain_starves_blocks_stops_and_grows() -> void:
	var crank: Vector2i = _put("crank", -2, 0)
	for x in 5:
		_put("shaft" if x % 2 == 1 else "junction", x - 1, 0)
	var saw: Vector2i = _put("sawmill", 1, 1, 1)
	_put("hopper", 1, 2, 3)
	var logs: Vector2i = _put("crate", 1, 3)
	_put("hopper", 2, 1, 0)
	var one: Vector2i = _put("assembler", 3, 1, 1)
	var store: Vector2i = _put("crate_small", 3, 2)
	Processing.set_recipe(s, saw, "timber")
	Processing.set_recipe(s, one, "build_wall")
	Processing.put(s.crusher_entry(one), "peg", 80)
	Logistics.crate_items(s.buildings[logs])["wood"] = 6
	var said: Callable = func() -> String: return "\n".join(sim.stats.bottlenecks())
	sim.set_crank_driven(crank, true)
	_run(75.0)
	eq(Logistics.crate_total(s.buildings[logs]) + _total("wood"), 0, "the logs are used up")
	eq(_total("timber") + _total("wall"), 6, "every log is a timber or a wall")
	_run(240.0)
	check(said.call().contains("assembler waits for timber. It comes from the sawmill: WAITING: needs 1 wood"), "starved from upstream: " + said.call())
	Logistics.crate_items(s.buildings[logs])["wood"] = 80
	_run(90.0)
	var rpm: float = absf(sim.rpm_of(one))
	var walls: float = sim.stats.measured(one)
	var timber: float = sim.stats.measured(saw)
	check(walls > 1.0 and absf(walls - sim.stats.possible(one)) <= 1.0, "assembler works all the time: %.1f of %.1f" % [walls, sim.stats.possible(one)])
	check(timber > 2.0 * walls, "the saw could feed more: %.1f timber, %.1f walls a minute" % [timber, walls])
	var full: Dictionary = Logistics.crate_items(s.buildings[store])
	full["stone"] = 60 - Logistics.crate_total(s.buildings[store])
	s.crusher_entry(one)["out"] = {"wall": 99}
	_run(5.0)
	check(said.call().contains("assembler stands still: its output is full"), "blocked: " + said.call())
	full.clear()
	s.crusher_entry(one)["out"] = {}
	bm.remove(Vector2i(2, 0))
	_run(20.0)
	check(sim.rpm_of(one) == 0.0 and said.call().contains("assembler has material but no speed"), "power cut: " + said.call())
	_put("shaft", 2, 0)
	# A second assembler on the other side of the saw.
	_put("hopper", 0, 1, 2)
	var two: Vector2i = _put("assembler", -1, 1, 1)
	_put("crate_small", -1, 2)
	Processing.set_recipe(s, two, "build_wall")
	Processing.put(s.crusher_entry(two), "peg", 80)
	_run(100.0)
	var slow: float = absf(sim.rpm_of(one))
	var both: float = sim.stats.measured(one) + sim.stats.measured(two)
	check(slow < 0.7 * rpm and both < 1.2 * walls, "the arm is the next limit: %.1f walls at %.1f rpm" % [both, slow])
	# The crank is near its stall torque. A gear pair lets it turn faster with less torque.
	bm.remove(crank)
	_put("gears", -2, 0)
	sim.set_crank_driven(_put("crank", -3, 0), true)
	_run(100.0)
	var geared: float = sim.stats.measured(one) + sim.stats.measured(two)
	check(geared > 1.2 * walls, "geared down it makes more: %.1f after %.1f walls a minute" % [geared, walls])
	print("  measured chain: %.1f timber, %.1f walls a minute at %.1f rpm | two assemblers %.1f at %.1f rpm | with a gear pair %.1f at %.1f rpm" % [
		timber, walls, rpm, both, slow, geared, absf(sim.rpm_of(one))])


func test_plan_adds_up() -> void:
	var p: Dictionary = FactoryStats.plan("frame", 5.0, 60.0)
	near(p["raw"]["wood"], 10.0, 0.01, "10 wood a minute") # 2 timber each
	near(p["raw"]["ore"] / 5.0, 2.0 / 6.0 * 0.5 * 2.0 * 2.0, 0.01, "2 nails = 1/3 rod = 1/6 plate = 1/3 grit = 2/3 crushed ore")
	for step: Dictionary in p["steps"]:
		check(int(step["machines"]) >= step["exact"] and step["machines"] < step["exact"] + 1.0, "whole machines")


func test_saving_a_running_factory_keeps_every_piece() -> void:
	test_conveyor_corner_is_driven_and_carries()
	_put("crusher", 5, 5)
	Processing.set_recipe(s, Vector2i(5, 5), "gravel")
	s.crusher_entry(Vector2i(5, 5))["in"] = {"stone": 9}
	bm.configure(Vector2i(1, 2), "limit", 30)
	var want: String = JSON.stringify(s.to_payload(), "", true, true)
	check(SaveManager.save_game(s, SAVE)["ok"], "saved")
	var l: Dictionary = SaveManager.load_game(SAVE)
	if check(l["ok"], "loaded %s" % l["error"]):
		eq(JSON.stringify((l["session"] as GameSession).to_payload(), "", true, true), want, "the same world comes back")


# ------------------------------------------------------------------ buildings

func test_stairs_lead_to_the_next_storey() -> void:
	for x in 3:
		_put("stairs", x, 0, 0)
	check(not bm.check_place("stairs", Vector2i(3, 0), 0)["ok"], "three flights reach the storey")
	for z in 2:
		_put("post", 3, z, 0)
	bm.level = 1
	_put("floor", 3, 0)
	var y0: float = cm.gen.cell_height(Vector2i(0, 0))
	near(s.structures[Vector3i(3, 0, 20)]["y"], y0 + 2.5, 0.01, "the upper floor meets the last step")
	var feet: float = y0
	for i in 72:
		var x: float = 0.02 + i * 0.05
		check(not bm.rules.wall_at(x, 0.5, feet), "free at %.2f" % x)
		feet = bm.rules.walk_y(x, 0.5, feet)
	near(feet, y0 + 2.5, 0.01, "walked up")
	near(bm.rules.walk_y(3.5, 0.5, y0), y0, 0.05, "under the floor you stay below")
	bm.level = 0


func test_doors_open_walls_block() -> void:
	var key: Vector3i = BuildParts.key_of("door", Vector2i(0, 0), 0, 0)
	_put("door", 0, 0, 0)
	var y: float = cm.gen.cell_height(Vector2i(0, 0))
	check(bm.rules.wall_at(0.95, 0.5, y) and bm.rules.wall_at(1.05, 0.5, y), "a closed door blocks from both sides")
	bm.toggle_part(key)
	check(not bm.rules.wall_at(0.95, 0.5, y), "an open one does not")
	check(SaveManager.save_game(s, SAVE)["ok"], "saved")
	check(SaveManager.load_game(SAVE)["session"].structures[key].get("open", false), "and stays open")


func test_support_is_needed_and_kept() -> void:
	bm.level = 1
	check(not bm.check_place("floor", Vector2i(0, 0), 0)["ok"], "no floor in the air")
	bm.level = 0
	_put("wall", 0, 0, 0)
	bm.level = 1
	_put("floor", 0, 0)
	bm.level = 0
	for k: String in BuildingDB.STRUCTURES:
		check(["floor", "edge", "post", "beam", "roof", "step", "brace"].has(BuildingDB.STRUCTURES[k]["slot"]), "%s has a slot" % k)
