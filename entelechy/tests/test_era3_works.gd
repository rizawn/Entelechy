extends "res://tests/era3_case.gd"
## Era III machines among older ones: a motor drum in a belt, forced cooler at a condenser, big pumps,
## and the switches that feel level, pressure, heat, speed and pieces.


func test_a_motor_drum_pulls_its_neighbours_along() -> void:
	_pad(-8, -4, 14, 6)
	var g: Vector2i = _mains("alternator")
	_put("crate", 2, 3)
	_put("hopper", 3, 3)
	for x in [4, 5, 7, 8]:
		_put("conveyor", x, 3)
	var drum: Vector2i = _put("electric_conveyor", 6, 3)
	var end: Vector2i = _put("crate", 9, 3)
	s.buildings[Vector2i(2, 3)]["items"] = {"ore": 30}
	_go(5.0)
	eq(Logistics.crate_total(s.buildings[end]), 0, "without current nothing moves")
	var bar: Vector2i = _put("busbar", 2, 0)
	_cable(g, bar)
	_cable(bar, drum)
	_go(40.0)
	print("  BENCH motor drum with four belts: %.0f rpm, %.0f W" % [sim.rpm_of(drum), _watts(drum)])
	check(absf(sim.rpm_of(Vector2i(4, 3))) > 40.0 and absf(sim.rpm_of(Vector2i(8, 3))) > 40.0, "both sides turn: %.0f and %.0f rpm" % [sim.rpm_of(Vector2i(4, 3)), sim.rpm_of(Vector2i(8, 3))])
	check(Logistics.crate_total(s.buildings[end]) >= 15, "ore arrives: %d" % Logistics.crate_total(s.buildings[end]))
	check(_watts(drum) > 5.0, "%.0f W for it" % _watts(drum))
	_balanced("belt")


func test_a_forced_cooler_wins_more_water_back() -> void:
	var back: Array = []
	for cooler: String in ["radiator", "cooling_tower"]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		engines = []
		_pad(-14, -6, 8, 8)
		var g: Vector2i = _mains("alternator", -8, 3)
		var e: Vector2i = _put("industrial_engine", -1, 0)
		engines.append(e)
		s.buildings[e]["set"] = 3
		for i in 6:
			_put("steel_shaft", i, 0)
		for x in 6:
			s.crusher_entry(_put("crusher", x, 1, 1))["in"] = {"ore": 99}
		_put("brake", 6, 0)
		s.buildings[Vector2i(6, 0)]["on"] = true
		var cond: Vector2i = _put("condenser", -2, -1)
		var c: Vector2i = _put(cooler, -2, -2)
		if cooler == "cooling_tower":
			_run(0.2)
			near(sim.plant.heat.cooling_of(cond), WasteHeat.COOL_W, 1.0, "standing still it cools nothing")
			_cable(g, c)
		_go(30.0)
		back.append(sim.plant.heat.cooling_of(cond))
		if cooler == "cooling_tower":
			check(Circuits.runs(s.buildings[c]) and _watts(c) > 300.0, "it runs on %.0f W" % _watts(c))
		check(float(s.ledger.get("condensed", 0.0)) > 0.0, "water comes back")
		check(float(s.ledger.get("condensed", 0.0)) <= float(s.ledger.get("steam_used", 0.0)) / WasteHeat.LITRE_J + 0.001, "never more than the steam used")
	check(back[1] > back[0] * 2.0, "the cooler carries away more: %.0f against %.0f W" % [back[1], back[0]])


func test_big_pumps_lift_more_water() -> void:
	var got: Array = []
	for kind: String in ["electric_pump", "electric_industrial_pump", "high_capacity_pump"]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		engines = []
		_pad(-8, -4, 14, 8)
		var three: bool = kind != "electric_pump"
		var g: Vector2i = _mains("three_phase_alternator" if three else "alternator")
		var from: Vector2i = _put("industrial_tank", 1, 4)
		var pump: Vector2i = _put(kind, 2, 4)
		var to: Vector2i = _put("industrial_tank", 4, 4)
		_cable(g, pump, "three_core_cable" if three else "insulated_cable")
		s.buildings[from]["water"] = float(PlantSim.capacity(s.buildings[from], "water"))
		_go(20.0)
		got.append(float(s.buildings[to].get("water", 0.0)))
		near(float(s.buildings[from]["water"]) + got[-1] + float(s.buildings[pump].get("water", 0.0)), PlantSim.capacity(s.buildings[from], "water"), 0.5, "%s: no water made or lost" % kind)
		_balanced(kind)
	print("  BENCH pumps, litres in 20 s: %.0f, %.0f, %.0f" % got)
	check(got[0] > 5.0 and got[1] > got[0] * 1.5 and got[2] > got[1] * 1.3, "each larger one lifts more: %s" % [got])


func test_each_switch_works_at_its_point_and_lets_go_below_it() -> void:
	_pad(-8, -4, 14, 10)
	var tank: Vector2i = _put("water_tank", 0, 0)
	var boil: Vector2i = _boiler(4, 0)
	var oven: Vector2i = _put("stone_furnace", 8, 0)
	var crate: Vector2i = _put("crate", 0, 6)
	var e: Vector2i = _put("industrial_engine", 6, 6)
	engines.append(e)
	s.buildings[e]["set"] = 3
	_put("steel_shaft", 7, 6)
	var cases: Array = [
		["float_switch", Vector2i(-1, 0), func(v: float) -> void: s.buildings[tank]["water"] = v * float(BuildingDB.INFO["water_tank"]["litres"]), 1.0, 0.5, 0.1],
		["pressure_switch", Vector2i(3, 0), func(v: float) -> void: s.buildings[boil]["steam"] = v * PlantSim.capacity(s.buildings[boil], "steam"), 0.9, 0.7, 0.3],
		["temperature_switch", Vector2i(7, 0), func(v: float) -> void: s.buildings[oven]["heat"] = v * 200000.0 * PlantSim.size_of(s.buildings[oven]), 0.8, -1.0, 0.1],
		["limit_switch", Vector2i(-1, 6), func(v: float) -> void: s.buildings[crate]["items"] = {"ore": int(v * 1000.0)}, 1.0, -1.0, 0.0]]
	for x: Array in cases:
		var c: Vector2i = _put(x[0], x[1].x, x[1].y, 2)
		check(Sensors.target(sim.plant, c, s.buildings[c]) != null, "%s feels the machine behind it" % x[0])
		(x[2] as Callable).call(x[3])
		check(Sensors.reads(sim.plant, c, s.buildings[c], false), "%s closes: %s" % [x[0], Sensors.text(sim.plant, c, s.buildings[c])])
		if x[4] >= 0.0:
			(x[2] as Callable).call(x[4])
			check(Sensors.reads(sim.plant, c, s.buildings[c], true) and not Sensors.reads(sim.plant, c, s.buildings[c], false), "%s does not chatter between its points" % x[0])
		(x[2] as Callable).call(x[5])
		check(not Sensors.reads(sim.plant, c, s.buildings[c], true), "%s lets go: %s" % [x[0], Sensors.text(sim.plant, c, s.buildings[c])])
	var speed: Vector2i = _put("speed_switch", 7, 7, 1)
	s.buildings[speed]["set"] = 1
	check(not Sensors.reads(sim.plant, speed, s.buildings[speed], false), "standing: open")
	_go(20.0)
	check(Sensors.reads(sim.plant, speed, s.buildings[speed], false), "at speed: closed, %s" % Sensors.text(sim.plant, speed, s.buildings[speed]))


func test_a_magnetic_steam_valve_keeps_the_pressure() -> void:
	_pad(-8, -4, 14, 10)
	var from: Vector2i = _put("steam_accumulator", 0, 4)
	var valve: Vector2i = _put("steam_solenoid_valve", 1, 4)
	var to: Vector2i = _put("steam_accumulator", 2, 4)
	var bench: Vector2i = _put("electrical_workstation", 0, 0)
	_board(bench, ["battery_cell", "battery_cell", "toggle_switch"], [[0, 1, 1, 0], [0, 0, 2, 0], [2, 1, -1, 0], [1, 1, -1, 1]])
	for i in 2:
		s.buildings[bench]["board"]["parts"][i]["charge"] = 40000.0
	_cable(bench, valve, "control_wire", 0, 0)
	_cable(bench, valve, "control_wire", 1, 1)
	s.buildings[from]["steam"] = PlantSim.capacity(s.buildings[from], "steam") * 0.8
	_run(5.0)
	near(float(s.buildings[to].get("steam", 0.0)), 0.0, 1.0, "shut without current")
	s.buildings[bench]["board"]["parts"][2]["on"] = true
	_run(5.0)
	check(float(s.buildings[to].get("steam", 0.0)) > 1000.0, "steam passes: %.0f J" % s.buildings[to].get("steam", 0.0))
	s.buildings[bench]["board"]["parts"][2]["on"] = false
	_run(0.5)
	var now: float = s.buildings[to]["steam"]
	_run(5.0)
	check(float(s.buildings[to]["steam"]) <= now + 1.0, "shut again")
