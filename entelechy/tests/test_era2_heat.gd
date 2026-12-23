extends "res://tests/plant_case.gd"
## Era II steam and water: big boiler, mains, accumulator, condenser, heat exchanger, tanks, pumps, valves.


func _pad(x0: int, z0: int, x1: int, z1: int) -> void:
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			bm.add_part("heavy_foundation", Vector2i(x, z), 0, 0, 8.0)


## Industrial boiler at the boil. Steam leaves to +X, water comes in from its side.
func _big_boiler(x: int, z: int) -> Vector2i:
	var c: Vector2i = _put("industrial_boiler", x, z)
	var b: Dictionary = s.buildings[c]
	b["water"] = 120.0
	b["heat"] = 1440000.0
	s.ledger["fuel"] = float(s.ledger.get("fuel", 0.0)) + 1440000.0
	Logistics.stoke(b, "coal", 20)
	return c


func test_big_boiler_makes_six_times_the_steam() -> void:
	_pad(-8, -4, 8, 6)
	var small: Vector2i = _boiler(-6, 4)
	var big: Vector2i = _big_boiler(-4, 0)
	_run(10.0)
	var a: float = s.buildings[small]["steam"]
	var b: float = s.buildings[big]["steam"]
	check(a > 1000.0, "the small one steams: %.0f J" % a)
	near(b / a, 6.0, 0.6, "six times as much")
	var fuel: float = s.buildings[big]["fuel"] + Logistics.fuel_count(s.buildings[big]) * BuildingDB.FUELS["coal"]
	check(fuel < 20.0 * BuildingDB.FUELS["coal"], "it burns coal")
	near(_energy_gap(), 0.0, 100.0, "no energy appears or goes missing")
	_run(60.0)
	check(PlantSim.pressure(s.buildings[big]) <= 1.0, "never over its limit: %.2f" % PlantSim.pressure(s.buildings[big]))
	near(_energy_gap(), 0.0, 200.0, "not at full pressure either")


func test_boiler_states_are_told() -> void:
	_pad(-4, -2, 2, 2)
	var c: Vector2i = _put("industrial_boiler", 0, 0)
	var b: Dictionary = s.buildings[c]
	var seen: Array = []
	var say: Callable = func() -> String:
		seen.append(PlantText.diagnose(sim, c))
		return seen[-1]
	_run(0.5)
	check(say.call().to_upper().contains("WATER"), "dry: %s" % seen[-1])
	b["water"] = 60.0
	_run(0.5)
	check(say.call().to_upper().contains("FUEL"), "cold: %s" % seen[-1])
	Logistics.stoke(b, "coal", 10)
	_run(3.0)
	check(say.call().to_upper().contains("HEAT"), "heating: %s" % seen[-1])
	b["heat"] = 1440000.0
	_run(5.0)
	say.call()
	b["steam"] = PlantSim.capacity(b, "steam")
	_run(1.0)
	say.call()
	b["on"] = false
	_run(1.0)
	say.call()
	print("  AUDIT boiler states: %s" % [seen])
	var each: Dictionary = {}
	for t: String in seen:
		each[t] = true
	check(each.size() >= 5, "different words for different states")


func test_main_carries_more_than_a_pipe() -> void:
	_pad(-8, -4, 8, 8)
	var got: Array[float] = []
	for kind: String in ["steam_pipe", "steam_main"]:
		_big_boiler(-4, 0)
		for x in [-3, -2, -1]:
			_put(kind, x, 0)
		var tank: Vector2i = _put("steam_accumulator", 0, 0)
		s.buildings[Vector2i(-4, 0)]["steam"] = 400000.0
		s.ledger["fuel"] += 400000.0
		_run(2.0)
		got.append(float(s.buildings[tank].get("steam", 0.0)))
		for x in [-4, -3, -2, -1, 0]:
			bm.remove(Vector2i(x, 0))
		sim.advance(MechSim.TICK)
	print("  AUDIT steam through three cells in 2 s: pipe %.0f J, main %.0f J" % [got[0], got[1]])
	check(got[1] > got[0] * 3.0, "a main fills the accumulator much faster")


func test_isolation_valve_shuts_a_main() -> void:
	_pad(-8, -4, 8, 4)
	_big_boiler(-4, 0)
	_put("steam_main", -3, 0)
	var v: Vector2i = _put("isolation_valve", -2, 0)
	var tank: Vector2i = _put("steam_accumulator", -1, 0)
	s.buildings[v]["on"] = false
	bm.buildings_changed.emit()
	_run(5.0)
	near(float(s.buildings[tank].get("steam", 0.0)), 0.0, 1.0, "shut")
	s.buildings[v]["on"] = true
	bm.buildings_changed.emit()
	_run(5.0)
	check(float(s.buildings[tank]["steam"]) > 5000.0, "open: %.0f J" % s.buildings[tank]["steam"])
	near(_energy_gap(), 0.0, 200.0, "and the books agree")


## Engine with load, condenser and radiators: the water that comes back is never more than went in.
func test_condenser_wins_water_back() -> void:
	_pad(-10, -4, 8, 6)
	var boiler: Vector2i = _big_boiler(-6, 0)
	_put("steam_main", -5, 0)
	_put("steam_main", -4, 0)
	var engine: Vector2i = _put("industrial_engine", -1, 0)
	for i in 6:
		_put("steel_shaft", i, 0)
	for x in 6:
		var m: Vector2i = _put("crusher", x, 1, 1)
		s.crusher_entry(m)["in"] = {"ore": 99}
	_put("brake", 6, 0)
	s.buildings[Vector2i(6, 0)]["on"] = true
	var cond: Vector2i = _put("condenser", -2, -1)
	_put("radiator", -2, -2)
	var water0: float = sim.plant.stocks()["water"]
	_run(60.0)
	check(absf(sim.rpm_of(engine)) > 20.0, "the engine turns: %.0f rpm, %s" % [sim.rpm_of(engine), sim.diagnose(engine)])
	var back: float = s.ledger.get("condensed", 0.0)
	var boiled: float = s.ledger.get("boiled", 0.0)
	var used: float = float(s.ledger.get("steam_used", 0.0)) / WasteHeat.LITRE_J
	print("  AUDIT condenser: boiled %.2f l, used as steam %.2f l, back %.2f l" % [boiled, used, back])
	check(back > 0.0, "water comes back")
	check(back <= used + 0.001, "never more than the steam that was used")
	near(sim.plant.stocks()["water"], water0 - boiled + back, 0.01, "water book")
	near(float(s.buildings[cond]["water"]), back, 0.01, "it stands in the condenser")
	check(not sim.diagnose(cond).begins_with("WRONG"), "an engine beside it is no wrong port: " + sim.diagnose(cond))
	near(_energy_gap(), 0.0, 300.0, "energy book")
	check(float(s.buildings[boiler]["water"]) < 120.0, "the boiler used water")


func test_heat_exchanger_boils_with_lost_heat() -> void:
	var kiln: Vector2i = _put("industrial_kiln", 0, 0)
	Processing.set_recipe(s, kiln, "kiln_brick")
	Processing.put(s.crusher_entry(kiln), "clay", 60)
	Logistics.stoke(s.buildings[kiln], "coal", 20)
	var x: Vector2i = _put("heat_exchanger", 1, 0)
	s.buildings[x]["water"] = 20.0
	_run(2.0)
	eq(sim.plant.heat.source_of(x), kiln, "it stands against the kiln")
	_run(118.0)
	print("  AUDIT heat exchanger after 2 min: steam %.0f J, heat %.0f J, water %.2f l" % [s.buildings[x].get("steam", 0.0), s.buildings[x]["heat"], s.buildings[x]["water"]])
	check(float(s.buildings[x]["heat"]) > 0.0, "it gets warm")
	near(_energy_gap(), 0.0, 300.0, "nothing for free")
	check(float(s.buildings[x]["water"]) <= 20.0, "water only leaves as steam")
	check(int(s.crusher_entry(kiln)["out"].get("fired_brick", 0)) > 0, "the kiln still fires bricks")
	var alone: Vector2i = _put("heat_exchanger", 6, 0)
	s.buildings[alone]["water"] = 20.0
	_run(5.0)
	near(float(s.buildings[alone].get("heat", 0.0)), 0.0, 0.001, "alone it gets nothing")


func test_water_parts_keep_every_litre() -> void:
	_pad(-8, -4, 10, 6)
	var tank: Vector2i = _put("industrial_tank", -4, 0)
	s.buildings[tank]["water"] = 1500.0
	_put("water_pipe", -3, 0)
	var meter: Vector2i = _put("water_meter", -2, 0)
	var one: Vector2i = _put("check_valve", -1, 0)
	_put("water_pipe", 0, 0)
	var far: Vector2i = _put("water_tank", 1, 0)
	_run(5.0)
	var passing: float = sim.plant.seen[meter]["flow"]
	var there: float = s.buildings[far]["water"]
	_run(1.0)
	near(passing, float(s.buildings[far]["water"]) - there, 0.3, "the meter shows what passes")
	_run(14.0)
	near(sim.plant.stocks()["water"], 1500.0, 0.01, "no water appears or goes missing")
	check(float(s.buildings[far]["water"]) > 5.0, "it runs through: %.1f l" % s.buildings[far]["water"])
	# drain the big one, so that the small one is higher: nothing may run back through the valve
	var full: float = s.buildings[far]["water"]
	s.buildings[tank]["water"] = 0.0
	s.buildings[meter]["water"] = 0.0
	_run(20.0)
	check(float(s.buildings[far]["water"]) + float(s.buildings[Vector2i(0, 0)]["water"]) + float(s.buildings[one]["water"]) >= full - 0.5, "a check valve holds it back")
	check(float(s.buildings[tank]["water"]) < 1.0, "and the tank stays empty: %.2f" % s.buildings[tank]["water"])


func test_drain_valve_empties_a_line() -> void:
	_pad(-8, -4, 4, 4)
	var tank: Vector2i = _put("water_tank", -4, 0)
	s.buildings[tank]["water"] = 100.0
	_put("water_pipe", -3, 0)
	var v: Vector2i = _put("drain_valve", -2, 0)
	_run(10.0)
	near(sim.plant.stocks()["water"], 100.0, 0.01, "closed it keeps the water")
	s.buildings[v]["on"] = true
	bm.buildings_changed.emit()
	_run(120.0)
	var left: float = sim.plant.stocks()["water"]
	check(left < 60.0, "open it runs out: %.1f l left" % left)
	near(left + float(s.ledger.get("spilled", 0.0)), 100.0, 0.05, "and it is written down")


func test_steam_and_industrial_pumps_lift() -> void:
	_pad(-8, -4, 10, 6)
	var low: Vector2i = _put("industrial_tank", -4, 0)
	s.buildings[low]["water"] = 1000.0
	var pump: Vector2i = _put("steam_pump", -3, 0)
	var high: Vector2i = _put("industrial_tank", -1, 0)
	_run(10.0)
	near(float(s.buildings[high].get("water", 0.0)), 0.0, 0.01, "without steam it does not lift")
	for _i in 30:
		s.buildings[pump]["steam"] = 8000.0
		_run(1.0)
	near(float(s.buildings[high]["water"]), 18.0, 3.0, "0.6 litres a second")
	near(sim.plant.stocks()["water"], 1000.0, 0.01, "all of it from the other tank")
	# the shaft driven one
	bm.remove(pump)
	var beam: Vector2i = _put("industrial_pump", -3, 0)
	_put("crank", -3, 1, 3)
	sim.set_crank_driven(Vector2i(-3, 1), true)
	var before: float = s.buildings[high]["water"]
	_run(30.0)
	check(absf(sim.rpm_of(beam)) > 1.0, "a crank turns it: %.1f" % sim.rpm_of(beam))
	check(float(s.buildings[high]["water"]) > before + 5.0, "three litres a turn: %.1f to %.1f" % [before, s.buildings[high]["water"]])
	near(sim.plant.stocks()["water"], 1000.0 - 0.0, 0.5, "and none is made")
