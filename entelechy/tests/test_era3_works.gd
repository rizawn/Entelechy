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


## Towers, a pole transformer, a cable under the ground, the big breaker and both meters in one line.
func test_a_street_lamp_at_the_end_of_towers_and_a_buried_cable() -> void:
	_pad(-8, -3, 10, 4)
	_pad(43, -3, 80, 4)
	var g: Vector2i = _mains("three_phase_alternator")
	var cut: Vector2i = _put("main_breaker", 1, 0)
	var up: Vector2i = _put("step_up_transformer", 5, 0)
	_put("grounding_rod", 5, 2)
	var near_: Vector2i = _put("transmission_tower", 8, 0)
	var far: Vector2i = _put("transmission_tower", 44, 0)
	var down: Vector2i = _put("cable_marker", 48, 0)
	var out: Vector2i = _put("cable_marker", 68, 0)
	var t: Vector2i = _put("pole_transformer", 70, 0)
	_put("grounding_rod", 70, 2)
	var light: Vector2i = _put("lighting_transformer", 72, 0)
	var watt: Vector2i = _put("wattmeter", 74, 0)
	var sum: Vector2i = _put("energy_meter", 76, 0)
	var lamp: Vector2i = _put("street_lamp", 78, 0)
	_cable(g, cut, "feeder_cable")
	_cable(cut, up, "feeder_cable", 1, 0)
	_cable(up, near_, "overhead_line", 1, 0)
	_cable(near_, far, "overhead_line")
	_cable(far, down, "overhead_line")
	_cable(down, out, "armoured_cable")
	_cable(out, t, "armoured_cable")
	_cable(t, light, "reinforced_cable", 1, 0)
	_cable(light, watt, "insulated_cable", 1, 0)
	_cable(watt, sum, "insulated_cable", 1, 0)
	_cable(sum, lamp, "insulated_cable", 1, 0)
	_go(20.0)
	print("  BENCH street lamp 80 m away: %.0f V, %.0f W, wattmeter %s, energy meter %s" % [_part(lamp).volts, _watts(lamp), CircuitText.reading(_part(watt)), CircuitText.reading(_part(sum))])
	near(_part(lamp).volts, 230.0, 20.0, "volts at the lamp")
	near(absf(_part(watt).watts), _watts(lamp), _watts(lamp) * 0.05, "the wattmeter shows the lamp")
	var was: float = float(s.buildings[sum].get("sum", 0.0))
	var w0: float = _watts(lamp)
	_go(10.0)
	near(absf(float(s.buildings[sum]["sum"]) - was), w0 * 10.0, w0 * 1.0, "ten seconds in the energy meter")
	_balanced("street")
	s.buildings[cut]["on"] = false
	_go(1.0)
	check(_watts(lamp) < 0.01, "the main breaker darkens the street")


## By hand or automatic: the selector rings the bell at once, or lets the button and a contactor do it.
func test_button_selector_contactor_and_bell_on_24_volts() -> void:
	_pad(-8, -3, 14, 8)
	var g: Vector2i = _mains("alternator")
	var t: Vector2i = _put("control_transformer", 1, 0)
	var sel: Vector2i = _put("selector_station", 3, 0)
	var push: Vector2i = _put("push_button_station", 5, 0)
	var k: Vector2i = _put("control_contactor", 5, 2)
	var bell: Vector2i = _put("alarm_bell", 3, 3)
	_cable(g, t)
	for x: Array in [[t, sel, 2, 0], [sel, bell, 1, 0], [sel, push, 2, 0], [push, k, 1, 6], [k, t, 7, 3], [t, k, 2, 8], [k, bell, 9, 0], [bell, t, 1, 3]]:
		_cable(x[0], x[1], "control_wire", x[2], x[3])
	_go(20.0)
	check(_watts(bell) < 0.01, "silent at rest")
	s.buildings[push]["push"] = 0.6
	_go(0.4)
	check(s.buildings[k].get("in", false) and _watts(bell) > 5.0, "the button rings it through the contactor: %.1f W" % _watts(bell))
	_go(2.0)
	check(_watts(bell) < 0.01, "and lets go")
	s.buildings[sel]["on"] = true
	_go(1.0)
	check(_watts(bell) > 5.0 and not s.buildings[k].get("in", false), "the selector rings it without")
	_balanced("bell")


## A bench circuit from the mains: small transformer, slider and contactor.
func test_a_bench_circuit_from_the_mains() -> void:
	_pad(-8, -3, 8, 4)
	var g: Vector2i = _mains("alternator")
	var c: Vector2i = _put("electrical_workstation", 2, 0)
	_cable(g, c)
	_board(c, ["bench_transformer", "mains_indicator", "toggle_switch", "small_contactor", "rheostat"],
		[[-1, 0, 0, 0], [-1, 1, 0, 1], [-1, 0, 1, 0], [-1, 1, 1, 1], [0, 2, 2, 0], [2, 1, 3, 6], [3, 7, 0, 3], [0, 2, 3, 0], [3, 3, 4, 0], [4, 1, 0, 3]])
	_go(20.0)
	check(_on(c, 1).watts > 4.0, "the indicator shows the mains")
	check(_on(c, 4).watts < 0.01, "the contactor is open")
	s.buildings[c]["board"]["parts"][2]["on"] = true
	s.buildings[c]["board"]["parts"][4]["set"] = 4
	_go(1.0)
	var little: float = _on(c, 4).watts
	near(little, _on(c, 4).volts ** 2 / 100.0, 0.1, "100 ohm")
	s.buildings[c]["board"]["parts"][4]["set"] = 3
	_go(1.0)
	near(_on(c, 4).watts, little * 2.0, little * 0.2, "half the ohms, twice the watts")
	_balanced("bench")


## Every machine with a motor of its own turns its goods out on current alone.
func test_every_electric_machine_makes_something() -> void:
	var lines: PackedStringArray = []
	for kind: String in EraThree.ELECTRIFIED:
		if kind in ["electric_drill", "electric_conveyor"]: # a patch, and test_a_motor_drum
			continue
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		engines = []
		_pad(-8, -3, 12, 6)
		var g: Vector2i = _mains("three_phase_alternator")
		var c: Vector2i = _put(kind, 4, 1)
		if float(EraThree.el_of(kind)["v"]) > 300.0:
			_cable(g, c, "three_core_cable")
		else:
			var t: Vector2i = _put("lighting_transformer", 0, 2)
			_cable(g, t, "reinforced_cable")
			_cable(t, c, "insulated_cable", 1, 0)
		var id: String = RecipeDB.at(kind)[0]
		var e: Dictionary = s.crusher_entry(c)
		e["recipe"] = id
		for x: String in RecipeDB.RECIPES[id]["in"]:
			e["in"][x] = int(RecipeDB.RECIPES[id]["in"][x]) * 2
		s.buildings[c]["water"] = PlantSim.capacity(s.buildings[c], "water")
		var took: float = 0.0
		while took < 120.0 and int(s.stats.get("worked:" + kind, 0)) == 0:
			_go(5.0)
			took += 5.0
		lines.append("%s %s %.0f s %.0f rpm" % [kind, id, took, absf(sim.rpm_of(c))])
		check(int(s.stats.get("worked:" + kind, 0)) > 0, "%s makes %s: %s" % [kind, id, sim.readings(c)])
		_balanced(kind)
	print("  BENCH ", "; ".join(lines))


## 12 kW is more than one turbine has: the store fills slower.
func test_the_melting_furnace_wants_a_power_station() -> void:
	var speed: Array[float] = []
	for n in [1, 3]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		engines = []
		_pad(-8, -3, 14, 22)
		var bar: Vector2i = _put("busbar", 3, 4)
		for i in n:
			var e: Vector2i = _put("steam_turbine", -4, i * 4)
			s.buildings[e]["set"] = 2
			engines.append(e)
			_cable(_put("turbo_alternator", -3, i * 4), bar, "feeder_cable")
		var c: Vector2i = _put("electric_arc_furnace", 9, 4)
		for way in 3: # two wires at a time, so that all three phases carry it
			_cable(bar, c, "reinforced_cable", way, 0) if way == 0 else null
		var f: Dictionary = s.crusher_entry(c)
		f["recipe"] = RecipeDB.at("electric_arc_furnace")[0]
		for x: String in RecipeDB.RECIPES[f["recipe"]]["in"]:
			f["in"][x] = int(RecipeDB.RECIPES[f["recipe"]]["in"][x]) * 3
		_go(120.0)
		speed.append(float(s.stats.get("worked:electric_arc_furnace", 0)))
		print("  BENCH melting furnace with %d turbines: %.0f W at %.0f V, %d runs in 120 s" % [n, _watts(c), _part(c).volts, speed[-1]])
		_balanced("%d turbines" % n)
	check(speed[1] >= 2.0 and speed[1] > speed[0], "three turbines melt, one does not in this time: %s" % [speed])


## What holds itself on goes on holding when a saved world is opened (D-037): no coil may see a moment without volts.
func test_what_holds_itself_still_holds_after_loading() -> void:
	_pad(-8, -3, 14, 8)
	var g: Vector2i = _mains("alternator")
	var t: Vector2i = _put("control_transformer", 1, 0)
	var push: Vector2i = _put("push_button_station", 5, 0)
	var k: Vector2i = _put("control_contactor", 5, 2)
	var bell: Vector2i = _put("alarm_bell", 3, 3)
	_cable(g, t)
	for x: Array in [[t, push, 2, 0], [push, k, 1, 6], [k, t, 7, 3], [t, k, 2, 8], [k, push, 9, 1], [push, bell, 1, 0], [bell, t, 1, 3]]:
		_cable(x[0], x[1], "control_wire", x[2], x[3])
	var box: Vector2i = _put("control_cabinet", 9, 0)
	_board(box, ["battery_cell", "battery_cell", "push_button_no", "industrial_relay", "indicator_lamp"],
		[[0, 1, 1, 0], [0, 0, 2, 0], [2, 1, 3, 0], [3, 1, 1, 1], [0, 0, 3, 2], [3, 3, 3, 0], [0, 0, 3, 4], [3, 5, 4, 0], [4, 1, 1, 1]])
	for i in 2:
		s.buildings[box]["board"]["parts"][i]["charge"] = 40000.0
	_go(20.0)
	check(_watts(bell) < 0.01 and _on(box, 4).watts < 0.01, "silent and dark at rest")
	s.buildings[push]["push"] = 0.6
	s.buildings[box]["board"]["parts"][2]["push"] = 0.4
	_go(3.0)
	check(_watts(bell) > 5.0 and _on(box, 4).watts > 3.0, "both hold themselves after the buttons are let go")
	for turn in 2:
		var switched: int = int(s.stats.get("relay_switched", 0))
		if turn == 1: # as a world of 0.5.0 has it
			for p: Dictionary in s.buildings[box]["board"]["parts"]:
				p.erase("volts")
		sim.store_spin() # the game does it before it saves
		_reload()
		_go(3.0)
		check(_watts(bell) > 5.0, "the contactor holds after loading: %.1f W" % _watts(bell))
		check(_on(box, 4).watts > 3.0, "so does the relay on the board: %.1f W" % _on(box, 4).watts)
		eq(int(s.stats.get("relay_switched", 0)), switched, "and nothing switched")
	_balanced("held")
