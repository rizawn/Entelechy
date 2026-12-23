extends TestCase
## Era 1.5: water, fire, steam, the pilot current, arms, docking, deposits and upper floors.

const SAVE: String = "user://test_steam/world.json"
var cm: ChunkManager = null
var bm: BuildManager = null
var sim: MechSim = null
var s: GameSession = null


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


func _world(session: GameSession, clear: bool = true) -> void:
	_drop()
	s = session
	cm = ChunkManager.new()
	tree.root.add_child(cm)
	cm.setup(s.make_gen(), s.depleted, 1)
	cm.load_all_around(Vector3.ZERO)
	if clear:
		for c: Vector2i in cm.chunks:
			cm.get_chunk(c).resources.clear()
	bm = BuildManager.new()
	tree.root.add_child(bm)
	bm.setup(s, cm)
	sim = MechSim.new()
	tree.root.add_child(sim)
	sim.setup(s, bm)


func _put(kind: String, x: int, z: int, rot: int = 0, storey: int = 0) -> Vector2i:
	bm.level = storey if BuildingDB.is_structure(kind) else 0
	var c: Vector2i = Vector2i(x, z) if BuildingDB.is_structure(kind) else BuildingDB.on_storey(Vector2i(x, z), storey)
	var r: Dictionary = bm.place(kind, c, rot)
	check(r["ok"], "place %s at %d,%d: %s" % [kind, x, z, r["reason"]])
	return c


func _link(a: Vector2i, b: Vector2i, item: String) -> void:
	eq(Ports.link_problem(s.buildings, a, b, item), "", "%s fits" % item)
	bm.configure(a, "links", (s.buildings[a].get("links", []) as Array) + [{"to": b, "item": item, "n": Ports.link_length(a, b), "fill": 0.0}])


func _run(seconds: float) -> void:
	for _i in int(seconds * 60.0):
		sim.advance(MechSim.TICK)


func _reload() -> void:
	check(SaveManager.save_game(s, SAVE)["ok"], "saved")
	var r: Dictionary = SaveManager.load_game(SAVE)
	check(r["ok"], "loaded: %s" % r.get("error", ""))
	_world(r["session"])


## Boiler with fire and water, steam running to +X.
func _boiler(x: int, z: int) -> Vector2i:
	var c: Vector2i = _put("boiler", x, z)
	s.buildings[c]["water"] = 20.0
	s.buildings[c]["heat"] = 240000.0 # at the boil already
	s.ledger["fuel"] = float(s.ledger.get("fuel", 0.0)) + 240000.0
	Logistics.stoke(s.buildings[c], "coal", 10)
	return c


## Energy book: what came in as fuel is in the vessels, was lost, was used, or lies in the fire.
func _energy_gap() -> float:
	var l: Dictionary = s.ledger
	return float(l.get("fuel", 0.0)) - sim.plant.stocks()["energy"] - float(l.get("lost", 0.0)) - float(l.get("steam_used", 0.0)) - float(l.get("steam_lost", 0.0)) - float(l.get("fire_work", 0.0))


func test_crank_carries_loads_until_torque_runs_out() -> void:
	# 40 N*m at a standstill, 75 rpm without load: more machines mean less speed, not a fixed limit.
	var speeds: Array[float] = []
	for n in [1, 2, 3]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		_put("crank", -6, 0)
		for i in n:
			_put("junction", -5 + i, 0)
			var c: Vector2i = _put("crusher", -5 + i, 1, 1)
			s.crusher_entry(c)["in"] = {"ore": 20}
		sim.set_crank_driven(Vector2i(-6, 0), true)
		_run(8.0)
		speeds.append(absf(sim.rpm_of(Vector2i(-6, 0))))
		var src: Dictionary = sim.readings(Vector2i(-6, 0))["source"]
		check(float(src["own"]) < 80.0, "never more than an arm gives: %.1f W" % float(src["own"]))
		print("  BENCH crank with %d crushers: %.1f rpm, %.1f W" % [n, speeds[-1], src["own"]])
	check(speeds[0] > speeds[1] and speeds[1] > speeds[2] and speeds[0] > 20.0, "each load costs speed: %s" % [speeds])


func test_bucket_to_crate_by_steam() -> void:
	var boiler: Vector2i = _boiler(-6, 0)
	_put("steam_pipe", -5, 0)
	var crank: Vector2i = _put("steam_crank", -4, 0)
	_put("junction", -3, 0)
	var mill: Vector2i = _put("crusher", -2, 0)
	s.crusher_entry(mill)["in"] = {"ore": 12}
	_put("conveyor", -1, 0)
	_put("conveyor", 0, 0)
	var crate: Vector2i = _put("crate", 1, 0)
	_put("shaft", -3, 1, 1) # around the crusher to the belts
	for x in [-3, -2, -1]:
		_put("junction", x, 2)
	_put("shaft", -1, 1, 1)
	_run(30.0)
	check(float(s.buildings[boiler]["steam"]) > 0.0, "steam rises: %s" % PlantText.diagnose(sim, boiler))
	check(absf(sim.rpm_of(crank)) > 20.0, "it turns: %.1f rpm, %s" % [sim.rpm_of(crank), sim.diagnose(crank)])
	_run(60.0)
	check(Logistics.crate_total(s.buildings[crate]) >= 10, "crushed ore arrives by itself: %d" % Logistics.crate_total(s.buildings[crate]))
	check(int(s.stats.get("made_by_steam", 0)) >= 10, "counted as made with steam")
	near(_energy_gap(), 0.0, 50.0, "no energy appears or goes missing")
	var before: Dictionary = s.buildings[boiler].duplicate(true)
	_reload()
	for k: String in ["water", "steam", "fuel", "heat"]:
		near(float(s.buildings[boiler][k]), float(before[k]), 0.01, "%s is saved" % k)
	s.buildings[boiler].merge({"on": false, "steam": 0.0, "heat": 0.0}, true)
	bm.buildings_changed.emit()
	_run(120.0)
	near(sim.rpm_of(crank), 0.0, 1.0, "without fire the line stops")


func test_steam_is_shared_and_never_made_from_nothing() -> void:
	_boiler(-6, 0)
	_put("steam_junction", -5, 0)
	_put("steam_relief", -5, -1, 1)
	for z in [1, 2, 3]:
		_put("steam_junction", -5, z)
		_put("steam_crank", -4, z)
		_put("load", -3, z)
		bm.configure(Vector2i(-3, z), "on", true)
	_run(90.0)
	var power: float = 0.0
	for z in [1, 2, 3]:
		power += float(sim.readings(Vector2i(-4, z))["source"]["own"])
	check(power > 150.0 and power < 2400.0 * 0.2 + 1.0, "three cranks share one boiler: %.0f W" % power)
	near(_energy_gap(), 0.0, 100.0, "the energy book closes")


func test_wrong_ports_do_not_join() -> void:
	_put("water_pipe", 0, 0)
	_put("steam_pipe", 1, 0)
	_run(0.2)
	check(PlantText.diagnose(sim, Vector2i(1, 0)).begins_with("WRONG PORT"), PlantText.diagnose(sim, Vector2i(1, 0)))
	_put("electric_lamp", 3, 0)
	check(Ports.link_problem(s.buildings, Vector2i(0, 0), Vector2i(3, 0), "insulated_cable") != "", "a cable does not fit a pipe")
	check(Ports.link_problem(s.buildings, Vector2i(0, 0), Vector2i(1, 0), "water_hose") != "", "a water hose does not fit steam")


func test_water_runs_down_and_a_siphon_needs_priming() -> void:
	var high: Vector2i = _put("water_tank", -4, 0)
	var low: Vector2i = _put("fluid_junction", -3, 0)
	var tank: Vector2i = _put("water_tank", -2, 0)
	s.buildings[high]["water"] = 100.0
	_run(180.0)
	near(float(s.buildings[high]["water"]), float(s.buildings[tank]["water"]), 15.0, "level tanks even out")
	near(float(s.buildings[high]["water"]) + float(s.buildings[tank]["water"]) + float(s.buildings[low]["water"]), 100.0, 0.001, "no water is lost")
	s.buildings[high]["water"] = 0.0
	s.buildings[low]["water"] = 0.0
	s.buildings[tank]["water"] = 40.0 # below the highest point of the hose
	var far: Vector2i = _put("water_tank", 3, 0)
	_link(tank, far, "water_hose")
	_run(5.0)
	near(float(s.buildings[far].get("water", 0.0)), 0.0, 0.001, "an empty hose does not start by itself")
	eq(sim.plant.prime(tank), "", "primed by hand")
	_run(60.0)
	check(float(s.buildings[far]["water"]) > 1.0, "then it runs: %.1f" % float(s.buildings[far]["water"]))
	near(sim.plant.stocks()["water"] + float(s.ledger.get("spilled", 0.0)), 40.0, 0.01, "all water is accounted for")


func test_beam_pump_takes_work() -> void:
	var low: Vector2i = _put("water_tank", -4, 0)
	_put("beam_water_pump", -3, 0)
	var top: Vector2i = _put("water_tank", -2, 0)
	s.buildings[low]["water"] = 60.0
	_put("crank", -3, 1, 3)
	_run(3.0)
	near(float(s.buildings[top].get("water", 0.0)), 0.0, 0.001, "a still pump holds")
	sim.set_crank_driven(Vector2i(-3, 1), true)
	_run(30.0)
	check(float(s.buildings[top]["water"]) > 5.0, "it pumps: %.1f" % float(s.buildings[top]["water"]))
	near(sim.plant.stocks()["water"], 60.0, 0.01, "what leaves one tank is in the other")


func test_kiln_needs_fuel_and_leaves_ash() -> void:
	var k: Vector2i = _put("brick_kiln", 0, 0)
	s.crusher_entry(k)["in"] = {"clay": 10}
	_run(20.0)
	check((s.crusher_entry(k)["out"] as Dictionary).is_empty(), "no fire, no brick")
	Logistics.stoke(s.buildings[k], "coal", 4)
	_run(240.0)
	eq(int(s.crusher_entry(k)["out"].get("fired_brick", 0)), 10, "ten clay give ten bricks")
	var f: Vector2i = _put("stone_furnace", 3, 0)
	Processing.set_recipe(s, f, "refined_iron")
	s.crusher_entry(f)["in"] = {"iron_ore": 4}
	Logistics.stoke(s.buildings[f], "coal", 4)
	_run(30.0)
	check(PlantText.diagnose(sim, f).begins_with("INCOMPLETE"), "a furnace needs its crucible")
	bm.configure(f, "fit", true)
	_run(120.0)
	eq(int(s.crusher_entry(f)["out"].get("refined_iron", 0)), 2, "then it refines")


func test_pilot_current_has_a_limit() -> void:
	var conv: Vector2i = _put("steam_converter", 0, 0)
	var meter: Vector2i = _put("electric_meter", 2, 0)
	_link(conv, meter, "insulated_cable")
	var lamps: Array[Vector2i] = []
	for i in 6:
		lamps.append(_put("electric_lamp", 4, i - 2))
		_link(meter, lamps[-1], "insulated_cable")
	s.buildings[conv]["steam"] = 16000.0
	_run(1.0)
	var net: Dictionary = sim.plant.current.island(meter)
	check(float(net["used"]) > 100.0 and float(net["used"]) < 125.0, "six lamps: %.1f W" % float(net["used"]))
	check(float(net["given"]) > float(net["used"]), "cables lose a little")
	# five motors with work to do
	for i in 5:
		var m: Vector2i = _put("small_motor", 6, i * 2 - 4)
		var load_: Vector2i = _put("sifter", 7, i * 2 - 4)
		s.crusher_entry(load_)["in"] = {"crushed_ore": 20}
		_link(lamps[clampi(i, 0, 5)], m, "insulated_cable")
	for _k in 20:
		s.buildings[conv]["steam"] = 16000.0
		_run(1.0)
	net = sim.plant.current.island(meter)
	print("  BENCH five motors and six lamps: cap %.0f W, wanted %.0f W, given %.0f W, used %.0f W, %.1f V" % [net["cap"], net["wanted"], net["given"], net["used"], s.buildings[meter]["volts"]])
	check(float(net["given"]) <= PilotCurrent.DYNAMO_W + 0.5, "never above the converter's limit: %.1f" % float(net["given"]))
	check(float(sim.readings(Vector2i(6, 0))["source"]["own"]) > 5.0, "motors do work: %.1f W" % float(sim.readings(Vector2i(6, 0))["source"]["own"]))
	bm.configure(meter, "links", null)
	_run(5.0)
	near(float(s.buildings[lamps[0]].get("volts", 0.0)), 0.0, 0.5, "cut off, dark")


func test_second_dynamo_is_refused() -> void:
	var a: Vector2i = _put("steam_converter", 0, 0)
	var b: Vector2i = _put("steam_converter", 0, 3)
	_link(a, b, "insulated_cable")
	s.buildings[a]["steam"] = 16000.0
	s.buildings[b]["steam"] = 16000.0
	_run(0.5)
	check(PlantText.diagnose(sim, a).begins_with("TWO SOURCES"), PlantText.diagnose(sim, a))


func test_dynamo_takes_more_than_it_gives() -> void:
	_boiler(-6, 0)
	var engine: Vector2i = _put("steam_engine", -4, 0)
	var dyn: Vector2i = _put("small_dynamo", -3, 0)
	var pole: Vector2i = _put("power_pole", -1, 0)
	_link(dyn, pole, "insulated_cable")
	for i in 4:
		_link(pole, _put("electric_lamp", 0, i), "insulated_cable")
	_run(60.0)
	var used: float = sim.plant.current.island(pole)["used"]
	check(used > 60.0, "four lamps burn: %.1f W, %s" % [used, PlantText.diagnose(sim, dyn)])
	var l: Dictionary = s.ledger
	check(float(l["current_made"]) <= float(l["shaft_to_dynamo"]) * 0.7501, "no free current: %.0f of %.0f J" % [l["current_made"], l["shaft_to_dynamo"]])
	check(float(l["shaft_from_steam"]) <= float(l["steam_used"]) * 0.2001, "no free work")
	check(absf(sim.rpm_of(engine)) > 60.0, "the engine runs")


func test_inserter_moves_one_piece_and_freezes_without_steam() -> void:
	var from: Vector2i = _put("crate", 2, 0)
	var arm: Vector2i = _put("steam_inserter", 0, 0)
	var to: Vector2i = _put("crate", -1, 0)
	s.buildings[from]["items"] = {"ore": 8, "wood": 2}
	bm.configure(arm, "filter", "ore")
	_run(5.0)
	eq(Logistics.crate_total(s.buildings[to]), 0, "no steam, no swing")
	s.buildings[arm]["steam"] = 2000.0
	_run(0.8)
	eq(String(s.buildings[arm].get("held", "")), "ore", "it holds one piece")
	s.buildings[arm]["steam"] = 0.0
	var half: float = s.buildings[arm]["cycle"]
	_run(3.0)
	near(float(s.buildings[arm]["cycle"]), half, 0.0001, "and stays exactly there")
	_reload()
	eq(String(s.buildings[arm].get("held", "")), "ore", "also in a saved game")
	for _i in 30:
		s.buildings[arm]["steam"] = 2000.0
		_run(1.0)
	eq(int(Logistics.crate_items(s.buildings[to]).get("ore", 0)), 8, "all ore moved")
	eq(int(Logistics.crate_items(s.buildings[from]).get("wood", 0)), 2, "the filter left the wood")


func test_cable_line_runs_by_itself() -> void:
	_boiler(-6, 0)
	for x in [-5, -4, -3]:
		_put("steam_junction", x, 0)
	var asm: Vector2i = _put("steam_assembler", 1, 0)
	_put("steam_junction", -2, 0)
	_put("steam_junction", -1, 0)
	Processing.set_recipe(s, asm, "steam_cable")
	var stock: Vector2i = _put("crate", 1, -3)
	var arm: Vector2i = _put("steam_inserter", 1, -1, 3) # looks away from the assembler, drops behind itself
	_put("steam_junction", 0, -1)
	_put("steam_junction", -1, -1)
	s.buildings[stock]["items"] = {"copper_wire": 20, "rubber_sheet": 10}
	var out: Vector2i = _put("crate", 2, 0)
	_run(240.0)
	check(int(Logistics.crate_items(s.buildings[out]).get("insulated_cable", 0)) >= 12, "cable in the crate: %d (%s / %s)" % [int(Logistics.crate_items(s.buildings[out]).get("insulated_cable", 0)), PlantText.diagnose(sim, asm), PlantText.diagnose(sim, arm)])


func test_belts_dock_to_every_machine() -> void:
	for kind: String in ["crusher", "sawmill", "assembler", "sifter", "lathe", "trip_hammer", "grinder"]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		var m: Vector2i = _put(kind, 0, 0)
		_put("conveyor", 1, 0)
		var ps: Array = Ports.of(m, s.buildings[m]).filter(func(p: Dictionary) -> bool: return p["kind"] == "item" and p["flow"] == "out")
		check(Ports.meets(ps[0], Vector2i(1, 0), s.buildings[Vector2i(1, 0)]), "%s hands over to a belt" % kind)
		near(ps[0]["height"], Ports.BELT_Y, 0.001, "same height")
		var id: String = RecipeDB.product(s.crusher_entry(m)["recipe"])
		s.crusher_entry(m)["out"] = {id: 1}
		_run(0.2)
		eq(Logistics.items_of(s.buildings[Vector2i(1, 0)]).size(), 1, "%s: one %s is on the belt" % [kind, id])
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
	_put("crusher", 0, 0)
	_put("conveyor", 1, 0, 2) # runs into the crusher's output side
	var out: Dictionary = Ports.of(Vector2i.ZERO, s.buildings[Vector2i.ZERO]).filter(func(p: Dictionary) -> bool: return p["kind"] == "item" and p["flow"] == "out")[0]
	check(not Ports.meets(out, Vector2i(1, 0), s.buildings[Vector2i(1, 0)]), "a belt that comes the other way does not dock")


func test_belt_climbs_a_storey() -> void:
	for x in [-3, -2, -1, 0, 3, 4, 5]:
		for d in [0, 2]:
			if x >= 3:
				_put("wall", x, 0, 1 if d == 0 else 3)
	for x in [3, 4, 5]:
		_put("floor", x, 0, 0, 1)
	_put("inclined_conveyor", 0, 0)
	_put("conveyor", 3, 0, 0, 1)
	var top: Vector2i = _put("crate", 4, 0, 0, 1)
	_put("crank", 0, 1, 3)
	sim.set_crank_driven(Vector2i(0, 1), true)
	_put("crate", -2, 0)
	s.buildings[Vector2i(-2, 0)]["items"] = {"ore": 6}
	_put("hopper", -1, 0)
	_put("crank", 5, 0, 2, 0)
	bm.level = 1
	check(not bm.check_place("crank", BuildingDB.on_storey(Vector2i(5, 0), 1), 0)["ok"], "a shaft machine needs a mount upstairs")
	_put("upper_floor_mount", 5, 0, 0, 1)
	check(bm.check_place("crank", BuildingDB.on_storey(Vector2i(5, 0), 1), 0)["ok"], "then it stands")
	_run(40.0)
	eq(Logistics.crate_total(s.buildings[top]), 6, "all ore came up, the incline drives the belt behind it")


func test_drill_uses_a_patch_up() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE), false)
	var found: Dictionary = {}
	for z in range(-3, 4):
		for x in range(-3, 4):
			for r: Dictionary in Deposits.of_chunk(cm.gen, Vector2i(x, z), []):
				if r["kind"] == "sand" and found.is_empty():
					cm.load_all_around(r["pos"])
					if bm.check_place("drill", Vector2i(floori(r["pos"].x), floori(r["pos"].z)), 0)["ok"]:
						found = r
	check(not found.is_empty(), "a sand patch lies near the start")
	var cell: Vector2i = Vector2i(floori(found["pos"].x), floori(found["pos"].z))
	cm.get_resource(found["id"])["remaining"] = 2
	_put("drill", cell.x, cell.y)
	var e: Dictionary = s.crusher_entry(cell)
	eq(e["recipe"], "drill_sand", "it knows what lies below")
	s.buildings[cell]["vein"] = found["id"]
	for _i in 4000:
		Processing.step(s, e, 60.0, 1, sim._dig.bind(cell))
	eq(int(s.depleted[found["id"]]), 0, "the patch is used up")
	eq(int(e["out"].get("sand", 0)), 4, "and gave exactly what it held")
	check(Processing.problem(e).begins_with("USED UP"), "the drill says so")


func test_every_start_has_what_era_15_needs() -> void:
	for seed_ in [1, 7, 42, 99, 12345]:
		var gen: WorldGen = WorldGen.new(seed_)
		var kinds: Dictionary = {}
		for z in range(-4, 5):
			for x in range(-4, 5):
				for r: Dictionary in gen.chunk_resources(Vector2i(x, z)):
					if Deposits.KINDS.has(r["kind"]):
						kinds[r["kind"]] = int(kinds.get(r["kind"], 0)) + 1
		check(kinds.size() == Deposits.KINDS.size(), "seed %d: %s" % [seed_, kinds])


func test_custom_drive_ratio_is_real() -> void:
	_put("crank", -3, 0)
	var d: Vector2i = _put("custom_drive", -2, 0)
	var out: Vector2i = _put("load", -1, 0)
	sim.set_crank_driven(Vector2i(-3, 0), true)
	_run(2.0)
	near(sim.rpm_of(out), 0.0, 0.01, "an empty frame passes nothing on")
	bm.configure(d, "gears", ["gear_large", "gear_wood"])
	_run(6.0)
	near(absf(sim.rpm_of(out) / sim.rpm_of(Vector2i(-3, 0))), 2.0, 0.02, "24 on 12 teeth doubles the speed")
	bm.configure(d, "gears", ["gear_wood", "iron_gear"])
	_run(6.0)
	near(absf(sim.rpm_of(out) / sim.rpm_of(Vector2i(-3, 0))), 0.75, 0.02, "12 on 16 slows it down")
