extends "res://tests/era3_case.gd"
## Era III, direct current: Ohm and Kirchhoff on a board, polarity, generator, motors, batteries, cables, fuses.


func test_ohm_series_and_parallel_on_a_board() -> void:
	var c: Vector2i = _put("electrical_workstation", 0, 0)
	# cell - ammeter - 10 ohm - 10 ohm - cell; voltmeter over the second
	_board(c, ["battery_cell", "panel_ammeter", "resistor_small", "resistor_small", "panel_voltmeter"],
		[[0, 0, 1, 0], [1, 1, 2, 0], [2, 1, 3, 0], [3, 1, 0, 1], [4, 0, 3, 0], [4, 1, 3, 1]])
	s.buildings[c]["board"]["parts"][0]["charge"] = 20000.0
	_run(0.5)
	near(_on(c, 1).amps, 12.0 / 20.1, 0.02, "two resistors in series")
	near(_on(c, 4).volts, _on(c, 1).amps * 10.0, 0.05, "Ohm")
	# the second one beside the first instead
	_board(c, [], [[2, 1, 3, 0], [2, 1, 3, 1], [2, 0, 3, 0]])
	_run(0.5)
	near(_on(c, 1).amps, 12.0 / 5.1, 0.05, "two in parallel")
	near(_on(c, 2).amps + _on(c, 3).amps, _on(c, 1).amps, 0.01, "Kirchhoff: what splits comes together again")
	_run(5.0)
	_balanced("board")


func test_an_open_circuit_carries_nothing_and_a_short_opens_the_fuse() -> void:
	var c: Vector2i = _put("electrical_workstation", 0, 0)
	_board(c, ["battery_cell", "cartridge_fuse", "toggle_switch", "indicator_lamp", "battery_cell"], [[4, 0, 0, 1], [0, 0, 1, 0], [1, 1, 2, 0], [2, 1, 3, 0], [3, 1, 4, 1]])
	for i in [0, 4]:
		s.buildings[c]["board"]["parts"][i]["charge"] = 40000.0
	_run(0.5)
	near(_on(c, 3).amps, 0.0, 0.001, "switch open: dark")
	s.buildings[c]["board"]["parts"][2]["on"] = true
	_run(0.5)
	near(_on(c, 3).watts, 5.0, 1.2, "two cells in series light a 24 V lamp")
	_board(c, [], [[3, 0, 3, 1]])
	_run(3.0)
	check(s.buildings[c]["board"]["parts"][1].get("tripped", false), "a wire past the lamp blows the fuse")
	near(_on(c, 0).amps, 0.0, 0.001, "and nothing flows any more")
	_balanced("short")


func test_a_motor_turns_the_other_way_with_its_wires_swapped() -> void:
	var c: Vector2i = _put("electrical_workstation", 0, 0)
	_board(c, ["battery_cell", "battery_cell", "bench_motor"], [[0, 1, 1, 0], [0, 0, 2, 0], [1, 1, 2, 1]])
	for i in 2:
		s.buildings[c]["board"]["parts"][i]["charge"] = 40000.0
	_run(6.0)
	var w: float = _on(c, 2).omega
	near(w * 60.0 / TAU, 600.0, 120.0, "about its rated speed")
	_board(c, [], [[0, 0, 2, 0], [1, 1, 2, 1], [0, 0, 2, 1], [1, 1, 2, 0]])
	_run(6.0)
	near(_on(c, 2).omega, -w, absf(w) * 0.1, "backwards now")


func test_generator_motor_and_load_on_120_volts() -> void:
	_pad(-8, -3, 14, 3)
	var g: Vector2i = _mains("dc_generator")
	var m: Vector2i = _put("dc_motor", 4, 0)
	for i in 3:
		_put("load", 5 + i, 0)
	_cable(g, m, "reinforced_cable")
	_go(25.0)
	print("  BENCH 120 V: generator %.0f W %.1f V at %.0f rpm, motor %.0f W %.1f V at %.0f rpm" % [_watts(g), _part(g).volts, sim.rpm_of(g), _watts(m), _part(m).volts, sim.rpm_of(m)])
	near(absf(sim.rpm_of(g)), 150.0, 6.0, "the governor holds the engine")
	near(absf(_part(m).volts), 120.0, 15.0, "120 V arrive")
	check(absf(sim.rpm_of(m)) > 90.0, "it carries three loads")
	var shaft: float = float(s.ledger.get("shaft_from_current", 0.0))
	check(shaft > 100.0 and shaft < float(s.ledger["current_used"]), "less leaves the motor than went in")
	check(float(s.ledger["current_made"]) < float(s.ledger["shaft_to_dynamo"]) * 1.001, "and less leaves the generator than its shaft gave")
	_balanced("generator and motor")


func test_a_thin_cable_loses_more_and_burns_on_overload() -> void:
	_pad(-8, -3, 14, 8)
	var g: Vector2i = _mains("dc_generator")
	var m: Vector2i = _put("heavy_dc_motor", 5, 0)
	_put("load", 6, 0)
	var l: Dictionary = _cable(g, m)
	_go(10.0)
	check(not l.get("burnt", false) and _watts(m) > 50.0, "one load is no trouble")
	_put("brake", 7, 0)
	s.buildings[Vector2i(7, 0)]["on"] = true
	_put("brake", 8, 0)
	s.buildings[Vector2i(8, 0)]["on"] = true
	check(float(s.ledger["wire_loss"]) > 0.0, "a loss is written down")
	var waited: float = 10.0
	while not l.get("burnt", false) and waited < 120.0:
		_go(5.0)
		waited += 5.0
	check(l.get("burnt", false), "a jammed motor burns a 10 A cable (%.1f A after %.0f s)" % [l.get("amps", 0.0), waited])
	_go(1.0)
	near(_watts(m), 0.0, 0.1, "then the motor is dead")
	check(CircuitText.diagnose(sim.plant.current, m, s.buildings[m]) != "", "and says something")


func test_batteries_store_and_give_back_less_than_they_took() -> void:
	_pad(-8, -3, 14, 8)
	var g: Vector2i = _mains("dc_generator")
	var pole: Vector2i = _put("busbar", 0, 0)
	var rack: Vector2i = _put("battery_rack", 3, 2)
	var m: Vector2i = _put("dc_motor", 5, 0)
	_put("load", 6, 0)
	_cable(g, pole, "reinforced_cable")
	_cable(pole, rack, "reinforced_cable")
	_cable(pole, m, "reinforced_cable")
	_full(rack, 0.5)
	_go(30.0)
	var speed: float = absf(sim.rpm_of(m))
	bm.configure(engines[0], "on", false)
	_run(60.0)
	check(float(s.ledger.get("battery_out", 0.0)) > 1000.0, "the rack gives when the engine stands")
	check(absf(sim.rpm_of(m)) > speed * 0.7, "and the motor keeps turning: %.0f of %.0f rpm" % [sim.rpm_of(m), speed])
	_balanced("battery")
	# all it can hold, all it gives: never more
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
	var bank: Vector2i = _full(_put("battery_bank", 0, 0), 0.002)
	var lamp: Vector2i = _put("electric_lamp", 2, 0)
	_cable(bank, lamp)
	_run(200.0)
	near(float(s.buildings[bank]["charge"]), 0.0, 1.0, "empty at last")
	check(float(s.ledger["current_used"]) <= 3000.0, "and no more came out than was in it")
	near(_watts(lamp), 0.0, 0.01, "dark")


func test_series_batteries_make_96_volts() -> void:
	var a: Vector2i = _full(_put("battery_bank", 0, 0), 0.5)
	var b: Vector2i = _full(_put("battery_bank", 2, 0), 0.5)
	var v: Vector2i = _put("voltmeter", 4, 0)
	_cable(a, b, "control_wire", 1, 0)
	_cable(a, v, "control_wire", 0, 0)
	_cable(b, v, "control_wire", 1, 1)
	_run(1.0)
	near(_part(v).volts, 96.0, 1.5, "plus to minus adds up")


func test_breaker_opens_and_stays_open_while_the_fault_is_there() -> void:
	_pad(-8, -3, 14, 8)
	var g: Vector2i = _full(_put("battery_rack", 0, 0))
	var k: Vector2i = _put("line_breaker", 3, 0)
	var m: Vector2i = _put("dc_motor", 7, 0)
	_put("load", 8, 0)
	_cable(g, k, "reinforced_cable")
	_cable(k, m, "reinforced_cable", 1, 0)
	_go(20.0)
	check(not s.buildings[k].get("tripped", false) and _watts(m) > 50.0, "it lets the motor start")
	for x in [9, 10]:
		_put("brake", x, 0)
		s.buildings[Vector2i(x, 0)]["on"] = true
	_go(5.0)
	var waited: float = 5.0
	while not s.buildings[k].get("tripped", false) and waited < 60.0:
		_go(1.0)
		waited += 1.0
	print("  BENCH breaker opens after %.0f s at %.1f A" % [waited, _part(k).amps])
	check(s.buildings[k].get("tripped", false), "it opens")
	_go(1.0)
	near(_watts(m), 0.0, 0.1, "dead behind it")
	_go(90.0) # the motor cools as well
	bm.configure(k, "tripped", null)
	s.buildings[k].erase("hot")
	_go(60.0)
	check(s.buildings[k].get("tripped", false), "set again with the fault still there: it opens again")


func test_everything_on_a_board_survives_a_save() -> void:
	var c: Vector2i = _put("control_cabinet", 0, 0)
	var bank: Vector2i = _full(_put("battery_bank", 2, 0), 0.5)
	_board(c, ["battery_cell", "latching_relay", "time_relay", "panel_breaker"], [[-1, 0, 3, 0], [3, 1, 1, 0], [1, 1, -1, 1]])
	s.buildings[c]["board"]["parts"][0]["charge"] = 1234.0
	s.buildings[c]["board"]["parts"][2]["set"] = 3
	_cable(bank, c, "control_wire", 0, 0)
	_cable(bank, c, "control_wire", 1, 1)
	_cable(bank, c, "control_wire", 1, 2)
	_run(1.0)
	var want: Dictionary = Board.copy(s.buildings[c]["board"])
	_reload()
	var got: Dictionary = Board.copy(s.buildings[c]["board"])
	eq(got["wires"], want["wires"], "wires")
	eq((got["parts"] as Array).map(func(p: Dictionary) -> Array: return [p["kind"], p["x"], p["y"], p.get("set"), p.get("in"), snappedf(p.get("charge", 0.0), 0.01)]),
		(want["parts"] as Array).map(func(p: Dictionary) -> Array: return [p["kind"], p["x"], p["y"], p.get("set"), p.get("in"), snappedf(p.get("charge", 0.0), 0.01)]), "parts and what they remember")
	eq(int(s.buildings[bank]["links"][2]["b"]), 2, "cable with its posts")
	_run(1.0)
	check(_on(c, 1).volts > 40.0, "and the current is back: %.1f V" % _on(c, 1).volts)
