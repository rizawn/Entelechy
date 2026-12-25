extends "res://tests/plant_case.gd"
## Era 1.5 at its limits: reduction against direct drive, things taken away in the middle of a
## movement, and every reason a tap, boiler or fuse gives for standing still.


func test_reduction_trades_speed_for_torque() -> void:
	var per_minute: Dictionary = {}
	for geared in [false, true]:
		for n in [1, 2, 3]:
			_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
			var crank: Vector2i = _put("crank", -6, 0)
			_put("gears" if geared else "shaft", -5, 0)
			_put("shaft", -4, 0)
			var mills: Array[Vector2i] = []
			for i in n:
				_put("junction", -3 + i, 0)
				mills.append(_put("crusher", -3 + i, 1, 1))
				s.crusher_entry(mills[-1])["in"] = {"ore": 40}
			sim.set_crank_driven(crank, true)
			_run(60.0)
			var out: int = 0
			for c: Vector2i in mills:
				out += 40 - int(s.crusher_entry(c)["in"].get("ore", 0))
			var rpm: float = absf(sim.rpm_of(crank))
			var src: Dictionary = sim.readings(crank)["source"]
			check(out > 0, "the mills are driven")
			per_minute[[geared, n]] = [rpm, float(src["own"]), out]
			print("  BENCH %s, %d crushers: crank %.1f rpm, %.1f N*m, %.1f W, mill %.1f rpm, %d ore a minute" % ["gears 2:1" if geared else "direct", n, rpm, float(src["own"]) / maxf(rpm * TAU / 60.0, 0.01), src["own"], absf(sim.rpm_of(mills[0])), out])
	check(per_minute[[true, 3]][0] > per_minute[[false, 3]][0], "behind a reduction the hand turns more easily")
	check(per_minute[[true, 1]][2] < per_minute[[false, 1]][2], "one light load is quicker without it")


func test_an_arm_loses_nothing_when_things_are_taken_away() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_SURVIVAL))
	s.inventory.add("ore", 3)
	for kind: String in ["steam_inserter", "crate"]:
		s.inventory.add(kind, 2)
	var total: Callable = func() -> int:
		var n: int = s.inventory.count("ore")
		for c: Vector2i in s.buildings:
			n += int(Logistics.contents(s, c).get("ore", 0))
		return n
	var from: Vector2i = _put("crate", 2, 0)
	var arm: Vector2i = _put("steam_inserter", 0, 0)
	var to: Vector2i = _put("crate", -1, 0)
	s.inventory.remove("ore", 3)
	s.buildings[from]["items"] = {"ore": 3}
	s.buildings[arm]["steam"] = 2000.0
	_run(0.5)
	eq(String(s.buildings[arm].get("held", "")), "ore", "it has one")
	check(bm.remove(to)["ok"], "the target goes")
	_run(4.0)
	eq(total.call(), 3, "without a target it keeps the piece")
	check(PlantText.diagnose(sim, arm).begins_with("OUTPUT BLOCKED"), PlantText.diagnose(sim, arm))
	check(bm.remove(from)["ok"], "the source goes, its pieces come back")
	eq(total.call(), 3, "nothing lost")
	check(bm.remove(arm)["ok"], "the arm goes with its piece")
	eq(s.inventory.count("ore"), 3, "all three are in the bag, once")


func test_a_belt_against_a_pipe_still_fills_for_the_arms() -> void:
	var from: Vector2i = _put("crate", -3, 0)
	_put("hopper", -2, 0)
	_put("conveyor", -1, 0)
	_put("water_tank", 0, 0)
	_put("crank", -1, -1, 1)
	sim.set_crank_driven(Vector2i(-1, -1), true)
	var arm: Vector2i = _put("steam_inserter", -1, 2, 3)
	var to: Vector2i = _put("crate", -1, 3)
	s.buildings[from]["items"] = {"ore": 6}
	for _i in 40:
		s.buildings[arm]["steam"] = 2000.0
		_run(1.0)
	eq(int(Logistics.crate_items(s.buildings[to]).get("ore", 0)), 6, "all of it came by belt and arm")


func test_a_steam_assembler_stops_when_nobody_takes_its_cable() -> void:
	var asm: Vector2i = _put("steam_assembler", 1, 0)
	Processing.set_recipe(s, asm, "steam_cable")
	var out: int = 0
	s.crusher_entry(asm)["out"] = {"insulated_cable": Processing.BUFFER_MAX - 3}
	for i in 60:
		if i == 40:
			out = int(s.crusher_entry(asm)["out"]["insulated_cable"])
		s.crusher_entry(asm)["in"] = {"copper_wire": 10, "rubber_sheet": 10}
		s.buildings[asm]["steam"] = 6000.0
		_run(1.0)
	eq(int(s.crusher_entry(asm)["out"].get("insulated_cable", 0)), out, "full at %d: %s" % [out, PlantText.diagnose(sim, asm)])
	check(PlantText.diagnose(sim, asm).to_lower().contains("full"), PlantText.diagnose(sim, asm))


func test_a_tap_fills_one_cup_and_ends_with_the_tree() -> void:
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE), false)
	var tree_: Dictionary = {}
	for ring in 40:
		for x in range(-ring, ring + 1):
			for z: int in ([-ring, ring] if absi(x) < ring else range(-ring, ring + 1)):
				for r: Dictionary in cm.gen.chunk_resources(Vector2i(x, z)):
					if tree_.is_empty() and r["kind"] == "latex_tree":
						tree_ = r
		if not tree_.is_empty():
			break
	check(not tree_.is_empty(), "there is a latex tree")
	cm.load_all_around(tree_["pos"])
	var at: Vector2i = BuildManager.cell_of(tree_["pos"])
	var tap: Vector2i = _put("tree_tap", at.x, at.y)
	check(PlantText.diagnose(sim, tap).begins_with("NO CUP"), PlantText.diagnose(sim, tap))
	s.buildings[tap]["fit"] = true
	_run(400.0)
	eq(int(s.buildings[tap]["tray"]["latex"]), PlantSim.CUP, "a full cup and no more")
	check(PlantText.diagnose(sim, tap).begins_with("FULL"), PlantText.diagnose(sim, tap))
	s.buildings[tap]["tray"] = {"latex": 1}
	for _i in 60:
		if int(s.depleted.get(tree_["id"], 1)) > 0:
			cm.gather(tree_["id"])
	_run(200.0)
	eq(int(s.buildings[tap]["tray"]["latex"]), 1, "a felled tree gives nothing")
	check(PlantText.diagnose(sim, tap).begins_with("FELLED"), PlantText.diagnose(sim, tap))


func test_a_fuse_opens_stays_open_and_is_set_again() -> void:
	var conv: Vector2i = _put("steam_converter", 0, 0)
	var fuse: Vector2i = _put("fuse_module", 2, 0)
	var lamp: Vector2i = _put("electric_lamp", 3, 2)
	_link(conv, fuse, "insulated_cable")
	_link(fuse, lamp, "insulated_cable")
	for i in 6: # held still they ask for the most
		_put("small_motor", 6, i * 2 - 4)
		s.buildings[_put("brake", 7, i * 2 - 4)]["on"] = true
		_link(fuse if i == 0 else Vector2i(6, i * 2 - 6), Vector2i(6, i * 2 - 4), "insulated_cable")
	for _i in 10:
		s.buildings[conv]["steam"] = 16000.0
		_run(1.0)
	print("  BENCH fuse: %s" % PlantText.diagnose(sim, fuse))
	check(s.buildings[fuse].get("tripped", false), "too much opens it")
	near(float(s.buildings[lamp].get("volts", 0.0)), 0.0, 0.5, "dark behind the open fuse")
	_reload()
	check(s.buildings[fuse].get("tripped", false), "it is open in a saved game too")
	eq((s.buildings[fuse]["links"] as Array).size(), 2, "cables are saved")
	for i in 6:
		bm.remove(Vector2i(6, i * 2 - 4))
	bm.configure(fuse, "tripped", null)
	for _i in 3:
		s.buildings[conv]["steam"] = 16000.0
		_run(1.0)
	check(float(s.buildings[lamp]["volts"]) > 40.0, "set again with less on it: %.1f V" % float(s.buildings[lamp]["volts"]))


func test_a_boiler_says_why_it_gives_no_steam() -> void:
	var b: Vector2i = _put("boiler", -6, 0)
	var said: PackedStringArray = [PlantText.diagnose(sim, b)]
	s.buildings[b]["water"] = 20.0
	said.append(PlantText.diagnose(sim, b))
	Logistics.stoke(s.buildings[b], "coal", 10)
	_run(5.0)
	said.append(PlantText.diagnose(sim, b))
	print("  BENCH boiler says: ", said)
	check(said[0] != said[1] and said[1] != said[2], "a reason of its own for no water, no fire, not hot yet")
	var valve: Vector2i = _put("steam_valve", -5, 0)
	var crank: Vector2i = _put("steam_crank", -4, 0)
	bm.configure(valve, "on", false)
	_run(400.0)
	near(sim.rpm_of(crank), 0.0, 0.01, "nothing passes a closed valve")
	check(float(s.buildings[b]["steam"]) <= float(BuildingDB.INFO["boiler"]["joules"]) + 0.01, "it never holds more than it can")
	bm.configure(valve, "on", true)
	_run(5.0)
	check(absf(sim.rpm_of(crank)) > 10.0, "open, it turns")
