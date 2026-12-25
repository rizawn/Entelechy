extends "res://tests/era3_case.gd"
## Electronics that work in the world: boards in housings, sensors, controllers, data cables, computers.


## An alternator on foundations, 230 V.
func _supply() -> Vector2i:
	_pad(-6, -2, 0, 1)
	return _mains("alternator")


func _battery(x: int, z: int) -> Vector2i:
	return _full(_put("battery_bank", x, z), 0.9)


func _run_of(c: Vector2i) -> Object:
	return sim.plant.boards.runs.get(c)


## A tank with so much water in it and a level sensor at its +X side.
func _tank(x: int, z: int, share: float) -> Array:
	var t: Vector2i = _put("water_tank", x, z)
	s.buildings[t]["water"] = PlantSim.capacity(s.buildings[t], "water") * share
	var f: Vector2i = _put("level_sensor", x + 1, z)
	for r in 4:
		if BuildingDB.dir_of(r + 2) == Vector2i(-1, 0):
			bm.configure(f, "rot", r)
	return [t, f]


func test_a_sensor_tells_a_controller_how_full_a_tank_is() -> void:
	var bat: Vector2i = _battery(0, 0)
	var k: Vector2i = _put("sensor_controller", 3, 0)
	var t: Array = _tank(3, 3, 0.5)
	_cable(bat, k)
	_cable(t[1], k, "sensor_cable", 0, 0)
	_go(1.0)
	var p: CircuitNet.Part = _part(k)
	near(absf(p.volts), 48.0, 6.0, "the battery feeds it")
	near(_part(t[1]).va, 5.0, 0.15, "half full is 5 V: %s" % ElSensors.text(sim.plant, t[1], s.buildings[t[1]]))
	near(p.posts[0].volts, 5.0, 0.15, "the same at post 1")
	var r: ElBrain = _run_of(k)
	near(r.cpu.m[Processor.IN + 2], 127.0, 5.0, "its program reads it")
	near(ElSensors.from_byte(int(r.cpu.m[Processor.IN + 2]), 100.0), 50.0, 3.0, "and knows what it means")
	s.buildings[t[0]]["water"] = 0.0
	_go(0.5)
	near(p.posts[0].volts, 1.0, 0.1, "empty is 1 V")
	bm.configure(t[1], "tripped", true)
	_go(0.5)
	near(p.posts[0].volts, 0.0, 0.1, "a broken one gives nothing")
	eq(ElSensors.from_byte(int(r.cpu.m[Processor.IN + 2]), 100.0), -1.0, "and that is told apart from empty")
	_balanced("sensor and controller")


func test_a_controller_keeps_a_tank_between_two_limits() -> void:
	var bat: Vector2i = _battery(0, 0)
	var k: Vector2i = _put("motor_controller", 3, 0)
	var t: Array = _tank(3, 3, 0.1)
	var lamp: Vector2i = _put("electric_lamp", 6, 0)
	_cable(bat, k)
	_cable(t[1], k, "sensor_cable", 0, 0)
	_cable(bat, lamp, "control_wire", 1, 1)
	var ways: Array = EraThree.ways_of("motor_controller", 1)
	var k1: int = ways.find_custom(func(w: Array) -> bool: return w[0] == "K1")
	check(k1 >= 0, "a wire finds K1: %s" % str(ways))
	_cable(bat, k, "control_wire", 0, k1)
	_cable(k, lamp, "control_wire", k1 + 1, 0)
	_go(2.5)
	eq(s.buildings[k].get("rel", 0), 1, "a tank that is nearly empty: the contact closes")
	check(_watts(lamp) > 5.0, "and the lamp burns, %.1f W" % _watts(lamp))
	for x: Array in [[0.5, 1, "half full: it goes on"], [0.95, 0, "full: it stops"], [0.5, 0, "half full: it waits"], [0.2, 1, "low: it starts again"]]:
		s.buildings[t[0]]["water"] = PlantSim.capacity(s.buildings[t[0]], "water") * float(x[0])
		_go(1.5)
		eq(s.buildings[k].get("rel", 0), x[1], x[2])
	check(int(s.stats.get("controller_switched", 0)) >= 3, "every change is counted")
	bm.configure(t[1], "tripped", true)
	_go(1.5)
	eq(s.buildings[k].get("rel", 0), 0, "a broken sensor stops the pump")
	_balanced("pump controller")


func test_a_breadboard_works_in_a_housing_and_reaches_its_posts() -> void:
	var bat: Vector2i = _battery(0, 0)
	var h: Vector2i = _put("electronics_housing", 3, 0)
	bm.configure(h, "bread", ElExamples.lay("led"))
	_cable(bat, h)
	_go(1.0)
	var r: ElHouse = _run_of(h)
	check(r != null, "it runs")
	near(r.c.seen[1]["a"], 0.017, 0.004, "the lamp on the board burns: %s" % str(r.c.seen))
	check(_part(h).watts > 0.8 and _part(h).watts < 3.0, "the housing takes what its board needs, %.2f W" % _part(h).watts)
	_balanced("breadboard")
	# a transistor stage with its input at post 1, its output at post 2
	bm.configure(h, "bread", ElExamples.lay("not_gate"))
	var t: Array = _tank(3, 3, 1.0)
	_cable(t[1], h, "sensor_cable", 0, 0)
	_go(1.0)
	r = _run_of(h)
	check(r.screw(2) > 7.5, "the sensor lifts screw 1: %.2f V" % r.screw(2))
	check(r.screw(3) < 0.5, "and screw 2 goes down: %.2f V" % r.screw(3))
	near(_part(h).posts[0].volts, r.screw(2), 0.05, "both sides agree about the volts")
	near(_part(h).posts[0].amps, -r.c.tie_seen[r._tie_of[0]]["a"], 2.0e-4, "and about the current")
	s.buildings[t[0]]["water"] = 0.0
	_go(1.0)
	check(r.screw(3) > 0.2, "with less at 1 it opens: %.2f V" % r.screw(3))
	_balanced("breadboard with a sensor")


## Nothing changes on this board, so it is not worked out anew ten times a second. It pays for its current all the same,
## warmth still reaches it, and what is asked too much of still burns.
func test_a_quiet_board_is_no_free_lamp() -> void:
	var bat: Vector2i = _battery(0, 0)
	var h: Vector2i = _put("electronics_housing", 3, 0)
	bm.configure(h, "bread", ElExamples.build([["power_resistor", 6, "+ -"], ["thermistor", 0, "+ 1"], ["precision_resistor", 11, "1 -"]], "breadboard"))
	_cable(bat, h)
	_go(4.0)
	var r: ElHouse = _run_of(h)
	check(r._still >= 5, "it rests")
	near(_part(h).watts, 2.0, 0.1, "and still takes one watt for a hundred ohms and one for itself, %.2f W" % _part(h).watts)
	_balanced("a board at rest")
	var cold: float = r.screw(2)
	_pad(2, 1, 5, 4)
	var f: Vector2i = _put("resistance_furnace", 3, 2)
	s.buildings[f]["heat"] = 200000.0 * PlantSim.size_of(s.buildings[f])
	_go(1.0)
	r = _run_of(h)
	check(sim.plant.boards.warmth(h) > 40.0, "it gets warm beside the furnace: %.0f" % sim.plant.boards.warmth(h))
	check(r.screw(2) > cold + 0.5, "the thermistor feels it: %.2f V, %.2f before" % [r.screw(2), cold])
	bm.remove(f)
	bm.configure(bat, "links", [])
	_go(5.0)
	check(r.fed(), "without its cable it lives on what is stored in the housing")
	_go(20.0)
	check(not r.fed(), "but not for ever: %.2f J left" % float(s.buildings[h].get("heat", 0.0)))
	bm.configure(h, "bread", ElExamples.build([["carbon_resistor", 5, "+ -"]], "breadboard"))
	_cable(bat, h)
	_go(16.0)
	check((_run_of(h) as ElHouse).c.parts[0].get("burnt", false), "a fifth too much heat burns it slowly: %s" % str((_run_of(h) as ElHouse).c.parts))


func test_a_made_board_switches_a_relay_contact() -> void:
	var d: Dictionary = Pcb.from_bread(ElExamples.build([["toggle_switch", 0, "+ a"], ["relay_board", 0, "a - +"], ["carbon_resistor", 13, "a -"]], "breadboard"))
	check(d.has("parts"), "a board out of it: %s" % str(d).left(80))
	check(Pcb.make_all(d), "it is laid out")
	var id: String = Designs.add(s, {"kind": "board", "name": "Relay", "pcb": d, "ok": true})
	check(id != "", "in the library")
	var item: String = "board_" + id
	var bat: Vector2i = _battery(0, 0)
	var h: Vector2i = _put("electronics_housing", 3, 0)
	s.buildings[h]["live"] = ElIo.live_parts(item)
	bm.configure(h, "made", item)
	var lamp: Vector2i = _put("electric_lamp", 6, 0)
	_cable(bat, h)
	_cable(bat, lamp, "control_wire", 1, 1)
	var ways: Array = EraThree.ways_of("electronics_housing", 1)
	var k1: int = ways.find_custom(func(w: Array) -> bool: return w[0] == "K1")
	_cable(bat, h, "control_wire", 0, k1)
	_cable(h, lamp, "control_wire", k1 + 1, 0)
	_go(1.0)
	check(_watts(lamp) < 0.1, "nothing yet")
	for p: Dictionary in s.buildings[h]["live"]:
		if p["k"] == "toggle_switch":
			p["on"] = true
	(_run_of(h) as ElHouse).wake()
	_go(1.0)
	eq(s.buildings[h].get("rel", 0), 1, "the module pulled in: %s" % str((_run_of(h) as ElHouse).c.parts))
	check(_watts(lamp) > 5.0, "the lamp burns over K1")
	check(not (Designs.of(item)["pcb"]["parts"] as Array).any(func(p: Dictionary) -> bool: return p.get("on", false)), "the design in the library is not touched")
	_reload()
	_go(0.5)
	check(_watts(lamp) > 5.0, "after loading too")
	_balanced("made board")


func test_a_motor_drive_follows_a_signal() -> void:
	var g: Vector2i = _supply()
	var v: Vector2i = _put("motor_drive", 3, 0)
	var m: Vector2i = _put("traction_motor", 6, 0) if BuildingDB.INFO.has("traction_motor") else _put("industrial_motor", 6, 0)
	_cable(g, v)
	_cable(v, m, "insulated_cable", 1, 0)
	var bat: Vector2i = _battery(0, 4)
	var h: Vector2i = _put("electronics_housing", 3, 4)
	bm.configure(h, "bread", ElExamples.build([["potentiometer", 3, "+ 1 -"]], "breadboard_small"))
	_cable(bat, h)
	var ways: Array = EraThree.ways_of("electronics_housing", 2)
	var one: int = ways.find_custom(func(w: Array) -> bool: return String(w[0]).begins_with("1 "))
	check(one >= 0, "a cable finds post 1: %s" % str(ways))
	_cable(h, v, "insulated_cable", one, 2)
	_go(7.0)
	var some: float = absf(float(s.buildings[v].get("duty", 0.0)))
	check(some > 0.05, "the drive follows screw 1, %.2f of full" % some)
	near(some, (_run_of(h) as ElHouse).screw(2) / 10.0, 0.05, "as much as the signal says")
	check(absf(sim.rpm_of(m)) > 5.0, "the motor turns, %.0f rpm" % sim.rpm_of(m))
	_balanced("motor drive")


func test_measurements_travel_over_data_cables() -> void:
	var g: Vector2i = _supply()
	var bat: Vector2i = _battery(0, 4)
	var k: Vector2i = _put("sensor_controller", 3, 4)
	var t: Array = _tank(3, 7, 0.75)
	var w: Vector2i = _put("monitoring_station", 4, 0)
	_cable(bat, k)
	_cable(t[1], k, "sensor_cable", 0, 0)
	_cable(g, w)
	_link(k, w, "data_cable")
	_go(7.0)
	var st: ElStation = _run_of(w)
	check(st.on, "the station has current")
	var from: int = s.buildings[k]["node"]
	check(from != int(s.buildings[w]["node"]), "each has an address of its own")
	var line: String = "%d.1" % from
	near(ElSensors.from_byte(st.now.get(line, 0), 100.0), 75.0, 2.0, "the level arrives: %s" % str(st.now))
	eq(st.now.size(), 4, "four measurements")
	check(int(s.stats.get("bytes_sent", 0)) >= 10, "counted")
	bm.configure(w, "watch", {line: {"name": "Tank", "what": "level", "end": 100.0}})
	check(st.read(line).contains("%"), "with a scale it reads: %s" % st.read(line))
	_go(3.0)
	check((s.buildings[w].get("log", {}).get(line, []) as Array).size() >= 3, "and it is written down")
	s.buildings[k]["links"] = [] # cut
	bm.buildings_changed.emit()
	_go(11.0)
	check(st.read(line).begins_with("silent"), "a cut cable shows: %s" % st.read(line))


func test_a_computer_boots_from_its_chips() -> void:
	var g: Vector2i = _supply()
	var c: Vector2i = _put("computer", 3, 0)
	_cable(g, c)
	_go(1.5)
	var r: ElComputer = _run_of(c)
	check(not r.on and ElComputer.missing(s.buildings[c]).contains("NO PROCESSOR"), "nothing in it: nothing happens")
	bm.configure(c, "slots", {"processor_chip": 1, "rom_chip": 1})
	_go(0.5)
	check(ElComputer.missing(s.buildings[c]).contains("NO DATA MEMORY"), "it says what is missing")
	bm.configure(c, "slots", {"processor_chip": 1, "rom_chip": 1, "ram_chip": 1})
	_go(0.5)
	check(r.on, "it is on")
	eq(int(r.cpu.of("rom_size")), 1024, "one program chip")
	eq((r.load_text(ProgramBook.ALL["add"]["text"])["errors"] as Array).size(), 0, "the program is right")
	_go(1.0)
	eq(r.screen, "027+015=042", "it computes")
	eq(r.cpu.byte_at(0x800), 42, "the sum lies in memory")
	check(int(s.stats.get("signs_written", 0)) >= 10, "counted")
	_reload()
	_go(0.3)
	r = _run_of(c)
	eq(r.screen, "027+015=042", "the screen is still there after loading")
	eq(r.cpu.byte_at(0x800), 42, "and the memory")
	engines.clear()
	s.buildings[g]["links"] = []
	bm.buildings_changed.emit()
	_go(2.0)
	check(not r.on, "without current it goes out")
	eq(r.cpu.byte_at(0x800), 0, "and forgets")
	eq(r.cpu.program().size(), 1024, "but its program stays")


func test_every_program_in_the_book_is_right() -> void:
	for id: String in ProgramBook.ALL:
		var whose: bool = ProgramBook.ALL[id]["for"] == "controller"
		var made: Dictionary = Assembler.build(ProgramBook.ALL[id]["text"], 1024)
		eq(made["errors"], [], "%s has no fault" % id)
		var cpu: Processor = Processor.new(1024, 128 if whose else 512)
		cpu.burn(made["bytes"])
		cpu.reset()
		for k in 4:
			cpu.put_in(2 + k, 100)
		for _i in 50:
			cpu.run(ControllerBook.HZ, 0.1, _i == 10)
		check(cpu.stopped() < 2, "%s runs for 5 s without a fault: %s" % [id, Processor.STOPS[cpu.stopped()]])


func test_electronics_survive_a_save() -> void:
	var bat: Vector2i = _battery(0, 0)
	var h: Vector2i = _put("electronics_housing", 3, 0)
	bm.configure(h, "bread", ElExamples.lay("register"))
	_cable(bat, h)
	var k: Vector2i = _put("industrial_controller", 3, 4)
	_cable(bat, k)
	_link(h, k, "data_cable")
	_go(2.0)
	bm.configure(k, "tag", "Hall 1")
	var before: ElHouse = _run_of(h)
	var pc: float = (_run_of(k) as ElBrain).cpu.of("cycles")
	var node: int = s.buildings[k]["node"]
	var state: PackedFloat64Array = before.c.state
	_reload()
	_run(0.1)
	eq(s.buildings[h]["bread"]["parts"].size(), 1, "the board")
	eq(s.buildings[k]["node"], node, "the address")
	eq(s.buildings[k]["tag"], "Hall 1", "the name")
	var after: ElHouse = _run_of(h)
	eq(after.c.state.size(), state.size(), "what the chips remember")
	check((_run_of(k) as ElBrain).cpu.of("cycles") >= pc, "the controller goes on where it was")
	_go(1.0)
	check(after.fed(), "and it works on")


func test_a_file_cannot_smuggle_electronics() -> void:
	for bad: Array in [["workbench", {"bread": {}}], ["computer", {"slots": {"processor_chip": 9}}], ["computer", {"slots": {"gold": 1}}], ["electronics_housing", {"made": "board_none", "live": []}],
			["electronics_workbench", {"tools": ["gold"]}], ["sensor_controller", {"node": 900}], ["electronics_housing", {"bread": {"board": "x"}}]]:
		check(ElIo.read(bad[1], {"kind": bad[0], "rot": 0}) != "", "%s with %s is refused" % bad)
	var b: Dictionary = {"kind": "computer", "rot": 0}
	eq(ElIo.read({"cpu": {"rom": "x", "a": INF, "pc": -5}, "text": "A".repeat(99999), "screen": "x".repeat(99999)}, b), "", "nonsense in a computer is dropped")
	check(not b.has("text") and String(b["screen"]).length() < 800, "and kept short")


func test_the_bench_feeds_only_what_it_has_instruments_for() -> void:
	var g: Vector2i = _supply()
	var w: Vector2i = _put("electronics_workbench", 3, 0)
	_cable(g, w)
	bm.configure(w, "bread", ElExamples.lay("led"))
	bm.configure(w, "lab", ElHouse.LAB.merged({"on": true, "volts": 9.0}, true))
	_go(1.5)
	var r: ElHouse = _run_of(w)
	check(absf(r.screw(0)) < 0.1, "no supply on the bench: nothing")
	bm.configure(w, "tools", ["lab_supply"])
	_go(1.0)
	near(r.screw(0), 9.0, 0.2, "with a laboratory supply 9 V stand at plus")
	near(r.c.seen[1]["a"], 0.015, 0.004, "and the lamp burns")
	_balanced("bench")


func test_light_and_warmth_reach_a_sensor() -> void:
	var a: Vector2i = _put("light_sensor", 0, 0)
	near(sim.plant.boards.light(a), 1.0, 0.01, "day outside")
	bm.add_part("roof", Vector2i(0, 0), 0, 0, 3.0)
	bm.buildings_changed.emit()
	_run(0.1)
	near(sim.plant.boards.light(a), ElSensors.SHADE, 0.01, "dusk under a roof")
