extends "res://tests/plant_case.gd"
## Water, boilers and steam as whole chains: every port in every direction, siphons, a line from a
## lake to a working mill, several consumers on one boiler, and what happens when something is cut.

const LINE_PARTS: PackedStringArray = ["water_pipe", "fluid_junction", "water_valve", "siphon_valve", "check_valve", "water_meter", "drain_valve"]
var lake: Vector2i # a cell at the edge of open water


func _pad(x0: int, z0: int, x1: int, z1: int, y: float = 8.0) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			bm.add_part("heavy_foundation", Vector2i(x, z), 0, 0, y)


func _give(c: Vector2i, medium: String) -> void:
	s.buildings[c][medium] = PlantSim.capacity(s.buildings[c], medium)


## A full vessel beside every side of a part, one at a time: it fills exactly through its ports.
func _every_side(medium: String, source: String) -> void:
	for kind: String in BuildingDB.kinds():
		var info: Dictionary = BuildingDB.INFO[kind]
		if info.get(medium) == null or BuildingDB.digs(kind) or kind in ["water_intake", "waterwheel", "hydro_turbine"] or PlantSim.capacity({"kind": kind}, medium) <= 0.0:
			continue
		var why: String = ""
		for rot in 4:
			_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
			_pad(-5, -5, 5, 5)
			var c: Vector2i = _put(kind, 0, 0, rot)
			var b: Dictionary = s.buildings[c]
			var own: Array[Vector2i] = BuildingDB.cells_of(c, b)
			var open: Dictionary = {} # neighbouring cell with a port towards it
			for side: Array in BuildingDB.pipe_sides(c, b, medium):
				open[side[0] + BuildingDB.DIRS[side[1]]] = true
			for o: Vector2i in own:
				for d: Vector2i in BuildingDB.DIRS:
					if own.has(o + d) or s.buildings.has(o + d):
						continue
					b[medium] = 0.0
					b["on"] = true
					var v: Vector2i = _put(source, o.x + d.x, o.y + d.y)
					var gives: bool = kind in ["fill_funnel", "condenser"] or (medium == "steam" and (BuildingDB.like(kind) == "boiler" or kind == "heat_exchanger"))
					_give(c if gives else v, medium)
					_run(1.0)
					var got: bool = float(s.buildings[v].get(medium, 0.0)) > 0.0 if gives else float(s.buildings[c].get(medium, 0.0)) > 0.0
					if got != open.has(o + d) and kind != "check_valve": # that one has a front and a back
						why = "turned %d, side %s of %s: %s although %s" % [rot, d, o, "passes" if got else "passes nothing", "no port is there" if got else "a port is there"]
					bm.remove(v)
		note("ports_" + medium, kind, why == "", why)


func test_water_ports_of_every_part_in_every_direction() -> void:
	_every_side("water", "water_tank")


func test_steam_ports_of_every_part_in_every_direction() -> void:
	_every_side("steam", "steam_buffer")


func test_every_valve_shuts_opens_and_saves_its_state() -> void:
	for t: Array in [["water_valve", "water", "water_tank"], ["siphon_valve", "water", "water_tank"], ["steam_valve", "steam", "steam_buffer"], ["isolation_valve", "steam", "steam_buffer"]]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		_pad(-3, -2, 3, 2)
		var a: Vector2i = _put(t[2], -1, 0)
		var v: Vector2i = _put(t[0], 0, 0)
		var b: Vector2i = _put(t[2], 1, 0)
		bm.configure(v, "on", false)
		_give(a, t[1])
		_run(20.0)
		var shut: float = float(s.buildings[b].get(t[1], 0.0))
		_reload()
		var kept: bool = not s.buildings[v].get("on", true)
		_run(5.0)
		shut += float(s.buildings[b].get(t[1], 0.0))
		bm.configure(v, "on", true)
		_run(20.0)
		var open: float = float(s.buildings[b].get(t[1], 0.0))
		note("functional", t[0], shut == 0.0 and kept and open > 1.0, "shut %.2f, kept %s, open %.2f" % [shut, kept, open])


func test_siphon_in_ten_situations() -> void:
	# [name, y of the source, y of the goal, primed, litres in the source, litres in the goal, runs]
	for t: Array in [["above, primed", 9.0, 8.0, true, 150.0, 0.0, true], ["above, not primed", 9.0, 8.0, false, 20.0, 0.0, false],
			["equal height, same level", 8.0, 8.0, true, 100.0, 100.0, false], ["equal height, fuller source", 8.0, 8.0, true, 180.0, 20.0, true],
			["goal higher", 8.0, 10.0, true, 180.0, 0.0, false], ["empty source", 9.0, 8.0, true, 0.0, 0.0, false], ["full goal", 9.0, 8.0, true, 150.0, 200.0, false]]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		_pad(-2, -1, -1, 1, t[1])
		_pad(2, -1, 3, 1, t[2])
		var a: Vector2i = _put("water_tank", -1, 0)
		var b: Vector2i = _put("water_tank", 2, 0)
		_link(a, b, "water_hose")
		s.buildings[a]["water"] = t[4]
		s.buildings[b]["water"] = t[5]
		_run(0.2)
		if t[3]:
			sim.plant.prime(a)
		var was: float = float(s.buildings[b]["water"])
		var total: float = sim.plant.stocks()["water"]
		_run(30.0)
		var ran: bool = float(s.buildings[b]["water"]) > was + 1.0
		note("siphon", t[0], ran == t[6], "goal from %.1f to %.1f l" % [was, s.buildings[b]["water"]])
		note("siphon_water", t[0], absf(sim.plant.stocks()["water"] + float(s.ledger.get("spilled", 0.0)) - total) < 0.01, "%.3f l of %.3f" % [sim.plant.stocks()["water"], total])
	# closed at its end, opened again, hose taken off and tied again
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
	_pad(-2, -1, -1, 1, 9.0)
	_pad(2, -1, 4, 1, 8.0)
	var top: Vector2i = _put("water_tank", -1, 0)
	var end: Vector2i = _put("siphon_valve", 2, 0)
	var low: Vector2i = _put("water_tank", 3, 0)
	s.buildings[top]["water"] = 150.0
	_link(top, end, "water_hose")
	_run(0.2)
	eq(sim.plant.prime(top), "", "primed")
	bm.configure(end, "on", false)
	_run(20.0)
	note("siphon", "closed valve", float(s.buildings[low].get("water", 0.0)) < 0.01, "%.2f l came through" % float(s.buildings[low].get("water", 0.0)))
	bm.configure(end, "on", true)
	_run(20.0)
	var there: float = s.buildings[low]["water"]
	note("siphon", "opened again without priming", there > 2.0, "%.2f l" % there)
	bm.configure(top, "links", [])
	_run(10.0)
	there = s.buildings[low]["water"]
	_run(10.0)
	note("siphon", "hose off", absf(float(s.buildings[low]["water"]) - there) < 0.01, "still runs")
	_link(top, end, "water_hose")
	_run(0.2)
	sim.plant.prime(top)
	_run(20.0)
	note("siphon", "hose tied again", float(s.buildings[low]["water"]) > there + 2.0, "%.2f to %.2f l" % [there, s.buildings[low]["water"]])


func test_hand_pump_lifts_only_while_held() -> void:
	_pad(-3, -1, -1, 1, 8.0)
	_pad(0, -1, 3, 1, 8.0)
	var low: Vector2i = _put("water_tank", -1, 0)
	var pump: Vector2i = _put("hand_water_pump", 0, 0)
	var high: Vector2i = _put("water_tank", 1, 0)
	s.buildings[low]["water"] = 30.0
	_run(5.0)
	var idle: float = float(s.buildings[high].get("water", 0.0))
	sim.set_crank_driven(pump, true)
	_run(10.0)
	var held: float = s.buildings[high]["water"]
	sim.set_crank_driven(pump, false)
	_run(5.0)
	note("functional", "hand_water_pump", idle == 0.0 and absf(held - 4.0) < 0.5 and absf(float(s.buildings[high]["water"]) - held) < 0.05, "idle %.2f, ten seconds %.2f, after %.2f l" % [idle, held, s.buildings[high]["water"]])
	sim.set_crank_driven(pump, true)
	_run(120.0)
	near(float(s.buildings[high]["water"]), 30.0, 0.2, "an empty source ends it")
	near(sim.plant.stocks()["water"], 30.0, 0.01, "and nothing is made")


# ---------------------------------------------------------------- at the lake

## Finds level ground at a shore and floors it over, 8 cells inland.
func _shore() -> bool:
	for ring in 200:
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				if maxi(absi(x), absi(z)) != ring or (x * 7 + z) % 3 != 0:
					continue
				var c: Vector2i = Vector2i(x, z)
				if cm.gen.cell_height(c) < cm.gen.water_level() + 0.05 or cm.gen.cell_relief(c) > BuildParts.MAX_RELIEF or not bm.where.beside_water(c):
					continue
				if cm.gen.cell_height(c + Vector2i(4, 0)) < cm.gen.cell_height(c) - 0.01: # inland towards +X
					continue
				cm.load_all_around(Vector3(c.x, 0, c.y))
				if not bm.check_place("water_intake", c, 0)["ok"]:
					continue
				lake = c
				for n in range(0, 23):
					for k in range(-4, 8):
						bm.add_part("heavy_foundation", c + Vector2i(n, k), 0, 0, cm.gen.water_level() + 1.5)
				return true
	return check(false, "a shore near the start")


func _at(x: int, z: int) -> Vector2i:
	return lake + Vector2i(x, z)


func _lay(kind: String, x: int, z: int, rot: int = 0) -> Vector2i:
	return _put(kind, lake.x + x, lake.y + z, rot)


## Lake, intake, hose, pump on the shaft, tank, boiler, steam main, engine, crusher.
func _works(big: bool) -> Dictionary:
	var w: Dictionary = {}
	w["intake"] = _lay("water_intake", 0, 0)
	w["pump"] = _lay("beam_water_pump", 1, 0) # right at the intake: water does not climb to a pump
	w["rise"] = _lay("water_pipe", 2, 0)
	w["tank"] = _lay("water_tank", 3, 0)
	w["pipe"] = _lay("water_pipe", 4, 0)
	w["boiler"] = _lay("industrial_boiler" if big else "boiler", 6 if big else 5, 0)
	if big:
		s.buildings[w["pipe"]]["rot"] = 0
	w["main"] = _lay("steam_main" if big else "steam_pipe", 7 if big else 6, 0)
	w["engine"] = _lay("industrial_engine" if big else "steam_engine", 10 if big else 8, 0)
	var x: int = 11 if big else 9
	w["split"] = _lay("junction", x, 0)
	w["mill"] = _lay("crusher", x + 1, 0)
	# the shaft that comes back to the pump
	for z in [1, 2]:
		_lay("shaft" if z == 1 else "junction", x, z, 1)
	for k in range(2, x):
		_lay("shaft", k, 2)
	_lay("junction", 1, 2)
	_lay("shaft", 1, 1, 1)
	return w


func test_lake_to_mill_without_anyone_carrying_water() -> void:
	if not _shore():
		return
	check(not bm.check_place("water_intake", _at(9, 3), 0)["ok"], "an intake far from the water is refused")
	var w: Dictionary = _works(false)
	var boiler: Dictionary = s.buildings[w["boiler"]]
	boiler["water"] = 3.0
	s.buildings[w["tank"]]["water"] = 30.0
	var first: float = 33.0
	Logistics.stoke(boiler, "coal", 20)
	s.crusher_entry(w["mill"])["in"] = {"ore": 200}
	_run(120.0)
	print("  AUDIT pump %.1f rpm %s, intake %s" % [sim.rpm_of(w["pump"]), sim.plant.seen.get(w["pump"]), PlantText.diagnose(sim, w["intake"])])
	check(absf(sim.rpm_of(w["mill"])) > 10.0, "the mill turns: %s / %s" % [sim.diagnose(w["mill"]), PlantText.diagnose(sim, w["boiler"])])
	check(float(sim.plant.seen.get(w["pump"], {}).get("flow", 0.0)) > 0.0 or float(s.buildings[w["tank"]]["water"]) > 190.0, "the pump lifts: %s" % PlantText.diagnose(sim, w["pump"]))
	Logistics.stoke(boiler, "coal", 20)
	for _i in 13:
		s.crusher_entry(w["mill"])["out"] = {}
		Logistics.stoke(boiler, "coal", 20)
		_run(60.0)
	var ground_: int = 200 - int(s.crusher_entry(w["mill"])["in"].get("ore", 0))
	var drawn: float = float(s.ledger.get("drawn_water", 0.0))
	var left: float = sim.plant.stocks()["water"]
	print("  AUDIT lake to mill, 15 minutes: %d ore crushed, %.1f l drawn, %.1f l boiled, tank %.0f l, boiler %.1f l, engine %.0f rpm" % [ground_, drawn, s.ledger.get("boiled", 0.0), s.buildings[w["tank"]]["water"], boiler["water"], absf(sim.rpm_of(w["engine"]))])
	check(ground_ >= 100, "it works on: %d" % ground_)
	check(float(boiler["water"]) > 15.0, "the boiler was filled up while it worked: %.1f l" % boiler["water"])
	near(first + drawn - float(s.ledger.get("boiled", 0.0)) - float(s.ledger.get("spilled", 0.0)), left, 0.1, "the water book closes")
	near(_energy_gap(), 0.0, 200.0, "and the energy book")
	# cut one thing after another, and put it back
	for cut: String in ["intake", "pipe", "main"]:
		var kind: String = s.buildings[w[cut]]["kind"]
		check(bm.remove(w[cut])["ok"], "%s taken away" % kind)
		if cut == "intake":
			s.buildings[w["tank"]]["water"] = 0.0
			s.buildings[w["pump"]].erase("water")
		if cut == "pipe" or cut == "intake":
			boiler["water"] = 0.0
			if s.buildings.has(w["pipe"]):
				s.buildings[w["pipe"]]["water"] = 0.0
		Logistics.stoke(boiler, "coal", 20)
		s.crusher_entry(w["mill"])["in"] = {"ore": 200}
		s.crusher_entry(w["mill"])["out"] = {}
		boiler["steam"] = 0.0
		boiler["heat"] = 0.0
		_run(400.0)
		var stopped: bool = absf(sim.rpm_of(w["mill"])) < 3.0
		note("recovery", "%s cut: line stops" % kind, stopped, "%.1f rpm, %s" % [sim.rpm_of(w["mill"]), PlantText.diagnose(sim, w["boiler"])])
		_put(kind, w[cut].x, w[cut].y)
		boiler["water"] = 20.0 # by bucket: a pump on a dead line cannot start itself
		s.buildings[w["tank"]]["water"] = maxf(float(s.buildings[w["tank"]].get("water", 0.0)), 20.0)
		Logistics.stoke(boiler, "coal", 20)
		_run(200.0)
		note("recovery", "%s back: line runs" % kind, absf(sim.rpm_of(w["mill"])) > 10.0, "%.1f rpm, %s" % [sim.rpm_of(w["mill"]), PlantText.diagnose(sim, w["boiler"])])
	boiler["coals"] = {}
	boiler["fuel"] = 0.0
	_run(1200.0) # what is stored in water and steam lasts a while
	note("recovery", "no fuel: line stops", absf(sim.rpm_of(w["mill"])) < 3.0, "%.1f rpm" % sim.rpm_of(w["mill"]))
	Logistics.stoke(boiler, "coal", 20)
	_run(150.0)
	note("recovery", "fuel again: line runs", absf(sim.rpm_of(w["mill"])) > 10.0, "%.1f rpm" % sim.rpm_of(w["mill"]))


func test_industrial_works_at_the_lake() -> void:
	if not _shore():
		return
	var w: Dictionary = _works(true)
	var boiler: Dictionary = s.buildings[w["boiler"]]
	boiler["water"] = 60.0
	s.buildings[w["tank"]]["water"] = 100.0
	s.crusher_entry(w["mill"])["in"] = {"ore": 200}
	for _i in 10:
		Logistics.stoke(boiler, "coal", 20)
		_run(60.0)
	var drawn: float = float(s.ledger.get("drawn_water", 0.0))
	print("  AUDIT industrial works, 10 minutes: %.1f l drawn, %.1f l boiled, engine %.0f rpm, boiler %s" % [drawn, s.ledger.get("boiled", 0.0), absf(sim.rpm_of(w["engine"])), PlantText.diagnose(sim, w["boiler"])])
	check(absf(sim.rpm_of(w["mill"])) > 10.0, "the mill turns")
	check(drawn > 50.0, "the lake feeds it: %.1f l" % drawn)
	near(160.0 + drawn - float(s.ledger.get("boiled", 0.0)) - float(s.ledger.get("spilled", 0.0)), sim.plant.stocks()["water"], 0.1, "the water book closes")
	near(_energy_gap(), 0.0, 500.0, "and the energy book")
	note("functional", "water_intake", drawn > 50.0, "draws nothing")


func test_without_fuel_the_works_run_down() -> void:
	if not _shore():
		return
	var w: Dictionary = _works(false)
	var boiler: Dictionary = s.buildings[w["boiler"]]
	boiler["water"] = 3.0
	s.buildings[w["tank"]]["water"] = 30.0
	s.crusher_entry(w["mill"])["in"] = {"ore": 2000}
	Logistics.stoke(boiler, "coal", 1)
	_run(180.0)
	var fast: float = absf(sim.rpm_of(w["mill"]))
	check(fast > 10.0, "the mill turns: %.0f rpm" % fast)
	var after: float = 180.0
	while absf(sim.rpm_of(w["mill"])) > 1.0 and after < 7200.0:
		s.crusher_entry(w["mill"])["out"] = {}
		_run(60.0)
		after += 60.0
	var made: int = int(s.crusher_entry(w["mill"])["sum"])
	print("  AUDIT one coal, %.0f kJ: %.0f rpm after three minutes, stands after %.0f s with %d ore crushed, %.0f kJ of steam used, %.0f kJ still in water and fire; %s" % [float(s.ledger["fuel"]) / 1000.0, fast, after, made, float(s.ledger.get("steam_used", 0.0)) / 1000.0, sim.plant.stocks()["energy"] / 1000.0, PlantText.diagnose(sim, w["boiler"])])
	check(after < 7200.0, "it stands in the end")
	s.crusher_entry(w["mill"])["out"] = {}
	_run(300.0)
	check(int(s.crusher_entry(w["mill"])["sum"]) == made and absf(sim.rpm_of(w["mill"])) < 1.0, "and stays so")
	near(_energy_gap(), 0.0, 500.0, "the energy book")


# ---------------------------------------------------------------- several consumers

func test_one_boiler_never_gives_more_than_it_makes() -> void:
	_pad(-8, -6, 16, 8)
	var b: Vector2i = _boiler(-6, 0)
	for x in range(-5, 8):
		_put("steam_junction", x, 0)
	var cranks: Array[Vector2i] = []
	for i in 2:
		cranks.append(_put("steam_crank", -4 + i * 3, 1))
		_put("load", -3 + i * 3, 1)
		_put("load", -2 + i * 3, 1) if i == 1 else null
	cranks.append(_put("steam_engine", 4, 1))
	for i in 5:
		_put("load", 5 + i, 1)
	var made: Vector2i = _put("steam_assembler", 0, -2)
	var way: String = RecipeDB.at("steam_assembler")[0]
	Processing.set_recipe(s, made, way)
	for item: String in RecipeDB.RECIPES[way]["in"]:
		s.crusher_entry(made)["in"][item] = 40
	var arm: Vector2i = _put("steam_inserter", 6, -1)
	_put("crate", 8, -1)
	s.buildings[Vector2i(8, -1)]["items"] = {"ore": 60}
	_put("crate", 5, -1)
	for _i in 4:
		Logistics.stoke(s.buildings[b], "coal", 20)
		_run(60.0)
	var used: float = float(s.ledger.get("steam_used", 0.0))
	var burnt: float = float(s.ledger.get("fuel", 0.0))
	var before: float = used
	_run(60.0)
	var watts: float = (float(s.ledger.get("steam_used", 0.0)) - before) / 60.0
	print("  AUDIT one small boiler, 2 cranks, engine, assembler, arm: %.0f W of steam taken, %d arm moves, assembler %s" % [watts, int(s.stats.get("arm_moves", 0)), PlantText.diagnose(sim, made)])
	check(watts <= 2400.0 * 1.02, "never above 2400 W: %.0f" % watts)
	check(watts > 1200.0, "and it is all wanted: %.0f" % watts)
	check(used < burnt, "less than the coal gave")
	check(int(s.stats.get("arm_moves", 0)) > 0, "the arm still moves")
	near(_energy_gap(), 0.0, 300.0, "the energy book closes")


## Boiler, engine, condenser, tank and a pump on the engine's own shaft: the same water goes round.
func test_condensed_water_goes_back_into_the_boiler() -> void:
	_pad(-10, -4, 12, 8)
	var b: Vector2i = _boiler(-4, 0)
	_put("steam_junction", -3, 0)
	var e: Vector2i = _put("steam_engine", -1, 0)
	_put("junction", 0, 0)
	for i in 3:
		_put("load", 1 + i, 0)
	var con: Vector2i = _put("condenser", -1, 1)
	_put("radiator", 0, 1) if not s.buildings.has(Vector2i(0, 1)) else null
	var side: Array = BuildingDB.pipe_sides(con, s.buildings[con], "water")
	check(not side.is_empty(), "a condenser has a water port")
	var first: float = float(s.buildings[b]["water"])
	for _i in 5:
		Logistics.stoke(s.buildings[b], "coal", 10)
		_run(60.0)
	var back: float = float(s.ledger.get("condensed", 0.0))
	var boiled: float = float(s.ledger.get("boiled", 0.0))
	print("  AUDIT condenser on a small engine, 5 minutes: %.2f l boiled, %.2f l won back, engine %.0f rpm" % [boiled, back, absf(sim.rpm_of(e))])
	check(back > 0.0 and back <= boiled, "some comes back, never more than was boiled")
	near(first - boiled + back, sim.plant.stocks()["water"], 0.05, "the water book closes")
	# carried back by bucket: ten litres out of the condenser are ten litres in the boiler
	var got: float = float(s.buildings[con].get("water", 0.0))
	var room: float = PlantSim.capacity(s.buildings[b], "water") - float(s.buildings[b]["water"])
	var n: float = minf(got, room)
	s.buildings[con]["water"] = got - n
	s.buildings[b]["water"] = float(s.buildings[b]["water"]) + n
	_run(60.0)
	near(_energy_gap(), 0.0, 300.0, "warm water brings no free energy")


## Water source, pump, boiler, engine, dynamo, lamp: cut the water, then give it back.
func test_light_goes_out_without_water_and_comes_back() -> void:
	_pad(-8, -4, 10, 4)
	var b: Vector2i = _boiler(-4, 0)
	_put("steam_pipe", -3, 0)
	var e: Vector2i = _put("steam_engine", -1, 0)
	var d: Vector2i = _put("small_dynamo", 0, 0)
	var pole: Vector2i = _put("wall_terminal", 2, 0)
	var sw: Vector2i = _put("dc_switch", 4, 0)
	var lamp: Vector2i = _put("electric_lamp", 6, 0)
	_link(d, pole, "insulated_cable")
	_link(pole, sw, "insulated_cable")
	_link(sw, lamp, "insulated_cable")
	_run(60.0)
	var lit: float = float(s.buildings[lamp].get("volts", 0.0))
	bm.configure(sw, "on", false)
	_run(5.0)
	var off: float = float(s.buildings[lamp].get("volts", 0.0))
	bm.configure(sw, "on", true)
	_run(5.0)
	var again: float = float(s.buildings[lamp].get("volts", 0.0))
	note("functional", "wall_terminal", lit > 30.0, "lamp at %.1f V behind it" % lit)
	note("functional", "dc_switch", lit > 30.0 and off < 0.5 and again > 30.0, "%.1f V, off %.1f V, on %.1f V" % [lit, off, again])
	s.buildings[b]["water"] = 0.0
	s.buildings[b]["steam"] = 0.0 # what is stored would light one lamp for half an hour
	s.buildings[b]["heat"] = 0.0
	s.ledger["lost"] = float(s.ledger.get("lost", 0.0)) + _energy_gap()
	_run(600.0)
	check(float(s.buildings[lamp].get("volts", 0.0)) < 5.0, "no water, no light: %.1f V, engine %.0f rpm" % [s.buildings[lamp].get("volts", 0.0), sim.rpm_of(e)])
	check(PlantText.diagnose(sim, b).begins_with("LOW WATER"), PlantText.diagnose(sim, b))
	s.buildings[b]["water"] = 20.0
	Logistics.stoke(s.buildings[b], "coal", 20)
	_run(240.0)
	check(float(s.buildings[lamp].get("volts", 0.0)) > 30.0, "water again, light again: %.1f V" % s.buildings[lamp].get("volts", 0.0))
	near(_energy_gap(), 0.0, 300.0, "the energy book closes")
