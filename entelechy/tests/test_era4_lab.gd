extends "res://tests/era3_case.gd"
## The QA laboratory of Era IV: a creative world with one hall for each field, built once and kept beside the
## other QA worlds. Later versions have to open it and find everything at work. Delete the file to build it anew.
##   rows from the power station on: semiconductors, benches, circuit boards, chips, computers, water under control

const FIXTURE: String = "res://../docs/qa/fixture/qa_lab_060.json"

var bars: Array[Vector2i] = []


func _run_of(c: Vector2i) -> Object:
	return sim.plant.boards.runs.get(c)


func _way(kind: String, name_: String, core: int = 1) -> int:
	return EraThree.ways_of(kind, core).find_custom(func(w: Array) -> bool: return String(w[0]).begins_with(name_))


## A station set to a recipe with goods for a long time.
func _busy(kind: String, x: int, z: int, recipe: String) -> Vector2i:
	var c: Vector2i = _put(kind, x, z)
	Processing.set_recipe(s, c, recipe)
	var in_: Dictionary = {}
	for id: String in RecipeDB.RECIPES[recipe]["in"]:
		in_[id] = 20
	s.crusher_entry(c)["in"] = in_
	if PlantSim.capacity(s.buildings[c], "water") > 0.0:
		s.buildings[c]["water"] = PlantSim.capacity(s.buildings[c], "water")
	return c


func _build() -> void:
	_pad(-6, -14, 22, 40)
	var high: Vector2i = _power(0, "three_phase_alternator", "industrial_engine")
	var second: Vector2i = _power(-5, "turbo_alternator", "steam_turbine")
	var heavy: Vector2i = _power(-10, "turbo_alternator", "steam_turbine")
	var mid: Vector2i = _put("busbar", 13, -4)
	_cable(second, mid, "reinforced_cable")
	var poles: Array = [_put("distribution_pole", 15, -1), _put("distribution_pole", 17, 20)]
	_cable(high, poles[0], "reinforced_cable")
	_cable(poles[0], poles[1], "overhead_line")
	var last: Vector2i = mid
	bars.clear()
	for i in 6: # a transformer and a busbar for each hall; three halls hang on one power station, three on the other
		var t: Vector2i = _put("lighting_transformer", 13, 5 + i * 6)
		var bar: Vector2i = _put("busbar", 10, 5 + i * 6)
		var up: Vector2i = _put("busbar", 14, 2 + i * 6)
		_cable(poles[1] if i == 3 else last, up, "overhead_line" if i == 3 else "reinforced_cable")
		_cable(up, t, "reinforced_cable")
		_cable(t, bar, "reinforced_cable", 1, 0)
		last = up
		bars.append(bar)
	_semiconductors(bars[0], 3)
	_benches(bars[1], 9)
	_boards(bars[2], 15)
	_chips(bars[3], 21)
	_computers(bars[4], 27)
	_water(bars[5], 33)


## Boiler, engine and alternator in a row. Returns the busbar behind them.
func _power(z: int, alternator: String, engine: String) -> Vector2i:
	s.buildings[_put("water_tank", -4, z)]["water"] = 200.0
	_put("water_pipe", -3, z)
	var boiler: Vector2i = _put("industrial_boiler", -1, z)
	s.buildings[boiler].merge({"water": 110.0, "heat": 1.0e6, "steam": 400000.0}, true)
	Logistics.stoke(s.buildings[boiler], "coal", BuildingDB.FUEL_MAX)
	_put("steam_main", 0, z)
	var e: Vector2i = _put(engine, 3, z)
	s.buildings[e]["set"] = 3
	engines.append(e)
	var bar: Vector2i = _put("busbar", 8, z)
	_cable(_put(alternator, 4, z), bar, "three_core_cable")
	return bar


func _semiconductors(bar: Vector2i, z: int) -> void:
	for x: Array in [["wafer_saw", 4, "raw_wafer"], ["wafer_polisher", 6, "polished_wafer"], ["process_chamber", 8, "junction_wafer"], ["die_saw", 12, "junction_die"]]:
		_cable(bar, _busy(x[0], x[1], z, x[2]))
	for x: Array in [["silicon_furnace", 12, "industrial_silicon"], ["crystal_grower", 15, "electronic_silicon"]]: # next to the strongest alternator
		_cable(Vector2i(8, -10), _busy(x[0], x[1], -10, x[2]), "reinforced_cable")


func _benches(bar: Vector2i, z: int) -> void:
	var at: int = 3
	for id: String in ["amplifier", "blinker", "counter"]:
		var c: Vector2i = _put("electronics_workbench", at, z)
		at += 3
		bm.configure(c, "tools", ["lab_supply", "digital_multimeter", "oscilloscope", "function_generator"])
		bm.configure(c, "lab", ElHouse.LAB.merged({"on": true, "volts": 9.0, "hz": 50.0, "peak": 0.2, "in": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]}, true))
		bm.configure(c, "bread", ElExamples.lay(id))
		_cable(bar, c)


func _boards(bar: Vector2i, z: int) -> void:
	var d: Dictionary = Pcb.from_bread(ElExamples.lay("rc_clock"))
	Pcb.make_all(d)
	var id: String = Designs.add(s, {"kind": "board", "name": "Clock", "pcb": d, "ok": Pcb.check(d).is_empty()})
	var line: Array = [["laminator", "copper_clad_board"], ["pcb_printer", "etched_" + id], ["pcb_drill", "drilled_" + id], ["pcb_finisher", "bare_" + id], ["component_placer", "placed_" + id], ["reflow_oven", "soldered_" + id], ["board_tester", "board_" + id]]
	for i in line.size():
		_cable(bar, _busy(line[i][0], 3 + i * 2, z, RecipeDB.making(line[i][1]).filter(func(r: String) -> bool: return RecipeDB.RECIPES[r]["at"] == line[i][0])[0]))


func _chips(bar: Vector2i, z: int) -> void:
	for x: Array in [["wafer_furnace", 3], ["pattern_projector", 5], ["die_bonder", 7], ["packaging_press", 9], ["chip_tester", 12]]:
		_cable(bar, _busy(x[0], x[1], z, RecipeDB.at(x[0]).filter(func(r: String) -> bool: return not r.contains("d0"))[0]))


func _computers(bar: Vector2i, z: int) -> void:
	for x: Array in [[3, "count"], [7, "add"]]:
		var c: Vector2i = _put("computer", x[0], z)
		bm.configure(c, "slots", {"processor_chip": 1, "rom_chip": 1, "ram_chip": 1, "serial_interface": 1})
		_cable(bar, c)
	_cable(bar, _put("monitoring_station", 11, z))


func _water(bar: Vector2i, z: int) -> void:
	var tr: Vector2i = _put("control_transformer", 14, z)
	_cable(bar, tr)
	var lake: Vector2i = _put("water_tank", 5, z)
	s.buildings[lake]["water"] = 180.0
	var pump: Vector2i = _put("electric_pump", 6, z)
	_put("water_tank", 7, z)
	var f: Vector2i = _put("level_sensor", 8, z)
	bm.configure(f, "rot", range(4).filter(func(r: int) -> bool: return BuildingDB.dir_of(r + 2) == Vector2i(-1, 0))[0])
	var k: Vector2i = _put("motor_controller", 10, z)
	var hub: Vector2i = _put("data_hub", 11, z + 2)
	_cable(tr, k, "insulated_cable", 1, 0)
	_cable(f, k, "sensor_cable", 0, 0)
	_cable(bar, k, "control_wire", 0, _way("motor_controller", "K1"))
	_cable(k, pump, "control_wire", _way("motor_controller", "K1") + 1, 0)
	_cable(bar, pump, "control_wire", 1, 1)
	_cable(bar, hub)
	_link(k, hub, "data_cable")
	_link(hub, Vector2i(11, 27), "data_cable")
	_link(hub, Vector2i(7, 27), "data_cable")


func test_the_laboratory_opens_and_every_hall_works() -> void:
	if not FileAccess.file_exists(FIXTURE):
		_build()
		_go(90.0) # everything starts at once: the stores of the furnaces have to fill
		for c: Vector2i in [Vector2i(3, 27), Vector2i(7, 27)]:
			if check(_run_of(c) != null and (_run_of(c) as ElComputer).on, "computer at %s has current: %s" % [c, sim.diagnose(c)]):
				(_run_of(c) as ElComputer).load_text(ProgramBook.ALL["count" if c.x == 3 else "add"]["text"])
		_run(5.0)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FIXTURE).get_base_dir())
		var kept: Dictionary = SaveManager.save_game(s, FIXTURE)
		check(kept["ok"], "kept: %s" % kept.get("error", ""))
	var r: Dictionary = SaveManager.load_game(FIXTURE)
	if not check(r["ok"], "opens: %s" % r.get("error", "")):
		return
	_world(r["session"], false)
	engines = [Vector2i(3, 0), Vector2i(3, -5), Vector2i(3, -10)]
	var was: Dictionary = s.stats.duplicate()
	for c: Vector2i in s.crushers: # what a visitor would put in
		s.crusher_entry(c)["out"] = {}
		for id: String in Processing.recipe_of(s.crusher_entry(c))["in"]:
			s.crusher_entry(c)["in"][id] = 20
		if PlantSim.capacity(s.buildings[c], "water") > 0.0:
			s.buildings[c]["water"] = PlantSim.capacity(s.buildings[c], "water")
	_go(150.0)
	print("  BENCH laboratory: %.0f V on the high side, boiler %s" % [_part(Vector2i(4, 0)).volts, PlantText.diagnose(sim, Vector2i(-1, 0))])
	var idle: PackedStringArray = []
	for c: Vector2i in s.crushers:
		var kind: String = s.buildings[c]["kind"]
		if int(s.stats.get("worked:" + kind, 0)) <= int(was.get("worked:" + kind, 0)) and s.crusher_entry(c).get("joule", 0.0) <= 0.0:
			idle.append("%s: %s" % [kind, sim.diagnose(c)])
	check(idle.is_empty(), "every machine works: %s" % "; ".join(idle))
	for c: Vector2i in [Vector2i(3, 9), Vector2i(6, 9), Vector2i(9, 9)]:
		check(_run_of(c) != null and (_run_of(c) as ElHouse).fed(), "bench at %s: %s" % [c, sim.diagnose(c)])
	var figure: ElHouse = _run_of(Vector2i(9, 9))
	for up: int in [ElHouse.UPPER, ElHouse.WATCH]: # screw 1 high for a moment sets the counter back
		s.buildings[Vector2i(9, 9)]["lab"]["in"][0] = up
		figure.wake()
		_go(1.0)
	var seen: Dictionary = {}
	for _i in 40:
		_go(0.4)
		seen[ElProof.figure(figure.c, 4)] = true
	check(seen.size() >= 6, "the counter counts: %s" % [seen.keys()])
	check((_run_of(Vector2i(3, 27)) as ElComputer).screen.contains("020"), "one computer has counted to twenty: %s" % (_run_of(Vector2i(3, 27)) as ElComputer).screen.right(12).c_escape())
	eq((_run_of(Vector2i(7, 27)) as ElComputer).screen, "027+015=042", "the other has added")
	var st: ElStation = _run_of(Vector2i(11, 27))
	check(st.now.size() >= 2, "the station hears the pump controller: %s" % [st.now])
	var tank: Dictionary = s.buildings[Vector2i(7, 33)]
	var level: float = float(tank["water"]) / PlantSim.capacity(tank, "water")
	check(level > 0.5, "the pump controller filled its tank to %.0f %%" % (level * 100.0))
	_balanced("laboratory")
