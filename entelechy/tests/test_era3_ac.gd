extends "res://tests/era3_case.gd"
## Era III, alternating current: frequency, induction motors, power factor, instruments, transformers, the long line.


func test_frequency_follows_the_shaft() -> void:
	_pad(-8, -3, 8, 3)
	var g: Vector2i = _mains("alternator")
	var f: Vector2i = _put("frequency_meter", 1, 0)
	var lamp: Vector2i = _put("factory_lamp", 3, 0)
	_cable(g, f)
	_cable(f, lamp)
	for t: Array in [[3, 150.0], [2, 120.0], [1, 90.0]]:
		s.buildings[engines[0]]["set"] = t[0]
		_go(40.0)
		near(sim.rpm_of(g), t[1], t[1] * 0.03, "the governor holds it")
		near(CircuitText.reading(_part(f)).to_float(), absf(sim.rpm_of(g)) / 3.0, 0.6, "twenty poles at %.0f rpm" % t[1])
	check(_part(lamp).volts < 230.0 * 0.75, "slower means fewer volts: %.0f" % _part(lamp).volts)
	_balanced("lamp")


func test_induction_motor_slips_and_takes_current_that_does_no_work() -> void:
	_pad(-8, -3, 16, 5)
	var g: Vector2i = _mains("alternator")
	var pf: Vector2i = _put("power_factor_meter", 1, 0)
	var m: Vector2i = _put("induction_motor", 4, 0)
	_cable(g, pf)
	_cable(pf, m, "insulated_cable", 1, 0)
	_go(30.0)
	var idle: float = absf(sim.rpm_of(m))
	var idle_pf: float = CircuitText.reading(_part(pf)).to_float()
	for i in 6:
		_put("load", 5 + i, 0)
	_go(20.0)
	var sync: float = _part(g).zone.hz * 3.0
	var pf_now: float = CircuitText.reading(_part(pf)).to_float()
	print("  BENCH induction motor: %.0f rpm idle, %.0f of %.0f rpm with 6 loads, power factor %.2f idle, %.2f loaded" % [idle, sim.rpm_of(m), sync, idle_pf, pf_now])
	check(absf(sim.rpm_of(m)) < sync and absf(sim.rpm_of(m)) > sync * 0.85, "it runs a little behind the field")
	check(idle > absf(sim.rpm_of(m)), "and further behind under load")
	check(idle_pf < pf_now and pf_now < 1.0 and pf_now > 0.6, "idle it takes mostly current that does no work")
	var amps: float = _part(g).amps
	var bank: Vector2i = _put("power_factor_bank", 1, 3)
	_cable(g, bank)
	_go(5.0)
	check(_part(g).amps < amps * 0.97, "a capacitor bank takes that off the generator: %.2f to %.2f A" % [amps, _part(g).amps])
	_balanced("motor")


func test_three_phases_drive_and_one_missing_stops_it() -> void:
	_pad(-8, -3, 16, 5)
	var g: Vector2i = _mains("three_phase_alternator")
	var k: Vector2i = _put("isolator", 2, 0)
	var m: Vector2i = _put("three_phase_motor", 6, 0)
	_put("load", 7, 0)
	_put("load", 8, 0)
	var lamp: Vector2i = _put("factory_lamp", 2, 3)
	_cable(g, k, "three_core_cable")
	_cable(k, m, "three_core_cable", 1, 0)
	_go(30.0)
	check(absf(sim.rpm_of(m)) < 1.0, "isolator open: it stands")
	bm.configure(k, "on", true)
	_go(30.0)
	check(absf(sim.rpm_of(m)) > 130.0, "closed: %.0f rpm" % sim.rpm_of(m))
	near(_part(m).volts, 400.0, 30.0, "400 V between two wires")
	# two single wires instead of three
	bm.configure(k, "links", null)
	_cable(k, m, "control_wire", 3, 0)
	_cable(k, m, "control_wire", 4, 1)
	_go(5.0)
	check(absf(sim.rpm_of(m)) > 100.0 and CircuitText.diagnose(sim.plant.current, m, s.buildings[m]).begins_with("PHASE MISSING"), "one wire less: it carries on, badly")
	bm.configure(k, "on", false)
	_go(40.0)
	bm.configure(k, "on", true)
	_go(10.0)
	check(absf(sim.rpm_of(m)) < 5.0, "but it does not start again: %.0f rpm" % sim.rpm_of(m))
	check(CircuitText.diagnose(sim.plant.current, m, s.buildings[m]).begins_with("PHASE MISSING"), "and says why: %s" % CircuitText.diagnose(sim.plant.current, m, s.buildings[m]))
	check(lamp != g, "placed")


func test_currents_do_not_mix() -> void:
	_pad(-8, -3, 8, 5)
	var g: Vector2i = _mains("alternator")
	var d: Vector2i = _put("steam_converter", 0, 3)
	var bar: Vector2i = _put("busbar", 1, 0)
	var lamp: Vector2i = _put("factory_lamp", 3, 0)
	s.buildings[d]["steam"] = PlantSim.capacity(s.buildings[d], "steam")
	_cable(g, bar)
	_cable(d, bar)
	_cable(bar, lamp)
	_go(5.0)
	near(_watts(lamp), 0.0, 0.01, "nothing flows")
	check(CircuitText.diagnose(sim.plant.current, lamp, s.buildings[lamp]).begins_with("MIXED CURRENT"), CircuitText.diagnose(sim.plant.current, lamp, s.buildings[lamp]))
	# a transformer passes no direct current
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
	engines = []
	_pad(-1, -1, 6, 3)
	var bank: Vector2i = _full(_put("battery_rack", 0, 0))
	var t: Vector2i = _put("lighting_transformer", 3, 0)
	lamp = _put("factory_lamp", 5, 0)
	_cable(bank, t)
	_cable(t, lamp, "insulated_cable", 1, 0)
	_run(3.0)
	near(_watts(lamp), 0.0, 0.01, "no direct current through a transformer")
	near(_part(t).amps, 0.0, 0.01, "and it is left off")


func test_a_second_alternator_joins_only_in_step() -> void:
	_pad(-8, -3, 8, 9)
	var a: Vector2i = _mains("alternator")
	var b: Vector2i = _mains("alternator", -4, 5)
	s.buildings[engines[1]]["set"] = 2
	var bar: Vector2i = _put("busbar", 1, 2)
	_cable(a, bar)
	_cable(b, bar)
	for i in 4:
		_cable(bar, _put("arc_floodlight", 3, i))
	_go(40.0)
	check(_part(b).left_out != _part(a).left_out, "120 against 150 rpm: one stays off")
	var off: Vector2i = b if _part(b).left_out else a
	check(CircuitText.diagnose(sim.plant.current, off, s.buildings[off]).begins_with("OUT OF STEP"), CircuitText.diagnose(sim.plant.current, off, s.buildings[off]))
	s.buildings[engines[1]]["set"] = 3
	_go(40.0)
	check(not _part(a).left_out and not _part(b).left_out, "at one speed both give")
	print("  BENCH two alternators: %.0f W and %.0f W" % [_watts(a), _watts(b)])
	check(_watts(a) > 50.0 and _watts(b) > 50.0, "and share the load")
	_balanced("two alternators")


func test_a_long_line_at_3300_volts_loses_far_less() -> void:
	var losses: Array[float] = []
	for high in [false, true]:
		_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
		engines = []
		_pad(-8, -3, 12, 4)
		_pad(74, -3, 90, 4)
		var g: Vector2i = _mains("three_phase_alternator")
		var a: Vector2i = _put("distribution_pole", 5, 0)
		var b: Vector2i = _put("distribution_pole", 29, 0)
		var c: Vector2i = _put("distribution_pole", 53, 0)
		var d: Vector2i = _put("distribution_pole", 77, 0)
		for x: Array in [[a, b], [b, c], [c, d]]:
			_cable(x[0], x[1], "overhead_line")
		var m: Vector2i = _put("three_phase_motor", 84, 0)
		for i in 5:
			_put("load", 85 + i, 0)
		if high:
			var up: Vector2i = _put("step_up_transformer", 2, 0)
			var down: Vector2i = _put("step_down_transformer", 79, 0)
			_cable(g, up, "three_core_cable")
			_cable(up, a, "overhead_line", 1, 0)
			_cable(d, down, "overhead_line")
			_cable(down, m, "three_core_cable", 1, 0)
			_go(2.0)
			check(CircuitText.diagnose(sim.plant.current, up, s.buildings[up]).begins_with("NOT EARTHED"), "it wants an earth rod first")
			_put("grounding_rod", 2, 3)
			_put("grounding_rod", 79, 3)
		else:
			_cable(g, a, "three_core_cable")
			_cable(d, m, "three_core_cable")
		_go(40.0)
		var line: float = 0.0
		for w: CircuitNet.Wire in sim.plant.current._wires:
			if w.link != null and w.link["item"] == "overhead_line":
				line += 3.0 * pow(float(w.link["amps"]), 2.0) * w.ohm
		losses.append(line)
		print("  BENCH line of 71 m at %s V: %.2f W lost on it, motor %.0f W at %.0f rpm, %.0f V" % ["3300" if high else "400", line, _watts(m), sim.rpm_of(m), _part(m).volts])
		check(absf(sim.rpm_of(m)) > 125.0, "the motor at the far end runs")
		_balanced("line")
	check(losses[1] < losses[0] * 0.05, "seventy times less in theory: %.3f against %.3f W" % [losses[1], losses[0]])


func test_control_and_lighting_voltage() -> void:
	_pad(-8, -3, 12, 5)
	var g: Vector2i = _mains("three_phase_alternator")
	var t: Vector2i = _put("lighting_transformer", 2, 0)
	var u: Vector2i = _put("control_transformer", 4, 0)
	var lamp: Vector2i = _put("factory_lamp", 4, 2)
	var signal_: Vector2i = _put("signal_lamp", 6, 0)
	_cable(g, t, "reinforced_cable")
	_cable(t, u, "insulated_cable", 1, 0)
	_cable(t, lamp, "insulated_cable", 1, 0)
	_cable(u, signal_, "insulated_cable", 1, 0)
	_go(20.0)
	near(_part(lamp).volts, 230.0, 12.0, "lamp")
	near(_part(signal_).volts, 24.0, 1.5, "signal")
	_balanced("transformers")


func test_a_motor_generator_set_makes_direct_from_alternating_current() -> void:
	_pad(-8, -3, 16, 5)
	var g: Vector2i = _mains("alternator")
	var m: Vector2i = _put("induction_motor", 3, 0)
	var d: Vector2i = _put("small_dynamo", 4, 0)
	var lamp: Vector2i = _put("electric_lamp", 8, 0)
	_cable(g, m)
	_cable(d, lamp)
	_go(30.0)
	near(_part(lamp).volts, 48.0, 8.0, "48 V direct")
	check(not _part(lamp).zone.ac and _part(m).zone.ac, "two circuits joined only by a shaft")
	var c: Vector2i = _put("battery_charger", 3, 3)
	var bank: Vector2i = _full(_put("battery_bank", 6, 3), 0.1)
	_cable(g, c)
	_cable(c, bank, "reinforced_cable", 1, 0)
	var before: float = s.buildings[bank]["charge"]
	_go(20.0)
	check(float(s.buildings[bank]["charge"]) > before + 2000.0, "and the charger fills a bank: %.0f J more" % (float(s.buildings[bank]["charge"]) - before))
	_balanced("charger")


## A motor on the current of the alternator it turns: it has to run down.
func test_no_machine_feeds_itself() -> void:
	_pad(-8, -3, 16, 9)
	var e: Vector2i = _put("industrial_engine", -4, 0)
	engines.append(e)
	s.buildings[e]["set"] = 3
	var g: Vector2i = _put("dc_generator", 5, 0)
	var k: Vector2i = _put("industrial_clutch", -3, 0)
	for x in range(-2, 5):
		_put("steel_shaft", x, 0)
	var bar: Vector2i = _put("busbar", 5, 2)
	var m: Vector2i = _put("dc_motor", 0, 3)
	_put("steel_pulley", 1, 3)
	bm.remove(Vector2i(1, 0))
	_put("steel_pulley", 1, 0)
	bm.configure(Vector2i(1, 0), "link", Vector2i(1, 3))
	_cable(g, bar, "reinforced_cable")
	_cable(bar, m, "reinforced_cable")
	_go(30.0)
	check(absf(sim.rpm_of(g)) > 100.0 and _watts(m) > 1.0, "the engine brings all of it to speed: %.0f rpm" % sim.rpm_of(g))
	bm.configure(k, "on", false)
	bm.configure(e, "on", false)
	_run(120.0)
	near(sim.rpm_of(g), 0.0, 3.0, "without the engine it runs down")
	_balanced("loop")


func test_only_a_real_overload_is_called_one() -> void:
	_pad(-6, -2, 0, 1)
	var g: Vector2i = _mains("alternator")
	var motors: Array[Vector2i] = []
	for i in 4:
		var m: Vector2i = _put("induction_motor", 2 + i, -2)
		_cable(g if i == 0 else motors[i - 1], m, "reinforced_cable")
		motors.append(m)
	_go(12.0)
	var lamp: Vector2i = _put("arc_floodlight", 2, 2)
	_cable(g, lamp, "reinforced_cable")
	_go(2.0)
	var net: Dictionary = sim.plant.current.island(lamp)
	check(float(net["wanted"]) > float(net["cap"]) * 1.5 and float(net["given"]) < 0.5 * float(net["cap"]), "four motors turn freely: their plates say %.0f W, the alternator gives %.0f of %.0f W" % [net["wanted"], net["given"], net["cap"]])
	check(not sim.diagnose(lamp).begins_with("OVERLOAD"), "nothing is overloaded: %s" % sim.diagnose(lamp))
	var last: Vector2i = lamp
	for i in 5:
		var l: Vector2i = _put("arc_floodlight", 3 + i, 2)
		_cable(last, l, "reinforced_cable")
		last = l
	_go(4.0)
	check(sim.diagnose(last).begins_with("OVERLOAD"), "six floodlights are too much for it: %s" % sim.diagnose(last))
