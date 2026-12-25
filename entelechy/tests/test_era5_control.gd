extends "res://tests/era5_case.gd"
## The industrial blueprints on made boards, in housings, with real motors, pumps, boilers and belts behind them. What
## counts here is what the machine does, not what the output says.


func test_a_board_turns_a_motor_both_ways() -> void:
	var g: Vector2i = _supply()
	var v: Vector2i = _put("motor_drive", 3, 0)
	var m: Vector2i = _put("industrial_motor", 6, 0)
	_cable(g, v)
	_cable(v, m, "insulated_cable", 1, 0)
	var bat: Vector2i = _battery(0, 4)
	var h: Vector2i = _house(3, 4, bat)
	_on_board(h, _made("BP-021", {"pause": 1}))
	var k: Vector2i = _put("operator_panel", 6, 4)
	_keys(k, h, "BP-021", ["FORWARD", "REVERSE", "ENABLE", "STOP"])
	var o: Vector2i = _house(3, 6, bat) # forward or reverse: go
	_on_board(o, _made("BP-004"))
	_wire(h, str(_screw("BP-021", "FORWARD_DRIVER")), o, str(_screw("BP-004", "A")))
	_wire(h, str(_screw("BP-021", "REVERSE_DRIVER")), o, str(_screw("BP-004", "B")))
	_wire(o, str(_screw("BP-004", "Y")), v, "S")
	_wire(h, "-", o, "-") # two boards that talk need one ground
	_wire(h, str(_screw("BP-021", "REVERSE_DRIVER")), v, "D")
	_wire(h, "-", v, "0")
	_press(k, 3)
	_go(1.0)
	near(sim.rpm_of(m), 0.0, 1.0, "nobody asks: it stands")
	_press(k, 1)
	_go(6.0)
	var one: float = sim.rpm_of(m)
	check(absf(one) > 20.0, "forward: %.0f rpm, %s; %s" % [one, sim.diagnose(v), _volts(h)])
	_press(k, 1)
	_press(k, 2)
	_go(0.6)
	for x: String in ["FORWARD_DRIVER", "REVERSE_DRIVER"]:
		near((_run_of(h) as ElHouse).screw(1 + _screw("BP-021", x)), 0.0, 0.3, "between the two neither is asked for: %s" % x)
	_go(9.0)
	check(sim.rpm_of(m) * one < 0.0 and absf(sim.rpm_of(m)) > 20.0, "back: %.0f rpm" % sim.rpm_of(m))
	_press(k, 1)
	_go(5.0) # the drive takes its time
	near(float(s.buildings[v].get("duty", 0.0)), 0.0, 0.02, "both at once: neither")
	_balanced("direction control")


func test_a_level_sets_the_speed_of_a_motor() -> void:
	var g: Vector2i = _supply()
	var v: Vector2i = _put("motor_drive", 3, 0)
	var m: Vector2i = _put("industrial_motor", 6, 0)
	_cable(g, v)
	_cable(v, m, "insulated_cable", 1, 0)
	var h: Vector2i = _house(3, 4, _battery(0, 4))
	_on_board(h, _made("BP-022"))
	var k: Vector2i = _put("operator_panel", 6, 4)
	_feed_from(h, k)
	_wire(k, "KEY1", h, str(_screw("BP-022", "ENABLE")))
	var t: Vector2i = _put("water_tank", 9, 0)
	s.buildings[t]["water"] = 60.0
	_sense("level_sensor", Vector2i(10, 0), t, h, "BP-022", "SPEED")
	_wire(h, str(_screw("BP-022", "SMOOTH")), v, "S")
	_wire(h, "-", v, "0")
	_go(3.0)
	near(float(s.buildings[v].get("duty", 0.0)), 0.0, 0.05, "not enabled: %s" % sim.diagnose(v))
	_press(k, 1)
	_go(7.0)
	var slow: float = absf(sim.rpm_of(m))
	near(float(s.buildings[v].get("duty", 0.0)), 0.34, 0.08, "a third of the tank, a third of the volts")
	s.buildings[t]["water"] = 190.0
	_go(7.0)
	check(slow > 5.0 and absf(sim.rpm_of(m)) > slow * 1.6, "fuller, faster: %.0f, then %.0f rpm" % [slow, sim.rpm_of(m)])
	_press(k, 1)
	_go(2.5)
	near(float(s.buildings[v].get("duty", 0.0)), 0.0, 0.05, "and off")
	_balanced("pulse width control")


func test_a_board_stops_a_machine_that_draws_too_much() -> void:
	var g: Vector2i = _supply()
	var m: Vector2i = _put("solder_station", 4, 0)
	_cable(g, m)
	var h: Vector2i = _house(3, 4, _battery(0, 4))
	_on_board(h, _made("BP-023", {"volts": 2, "amps": 5, "delay": 0}))
	var k: Vector2i = _put("operator_panel", 6, 4)
	_keys(k, h, "BP-023", ["ENABLE", "RESET"])
	var amps: Vector2i = _sense("current_sensor", Vector2i(5, 0), m, h, "BP-023", "CURRENT")
	bm.configure(amps, "set", 1) # up to 50 A
	_sense("voltage_sensor", Vector2i(4, 1), m, h, "BP-023", "VOLTAGE")
	var i: Vector2i = _put("machine_interface", 4, -1)
	_turn_to(i, m)
	_feed_from(h, i)
	_wire(h, str(_screw("BP-023", "READY")), i, "ENABLE")
	_wire(h, str(_screw("BP-023", "TRIP_REQUEST")), i, "STOP")
	var e: Dictionary = s.crusher_entry(m)
	for id: String in Processing.recipe_of(e)["in"]:
		Processing.put(e, id, int(Processing.recipe_of(e)["in"][id]) * 6)
	_until(20.0, func() -> bool: return absf(float(s.buildings[m].get("volts", 0.0))) > 200.0)
	_press(k, 1) # not before the alternator has its speed
	_go(4.0)
	check(not s.buildings[m].get("halt", false), "it works: %.1f A, %s, %s" % [absf(_part(m).amps), sim.diagnose(i), str(range(1, 8).map(func(n: int) -> String: return "%d: %.2f" % [n, (_run_of(h) as ElHouse).screw(1 + n)]))])
	bm.configure(amps, "set", 0) # the same current now fills more than half of the scale: as if it had jammed
	_go(1.5)
	check(s.buildings[m].get("halt", false), "too much current: held; %s" % sim.diagnose(i))
	bm.configure(amps, "set", 1)
	_go(1.0)
	check(s.buildings[m].get("halt", false), "it stays held when the current is gone")
	_press(k, 2)
	_go(0.6)
	_press(k, 2)
	_go(0.6)
	check(not s.buildings[m].get("halt", false), "until somebody presses RESET: %s" % sim.diagnose(h))
	_balanced("protection monitor")


func test_a_board_moves_water_between_two_tanks() -> void:
	var g: Vector2i = _supply()
	var h: Vector2i = _house(3, 3, _battery(0, 3))
	_on_board(h, _made("BP-025", {"flow": 1}))
	var from: Vector2i = _put("water_tank", 3, 7)
	var pump: Vector2i = _put("electric_pump", 4, 7)
	var pipe: Vector2i = _put("water_valve", 5, 7)
	var to: Vector2i = _put("water_tank", 6, 7)
	s.buildings[from]["water"] = 200.0
	s.buildings[to]["water"] = 40.0
	_sense("level_sensor", Vector2i(2, 7), from, h, "BP-025", "SOURCE_LEVEL")
	_sense("level_sensor", Vector2i(7, 7), to, h, "BP-025", "DESTINATION_LEVEL")
	var flow: Vector2i = _put("flow_sensor", 4, 6)
	_turn_to(flow, pump)
	_cable(flow, h, "sensor_cable", 0, _way("electronics_housing", 3, "sensor at 4"))
	var k: Vector2i = _put("operator_panel", 6, 3)
	_keys(k, h, "BP-025", ["ENABLE"])
	_wire(h, str(_screw("BP-025", "SOURCE_LOW")), k, "LAMP1")
	_wire(h, str(_screw("BP-025", "DESTINATION_FULL")), k, "LAMP2")
	_wire(h, str(_screw("BP-025", "FAULT")), k, "LAMP3")
	_over(_bar(g, [[2, 6]]), h, 1, pump)
	_go(1.0)
	near(float(s.buildings[to]["water"]), 40.0, 0.5, "nothing flows yet")
	_press(k, 1)
	_go(6.0)
	check(_closed(h, 1) and float(s.buildings[to]["water"]) > 41.0, "the pump runs: %.1f l, %s, %s" % [float(s.buildings[to]["water"]), sim.diagnose(pump), sim.diagnose(h)])
	s.buildings[to]["water"] = 150.0
	var all: float = float(s.buildings[from]["water"]) + 150.0
	_until(40.0, func() -> bool: return not _closed(h, 1))
	_go(1.0)
	near(float(s.buildings[to]["water"]), 160.0, 4.0, "it stops at eight tenths")
	eq(int(s.buildings[k].get("lit", 0)) & 2, 2, "and says so")
	near(float(s.buildings[from]["water"]) + float(s.buildings[to]["water"]) + float(s.buildings[pump].get("water", 0.0)) + float(s.buildings[pipe].get("water", 0.0)), all, 2.0, "not a drop came from nowhere")
	s.buildings[to]["water"] = 20.0
	bm.configure(pipe, "on", false)
	_until(14.0, func() -> bool: return int(s.buildings[k].get("lit", 0)) & 4 == 4)
	_go(0.4)
	check(not _closed(h, 1), "a closed valve: the pump is stopped, nothing flows; %s" % sim.diagnose(flow))
	eq(int(s.buildings[k].get("lit", 0)) & 4, 4, "FAULT is lit: %s, %.0f and %.0f l" % [_volts(h), float(s.buildings[from]["water"]), float(s.buildings[to]["water"])])
	bm.configure(pipe, "on", true)
	_press(k, 1)
	_go(0.6)
	_press(k, 1)
	_go(6.0)
	check(_closed(h, 1), "open again and enabled again it goes on")
	s.buildings[from]["water"] = 20.0
	_go(1.0)
	check(not _closed(h, 1), "it leaves the first tank its least")
	eq(int(s.buildings[k].get("lit", 0)) & 1, 1, "and says that it is low")
	_balanced("reservoir transfer")


func test_a_board_looks_after_a_boiler() -> void:
	var g: Vector2i = _supply()
	var h: Vector2i = _house(6, 4, _battery(3, 4))
	_pad(7, 3, 13, 10)
	_on_board(h, _made("BP-026"))
	var id: String = "BP-026"
	var c: Vector2i = _put("industrial_boiler", 10, 7)
	var b: Dictionary = s.buildings[c]
	var litres: float = BuildingDB.INFO["industrial_boiler"]["litres"]
	b["water"] = 0.4 * litres
	b["heat"] = 0.4 * litres * 12000.0
	Logistics.stoke(b, "coal", 1)
	var pump: Vector2i = _put("electric_pump", 10, 6, 1) # its water goes in at the back
	var tank: Vector2i = _put("water_tank", 10, 5)
	s.buildings[tank]["water"] = 190.0
	var mine: Array = BuildingDB.cells_of(c, b)
	var free: Array = []
	for x: Vector2i in mine:
		for d: Vector2i in BuildingDB.DIRS:
			if not mine.has(x + d) and x + d != pump and not free.has(x + d) and x + d != c + Vector2i(1, 0):
				free.append(x + d)
	var level: Vector2i = _sense("level_sensor", free[0], c, h, id, "WATER_LEVEL")
	var hot: Vector2i = _sense("temperature_sensor", free[1], c, h, id, "TEMPERATURE")
	bm.configure(hot, "set", 1) # up to 400 degrees
	_sense("pressure_sensor", free[2], c, h, id, "PRESSURE")
	var arm: Vector2i = _put("electric_inserter", free[3].x, free[3].y)
	var ahead: Vector2i = mine.filter(func(x: Vector2i) -> bool: return absi(x.x - arm.x) + absi(x.y - arm.y) == 1)[0]
	_turn_to(arm, ahead)
	bm.configure(arm, "reach", 1)
	var coal: Vector2i = _put("crate", (arm * 2 - ahead).x, (arm * 2 - ahead).y)
	s.buildings[coal]["items"] = {"coal": 40}
	var k: Vector2i = _put("operator_panel", 6, 6)
	_keys(k, h, id, ["ENABLE"])
	_wire(h, str(_screw(id, "WARNING")), k, "LAMP1")
	_wire(h, str(_screw(id, "SHUTDOWN")), k, "LAMP2")
	var bar: Vector2i = _bar(g, [[2, 6], [7, 8]])
	_over(bar, h, 1, pump)
	_over(bar, h, 2, arm)
	_go(3.0)
	check(not _closed(h, 1) and not _closed(h, 2), "without ENABLE it leaves the boiler alone")
	eq(int(s.buildings[coal]["items"].get("coal", 0)), 40, "and the arm its coal")
	_press(k, 1)
	_go(6.0)
	check(_closed(h, 1) and float(b["water"]) > 0.4 * litres + 1.0, "too little water: it feeds, %.1f l; %s; %s; %s" % [float(b["water"]), sim.diagnose(pump), sim.diagnose(level), sim.diagnose(h)])
	_until(25.0, func() -> bool: return int(s.buildings[coal]["items"].get("coal", 0)) < 40)
	check(_closed(h, 2) and int(s.buildings[coal]["items"].get("coal", 0)) < 40, "too little pressure: the arm brings coal; %s" % sim.diagnose(arm))
	b["water"] = 0.77 * litres
	_until(12.0, func() -> bool: return not _closed(h, 1))
	near(float(b["water"]), 0.8 * litres, 0.03 * litres, "it stops feeding at eight tenths")
	eq(int(s.buildings[k].get("lit", 0)), 0, "nothing to warn of")
	b["heat"] = float(b["water"]) * 12000.0
	bm.configure(hot, "set", 2) # the same warmth is now the end of the scale
	_go(2.5)
	check(not _closed(h, 2), "too hot: no more coal")
	eq(int(s.buildings[k].get("lit", 0)) & 3, 3, "it warns and has shut down; %s" % sim.diagnose(hot))
	bm.configure(hot, "set", 1)
	_go(2.0)
	eq(int(s.buildings[k].get("lit", 0)) & 2, 2, "and waits for a hand")
	_press(k, 1)
	_go(0.6)
	_press(k, 1)
	_go(1.0)
	eq(int(s.buildings[k].get("lit", 0)) & 2, 0, "ENABLE once off and on: it goes on")
	bm.configure(level, "tripped", true)
	_go(2.5)
	check(not _closed(h, 1) and not _closed(h, 2), "a broken float: neither water nor coal")
	check(b.get("on", true), "the boiler itself was never touched")
	_balanced("boiler supervisor")


func test_a_board_cools_what_gets_warm() -> void:
	var g: Vector2i = _supply()
	var h: Vector2i = _house(6, 4, _battery(3, 4))
	_pad(8, 5, 12, 11)
	_on_board(h, _made("BP-027"))
	var id: String = "BP-027"
	var c: Vector2i = _put("crystal_grower", 10, 8)
	var pump: Vector2i = _put("electric_pump", 10, 7, 1)
	var tank: Vector2i = _put("water_tank", 10, 6)
	s.buildings[tank]["water"] = 180.0
	s.buildings[c]["water"] = 6.0
	s.buildings[c]["heat"] = 150000.0
	var hot: Vector2i = _sense("temperature_sensor", Vector2i(11, 8), c, h, id, "TEMPERATURE")
	bm.configure(hot, "set", 2) # up to 100 degrees
	_sense("level_sensor", Vector2i(11, 6), tank, h, id, "COOLANT_LEVEL")
	var fan: Vector2i = _put("ventilation_fan", 9, 8)
	var k: Vector2i = _put("operator_panel", 6, 6)
	_keys(k, h, id, ["ENABLE"])
	_wire(h, str(_screw(id, "WARNING")), k, "LAMP1")
	var bar: Vector2i = _bar(g, [[2, 6], [7, 8]])
	_over(bar, h, 1, pump)
	_over(bar, h, 2, fan)
	_go(1.0)
	var first: float = PlantText.degrees(s.buildings[c])
	check(first > 80.0 and _watts(fan) < 1.0, "hot, and nobody does anything about it: %.0f degrees" % first)
	_press(k, 1)
	_go(2.0)
	check(_closed(h, 1) and _closed(h, 2) and _watts(fan) > 80.0, "pump and fan run: %.0f W; %s" % [_watts(fan), sim.diagnose(h)])
	_until(60.0, func() -> bool: return PlantText.degrees(s.buildings[c]) < 39)
	_go(0.6)
	check(float(s.buildings[c]["water"]) > 20.0, "water came: %.0f l; %s" % [float(s.buildings[c]["water"]), sim.diagnose(pump)])
	check(PlantText.degrees(s.buildings[c]) < first - 30.0, "and made it cooler: %.0f, then %d degrees" % [first, PlantText.degrees(s.buildings[c])])
	check(not _closed(h, 2), "the fan rests first: %d degrees, %s" % [PlantText.degrees(s.buildings[c]), _volts(h)])
	s.buildings[c]["water"] = 6.0
	s.buildings[c]["heat"] = 150000.0
	s.buildings[tank]["water"] = 4.0
	_go(1.5)
	check(not _closed(h, 1), "without coolant the pump stands")
	eq(int(s.buildings[k].get("lit", 0)) & 1, 1, "and somebody is told")
	_balanced("cooling control")


func test_a_board_finds_a_jam() -> void:
	var g: Vector2i = _supply()
	var h: Vector2i = _house(3, 4, _battery(0, 4))
	var id: String = "BP-028"
	_on_board(h, _made(id, {"wait": 1}))
	var belts: Array[Vector2i] = []
	for x in 4:
		belts.append(_put("electric_conveyor", 3 + x, 8))
	_cable(_bar(g, [[1, 6]]), belts[0])
	var last: Vector2i = _put("crate", 7, 8)
	var rd: Vector2i = _put("item_reader", 5, 9)
	_turn_to(rd, belts[2])
	var stop: Vector2i = _put("machine_interface", 3, 7)
	_turn_to(stop, belts[0])
	var stuck: Vector2i = _put("machine_interface", 5, 7) # by hand it lets the belt run, off it stands for a jam
	_turn_to(stuck, belts[2])
	bm.configure(stuck, "mode", ElGadgets.HAND)
	var k: Vector2i = _put("operator_panel", 6, 4)
	_keys(k, h, id, ["CONVEYOR_ENABLE"])
	for c: Vector2i in [rd, stop]:
		_feed_from(h, c)
	_wire(rd, "VALID", h, str(_screw(id, "ITEM_PRESENT")))
	_wire(rd, "MOVE", h, str(_screw(id, "ITEM_MOVE")))
	_wire(rd, "SPACE", h, str(_screw(id, "DESTINATION_READY")))
	_wire(h, str(_screw(id, "READY")), stop, "ENABLE")
	_wire(h, str(_screw(id, "UPSTREAM_STOP")), stop, "STOP")
	_wire(h, str(_screw(id, "JAM_WARNING")), k, "LAMP1")
	_go(1.0)
	check(s.buildings[belts[0]].get("halt", false), "nobody enabled the line: the first belt is held")
	_press(k, 1)
	_go(2.0)
	check(not s.buildings[belts[0]].get("halt", false), "now it may run: %s" % sim.diagnose(stop))
	var lo: Logistics = sim.logistics
	lo.give(belts[0], "gravel", belts[0] + Vector2i(-1, 0))
	_until(20.0, func() -> bool: return Logistics.crate_total(s.buildings[last]) > 0)
	eq(Logistics.crate_total(s.buildings[last]), 1, "a piece goes through: %s; %s" % [sim.diagnose(belts[0]), sim.diagnose(belts[2])])
	eq(int(s.buildings[k].get("lit", 0)) & 1, 0, "and is no jam")
	lo.give(belts[1], "gravel", belts[0])
	for _i in 200:
		_run(0.1)
		if ElGadgets.seen(s, belts[2]) != "":
			break
	bm.configure(stuck, "mode", ElGadgets.OFF)
	_go(3.0)
	eq(int(s.buildings[k].get("lit", 0)) & 1, 1, "a piece that lies still is one: %s" % sim.diagnose(rd))
	check(s.buildings[belts[0]].get("halt", false), "and the belt before it stops")
	bm.configure(stuck, "mode", ElGadgets.HAND)
	_go(3.0)
	eq(int(s.buildings[k].get("lit", 0)) & 1, 0, "free again")
	check(not s.buildings[belts[0]].get("halt", false), "everything runs")
	_balanced("jam detector")


func test_a_board_sorts_by_kind() -> void:
	var h: Vector2i = _house(3, 0, _battery(0, 0))
	var id: String = "BP-029"
	_on_board(h, _made(id, {"rest": 3}))
	var gate: Vector2i = _put("route_gate", 8, 4)
	var rd: Vector2i = _put("item_reader", 7, 4)
	_turn_to(rd, gate)
	bm.configure(rd, "picks", ["copper_wire", "steel_plate", ""])
	var out: Array[Vector2i] = [_put("crate", 8, 3), _put("crate", 9, 4), _put("crate", 8, 5)]
	var k: Vector2i = _put("operator_panel", 6, 0)
	_keys(k, h, id, ["ENABLE"])
	for c: Vector2i in [gate, rd]:
		_feed_from(h, c)
	for w: Array in [["VALID", "ITEM_VALID"], ["CLASS0", "CLASS0"], ["CLASS1", "CLASS1"]]:
		_wire(rd, w[0], h, str(_screw(id, w[1])))
	for n in 3:
		_wire(gate, "READY%d" % (n + 1), h, str(_screw(id, "READY%d" % (n + 1))))
	for n in 2:
		_wire(h, str(_screw(id, "ROUTE%d" % n)), gate, "ROUTE%d" % n)
	_wire(h, str(_screw(id, "BLOCKED")), k, "LAMP1")
	var lo: Logistics = sim.logistics
	var from: Vector2i = gate + Vector2i(-1, 0)
	_go(1.0)
	lo.give(gate, "steel_plate", from)
	_go(1.0)
	eq(Logistics.items_of(s.buildings[gate]).size(), 1, "not enabled: it waits")
	_press(k, 1)
	_go(2.0)
	for x: Array in [["steel_plate", 1], ["copper_wire", 0], ["gravel", 2], ["copper_wire", 0], ["steel_plate", 1]]:
		var had: int = Logistics.crate_total(s.buildings[out[x[1]]])
		if x[0] == "steel_plate" and had == 0:
			had = -1 # the one that waited is there by now
			eq(int(Logistics.crate_items(s.buildings[out[1]]).get("steel_plate", 0)), 1, "the one that waited went ahead: %s" % sim.diagnose(gate))
			continue
		lo.give(gate, x[0], from)
		_until(4.0, func() -> bool: return Logistics.items_of(s.buildings[gate]).is_empty())
		eq(Logistics.crate_total(s.buildings[out[x[1]]]), had + 1, "%s goes where it belongs" % x[0])
	s.buildings[out[0]]["items"] = {"copper_wire": int(BuildingDB.CRATES["crate"])}
	lo.give(gate, "copper_wire", from)
	_go(1.5)
	eq(Logistics.items_of(s.buildings[gate]).size(), 1, "its crate is full: it stays")
	eq(int(s.buildings[k].get("lit", 0)) & 1, 1, "BLOCKED says so")
	s.buildings[out[0]]["items"] = {}
	_go(2.0)
	eq(int(Logistics.crate_items(s.buildings[out[0]]).get("copper_wire", 0)), 1, "room again: it goes on")
	_balanced("sorter control")


func test_a_board_ends_a_batch() -> void:
	var g: Vector2i = _supply()
	var m: Vector2i = _put("solder_station", 4, 0)
	_cable(g, m)
	var h: Vector2i = _house(3, 4, _battery(0, 4))
	var id: String = "BP-030"
	var e: Dictionary = s.crusher_entry(m)
	var r: Dictionary = Processing.recipe_of(e)
	var each: int = r["out"].values()[0]
	_on_board(h, _made(id, {"target": each * 2}))
	var k: Vector2i = _put("operator_panel", 6, 4)
	bm.configure(k, "springs", 7)
	_keys(k, h, id, ["START", "STOP", "RESET"])
	_wire(h, str(_screw(id, "BATCH_COMPLETE")), k, "LAMP1")
	var i: Vector2i = _put("machine_interface", 5, 0)
	_turn_to(i, m)
	_feed_from(h, i)
	_wire(i, "DONE", h, str(_screw(id, "EVENT")))
	_wire(h, str(_screw(id, "PRODUCTION_ENABLE")), i, "ENABLE")
	for it: String in r["in"]:
		Processing.put(e, it, int(r["in"][it]) * 6)
	_go(3.0)
	var had: int = int(e.get("sum", 0))
	check(s.buildings[m].get("halt", false) and had == 0, "nobody pressed START")
	_press(k, 1)
	_until(200.0, func() -> bool: return int(s.buildings[k].get("lit", 0)) & 1 == 1)
	_go(1.0)
	var made: int = int(e.get("sum", 0))
	check(made == each * 2 or made == each * 3, "two runs, and the one it had begun: %d; %s" % [made, sim.diagnose(h)])
	check(s.buildings[m].get("halt", false), "the machine is held")
	eq(int(s.stats.get("batches", 0)), 1, "the batch counts")
	check(Processing.has_inputs(e), "though it has material left")
	_go(10.0)
	eq(int(e.get("sum", 0)), made, "and stays so")
	_press(k, 3)
	_go(1.0)
	_press(k, 1)
	_until(120.0, func() -> bool: return int(e.get("sum", 0)) > made)
	check(int(e.get("sum", 0)) > made, "RESET and START: the next batch")
	_balanced("batch control")
