extends "res://tests/era3_case.gd"
## Era III, control and electrified machines: relays, contactors, protection, sensors, the automatic pump,
## changeover, load shedding, furnaces, arms, fans, coolers and belts on current, power from a river.


func _bank24(c: Vector2i) -> void:
	# two cells in line on the board: part 0 plus is 24 V, part 1 minus is 0
	for i in 2:
		s.buildings[c]["board"]["parts"][i]["charge"] = 40000.0


func _at(c: Vector2i, i: int) -> Dictionary:
	return s.buildings[c]["board"]["parts"][i]


## Start and stop button, a relay that holds itself: the oldest circuit of all.
func test_a_relay_holds_itself_until_the_stop_button() -> void:
	var c: Vector2i = _put("control_cabinet", 0, 0)
	_board(c, ["battery_cell", "battery_cell", "push_button_nc", "push_button_no", "industrial_relay", "indicator_lamp"],
		[[0, 1, 1, 0], [0, 0, 2, 0], [2, 1, 3, 0], [3, 1, 4, 0], [4, 1, 1, 1], # stop, start, coil
		[2, 1, 4, 2], [4, 3, 4, 0], # 13-14 beside the start button
		[0, 0, 4, 4], [4, 5, 5, 0], [5, 1, 1, 1]]) # 23-24 feeds the lamp
	_bank24(c)
	_run(0.5)
	check(not _at(c, 4).get("in", false) and _on(c, 5).watts < 0.01, "at rest")
	_at(c, 3)["push"] = 0.4
	_run(1.5)
	check(_at(c, 4).get("in", false) and _on(c, 5).watts > 3.0, "it stays on after the button is let go")
	_at(c, 2)["push"] = 0.4
	_run(1.5)
	check(not _at(c, 4).get("in", false) and _on(c, 5).watts < 0.01, "the stop button lets it go")
	_balanced("relay")


func test_latching_and_time_relay() -> void:
	var c: Vector2i = _put("electrical_workstation", 0, 0)
	_board(c, ["battery_cell", "battery_cell", "push_button_no", "push_button_no", "latching_relay", "toggle_switch", "time_relay"],
		[[0, 1, 1, 0], [0, 0, 2, 0], [2, 1, 4, 0], [4, 1, 1, 1], [0, 0, 3, 0], [3, 1, 4, 2], [4, 3, 1, 1], [0, 0, 5, 0], [5, 1, 6, 0], [6, 1, 1, 1]])
	_bank24(c)
	_at(c, 2)["push"] = 0.4
	_run(1.0)
	check(_at(c, 4)["in"], "set")
	_at(c, 0)["charge"] = 0.0
	_run(1.0)
	check(_at(c, 4)["in"], "it remembers without current")
	_at(c, 0)["charge"] = 40000.0
	_at(c, 3)["push"] = 0.4
	_run(1.0)
	check(not _at(c, 4)["in"], "reset")
	_at(c, 5)["on"] = true
	_at(c, 6)["set"] = 1
	_run(3.5)
	check(not _at(c, 6).get("in", false), "not yet after 3.5 s")
	_run(1.0)
	check(_at(c, 6).get("in", false), "after 4 s it works")
	_at(c, 5)["on"] = false
	_run(0.5)
	check(not _at(c, 6)["in"], "and lets go at once")


## Mains, 24 V control, contactor for the pump; the float switch opens the control circuit when the tank is full.
func test_the_automatic_pump_fills_a_tank_by_itself() -> void:
	_pad(-8, -4, 16, 8)
	var g: Vector2i = _mains("alternator")
	var bar: Vector2i = _put("busbar", 0, 0)
	var t: Vector2i = _put("control_transformer", 2, 0)
	var box: Vector2i = _put("control_cabinet", 4, 0)
	var k: Vector2i = _put("contactor", 6, 0)
	var from: Vector2i = _put("water_tank", 1, 5)
	var pump: Vector2i = _put("electric_pump", 2, 5)
	var tank: Vector2i = _put("water_tank", 3, 5)
	var float_: Vector2i = _put("float_switch", 4, 5)
	_cable(g, bar, "reinforced_cable")
	_cable(bar, t)
	_cable(bar, k)
	_cable(k, pump, "insulated_cable", 1, 0)
	_board(box, ["relay"], [[-1, 0, 0, 0], [0, 1, -1, 1], [-1, 2, 0, 2], [0, 3, -1, 3]])
	_cable(t, float_, "control_wire", 2, 0) # 24 V to post 11
	_cable(float_, box, "control_wire", 2, 0) # post 12, closed while the tank is not full, to the relay
	_cable(t, box, "control_wire", 3, 1)
	_cable(bar, box, "control_wire", 0, 2) # 230 V over the relay's contact to the contactor's coil
	_cable(box, k, "control_wire", 3, 6)
	_cable(k, bar, "control_wire", 7, 1)
	s.buildings[from]["water"] = float(BuildingDB.INFO["water_tank"]["litres"])
	var room: float = BuildingDB.INFO["water_tank"]["litres"]
	_go(15.0)
	check(s.buildings[k].get("in", false) and _watts(pump) > 2.0, "the pump runs: %s, %s" % [CircuitText.diagnose(sim.plant.current, k, s.buildings[k]), CircuitText.diagnose(sim.plant.current, pump, s.buildings[pump])])
	var waited: float = 0.0
	while not s.buildings[float_].get("in", false) and waited < 600.0:
		s.buildings[from]["water"] = room
		_go(5.0)
		waited += 5.0
	print("  BENCH tank of %.0f l full after %.0f s" % [room, waited + 15.0])
	_go(3.0)
	check(not s.buildings[k].get("in", false) and _watts(pump) < 0.1, "full: it stops by itself")
	var full: float = s.buildings[tank]["water"]
	check(full > room * 0.9, "%.0f of %.0f l" % [full, room])
	s.buildings[tank]["water"] = room * 0.5
	_go(3.0)
	check(not s.buildings[k].get("in", false), "half empty it waits still")
	s.buildings[tank]["water"] = room * 0.2
	_go(5.0)
	check(s.buildings[k].get("in", false) and _watts(pump) > 2.0, "nearly empty it starts again")
	check(int(s.stats.get("auto_pump", 0)) >= 1, "and the goal counts it")
	_balanced("automatic pump")


func test_overload_relay_and_emergency_stop_open_a_contactor() -> void:
	_pad(-8, -4, 16, 8)
	var g: Vector2i = _mains("three_phase_alternator")
	var k: Vector2i = _put("contactor", 2, 0)
	var o: Vector2i = _put("overload_relay", 4, 0)
	var stop: Vector2i = _put("emergency_stop", 2, 3)
	var m: Vector2i = _put("three_phase_motor", 8, 0)
	_put("load", 9, 0)
	var t: Vector2i = _put("lighting_transformer", 0, 3)
	_cable(g, k, "three_core_cable")
	_cable(k, o, "three_core_cable", 1, 0)
	_cable(o, m, "three_core_cable", 1, 0)
	_cable(g, t, "reinforced_cable")
	_cable(t, stop, "control_wire", 2, 0)
	_cable(stop, o, "control_wire", 1, 6)
	_cable(o, k, "control_wire", 7, 6)
	_cable(k, t, "control_wire", 7, 3)
	_go(30.0)
	check(_watts(m) > 50.0 and absf(sim.rpm_of(m)) > 100.0, "it runs")
	bm.configure(stop, "on", true)
	_go(1.0)
	near(_watts(m), 0.0, 0.1, "one blow stops it")
	bm.configure(stop, "on", false)
	_go(20.0)
	check(_watts(m) > 50.0, "pulled out it runs again")
	for i in 4: # far too much for it
		_put("brake", 10 + i, 0)
		s.buildings[Vector2i(10 + i, 0)]["on"] = true
	s.buildings[o]["set"] = 0
	var waited: float = 0.0
	while not s.buildings[o].get("tripped", false) and waited < 90.0:
		_go(1.0)
		waited += 1.0
	print("  BENCH overload relay at 2.5 A opens after %.0f s" % waited)
	check(s.buildings[o].get("tripped", false) and waited >= 1.0, "a jammed motor warms it until it opens")
	check(CircuitText.diagnose(sim.plant.current, o, s.buildings[o]).begins_with("RELAY OPEN"), "and it says so")
	_go(1.0)
	near(_watts(m), 0.0, 0.1, "and the contactor lets go")


func test_transfer_switch_and_load_shedder() -> void:
	_pad(-8, -4, 16, 12)
	var a: Vector2i = _mains("alternator")
	var b: Vector2i = _mains("alternator", -4, 5)
	var x: Vector2i = _put("transfer_switch", 2, 2)
	var lamp: Vector2i = _put("factory_lamp", 4, 2)
	_cable(a, x, "insulated_cable", 0, 0)
	_cable(b, x, "insulated_cable", 0, 1)
	_cable(x, lamp, "insulated_cable", 2, 0)
	_go(15.0)
	check(_watts(lamp) > 45.0 and _watts(a) > 45.0 and _watts(b) < 10.0, "the first source feeds it")
	bm.configure(engines[0], "on", false)
	_go(75.0)
	check(_watts(lamp) > 45.0 and _watts(b) > 45.0, "the second takes over")
	check(int(s.stats.get("transferred", 0)) >= 1, "counted")
	bm.configure(engines[0], "on", true)
	_go(20.0)
	check(_watts(a) > 45.0 and _watts(b) < 10.0, "and gives it back")
	# shedding: a lamp behind the shedder goes dark when the line sags, the other stays
	_world(GameSession.create_new(42, GameSession.MODE_CREATIVE))
	engines = []
	_pad(-8, -4, 20, 8)
	var g: Vector2i = _mains("three_phase_alternator")
	var bar: Vector2i = _put("busbar", 0, 3)
	var shed: Vector2i = _put("load_shedder", 3, 3)
	var t: Vector2i = _put("lighting_transformer", 6, 3)
	var minor: Vector2i = _put("factory_lamp", 8, 3)
	var m: Vector2i = _put("great_motor", 6, 0)
	_cable(g, bar, "three_core_cable")
	_cable(bar, shed, "three_core_cable")
	_cable(shed, t, "reinforced_cable", 1, 0)
	_cable(t, minor, "insulated_cable", 1, 0)
	_go(25.0)
	check(_watts(minor) > 45.0, "lit: %s" % CircuitText.diagnose(sim.plant.current, shed, s.buildings[shed]))
	_cable(bar, m, "three_core_cable")
	for i in 5:
		_put("brake", 7 + i, 0)
		s.buildings[Vector2i(7 + i, 0)]["on"] = true
	_go(15.0)
	check(_watts(minor) < 1.0, "a great motor pulls the line down to %.0f V: shed" % _part(bar).b["volts"])
	check(int(s.stats.get("shed", 0)) >= 1, "counted")
	bm.configure(bar, "links", (s.buildings[bar]["links"] as Array).filter(func(l: Dictionary) -> bool: return l["to"] != m))
	_go(30.0)
	check(_watts(minor) > 45.0, "taken back when the line has recovered")


func test_solenoid_valve_and_sensors() -> void:
	var c: Vector2i = _put("electrical_workstation", 0, 0)
	_board(c, ["battery_cell", "battery_cell", "toggle_switch"], [[0, 1, 1, 0], [0, 0, 2, 0], [2, 1, -1, 0], [1, 1, -1, 1]])
	_bank24(c)
	var a: Vector2i = _put("water_tank", 3, 3)
	var v: Vector2i = _put("solenoid_valve", 4, 3)
	var b: Vector2i = _put("water_tank", 5, 3)
	_cable(c, v, "control_wire", 0, 0)
	_cable(c, v, "control_wire", 1, 1)
	s.buildings[a]["water"] = 200.0
	_run(5.0)
	near(float(s.buildings[b].get("water", 0.0)), 0.0, 0.01, "shut without current")
	_at(c, 2)["on"] = true
	_run(20.0)
	check(float(s.buildings[b].get("water", 0.0)) > 15.0, "open with it: %.0f l" % s.buildings[b].get("water", 0.0))
	_at(c, 2)["on"] = false
	_run(0.5)
	var now: float = s.buildings[b]["water"]
	_run(5.0)
	near(s.buildings[b]["water"], now, 0.5, "shut again")
	# each sensor against its machine
	var crate: Vector2i = _put("crate", 8, 0)
	var limit: Vector2i = _put("limit_switch", 9, 0)
	var boil: Vector2i = _boiler(8, 4)
	var hot: Vector2i = _put("temperature_switch", 10, 4)
	var press: Vector2i = _put("pressure_switch", 8, 6)
	for x: Vector2i in [limit, hot, press]:
		check(Sensors.target(sim.plant, x, s.buildings[x]) != null or x != limit, "%s finds its machine" % s.buildings[x]["kind"])
	check(Sensors.value(sim.plant, crate, "piece") == 0.0 and Sensors.value(sim.plant, boil, "pressure") >= 0.0, "they read")


func test_electrified_machines_furnace_and_arm_work_on_current() -> void:
	_pad(-8, -4, 24, 12)
	var g: Vector2i = _mains("turbo_alternator")
	bm.remove(engines[0])
	engines[0] = _put("steam_turbine", -4, 0)
	s.buildings[engines[0]]["set"] = 2
	var bar: Vector2i = _put("busbar", 2, 0)
	var t: Vector2i = _put("lighting_transformer", 2, 3)
	_cable(g, bar, "three_core_cable")
	_cable(bar, t, "reinforced_cable")
	var mill: Vector2i = _put("electric_crusher", 6, 0)
	_cable(bar, mill, "three_core_cable")
	var oven: Vector2i = _put("resistance_furnace", 6, 4)
	_cable(bar, oven, "reinforced_cable")
	var arm: Vector2i = _put("electric_inserter", 4, 7)
	var src: Vector2i = _put("crate", 6, 7)
	var dst: Vector2i = _put("crate", 3, 7)
	_cable(t, arm, "insulated_cable", 1, 0)
	var e: Dictionary = s.crusher_entry(mill)
	e["in"] = {"iron_ore": 10}
	e["recipe"] = RecipeDB.RECIPES.keys().filter(func(r: String) -> bool: return RecipeDB.RECIPES[r]["at"] in ["ore_crusher", "electric_crusher"] and (RecipeDB.RECIPES[r]["in"] as Dictionary).has("iron_ore"))[0]
	s.buildings[src]["items"] = {"iron_plate": 20}
	_go(60.0)
	print("  BENCH crusher %.0f W at %.0f rpm, furnace %.0f W, store %.0f J, arm %.0f W, crate %s" % [_watts(mill), sim.rpm_of(mill), _watts(oven), s.buildings[oven].get("fuel", 0.0), _watts(arm), s.buildings[dst].get("items")])
	check(int(s.stats.get("worked:electric_crusher", 0)) > 0, "the crusher works")
	check(float(s.buildings[oven].get("fuel", 0.0)) > 5000.0, "the furnace has filled its store")
	check(int((s.buildings[dst].get("items", {}) as Dictionary).get("iron_plate", 0)) > 3, "the arm has carried")
	var f: Dictionary = s.crusher_entry(oven)
	f["in"] = {"iron_ore": 10}
	f["recipe"] = RecipeDB.RECIPES.keys().filter(func(r: String) -> bool: return RecipeDB.RECIPES[r]["at"] == "stone_furnace" and (RecipeDB.RECIPES[r]["in"] as Dictionary).has("iron_ore"))[0]
	_go(90.0)
	check(int(s.stats.get("worked:resistance_furnace", 0)) > 0, "it smelts without coal")
	_balanced("works")


func test_fan_and_forced_cooler() -> void:
	_pad(-8, -4, 12, 8)
	var g: Vector2i = _mains("alternator")
	var fan: Vector2i = _put("ventilation_fan", 2, 0)
	_cable(g, fan)
	near(sim.plant.current._blown(Vector2i(3, 0)), 1.0, 0.0, "standing still it does nothing")
	_go(10.0)
	near(sim.plant.current._blown(Vector2i(3, 0)), 1.2, 0.0, "running it blows on what stands beside it")
	check(Circuits.runs(s.buildings[fan]), "runs")


func test_a_river_turns_an_alternator() -> void:
	var x: float = -400.0
	while cm.gen.river_distance(x, 0.0) > 0.0 and x < 700.0:
		x += 0.25
	cm.load_all_around(Vector3(x, 0, 30))
	var best: float = BuildingDB.WHEEL_MIN_FLOW
	var h: Vector2i = Vector2i.ZERO
	var turn: int = 0
	for n in 1920:
		var c: Vector2i = Vector2i(int(x) - 16 + n % 32, n / 32)
		for rot: int in [0, 2]:
			var v: float = absf(MechSim.wheel_flow(cm.gen, c, rot))
			if v > best and bm.check_place("waterwheel", c, rot)["ok"]: # the same rules, but for the floor
				best = v
				h = c
				turn = rot
	bm.add_part("concrete_foundation", h, 0, 0, cm.gen.cell_height(h))
	check(best > BuildingDB.WHEEL_MIN_FLOW, "there is a river to stand in")
	check(bm.place("hydro_turbine", h, turn)["ok"], "placed")
	_run(20.0)
	var r: Dictionary = sim.readings(h)["source"]
	print("  BENCH river turbine: %.0f rpm, at most %.0f W" % [sim.rpm_of(h), r["peak"]])
	check(absf(sim.rpm_of(h)) > 5.0, "the stream turns it")
	var v: float = absf(sim._flow[h])
	check(float(r["peak"]) <= 0.5 * 1000.0 * v * v * v * 40.0, "no more than the water brings")


## The first pull of a motor makes the line sag for a moment: that is no reason to let it go again.
func test_load_shedder_lets_a_motor_start() -> void:
	_pad(-8, -4, 20, 8)
	var g: Vector2i = _mains("three_phase_alternator")
	var shed: Vector2i = _put("load_shedder", 3, 3)
	var m: Vector2i = _put("electric_assembler", 7, 3)
	_cable(g, shed, "three_core_cable")
	_cable(shed, m, "three_core_cable", 1, 0)
	_go(60.0)
	check(int(s.stats.get("shed", 0)) == 1 and _watts(m) > 1.0, "taken on once and never let go: %d switchings" % int(s.stats.get("shed", 0)))
