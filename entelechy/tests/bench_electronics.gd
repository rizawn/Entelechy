extends "res://tests/bench.gd"
## Measures electronics. Asserts nothing.
##   godot --headless --path <game> -s res://tests/bench_electronics.gd -- solver        circuits, chips and programs by themselves
##   godot --headless --path <game> -s res://tests/bench_electronics.gd -- control       drawings, modules and industrial controllers
##   godot --path <game> --resolution 1920x1080 -s res://tests/bench_electronics.gd -- era4 [preset] [soak seconds]
## A step of the game is a tenth of a second long. "load" is the time a circuit takes of the time it lives through.


func _run():
	if OS.get_cmdline_user_args()[0] in ["solver", "control"]:
		call("_" + OS.get_cmdline_user_args()[0])
		quit()
		return
	await super()


## The same circuit many times over, all on one supply: {parts, pins, count, strip}.
func _many(d: Dictionary, copies: int) -> Dictionary:
	var parts: Array = []
	var pins: Array = []
	var strip: PackedInt32Array = []
	var next: int = 2
	for _i in copies:
		var n: Dictionary = Bread.nets(d, ElExamples.SCREWS.size())
		var to: Dictionary = {n["strip"][0]: 0, n["strip"][1]: 1}
		for own: PackedInt32Array in n["pins"]:
			var out: PackedInt32Array = []
			for node: int in own:
				if not to.has(node):
					to[node] = next
					next += 1
				out.append(to[node])
			pins.append(out)
		for p: Dictionary in d["parts"]:
			parts.append(p.duplicate(true))
		if strip.is_empty():
			strip = [0, 1]
	return {"parts": parts, "pins": pins, "count": next, "strip": strip}


func _circuit(name_: String, d: Dictionary, copies: int, budget: int = 3000) -> void:
	var m: Dictionary = _many(d, copies)
	var c: ElCircuit = ElCircuit.new()
	var t0: int = Time.get_ticks_usec()
	c.setup(m["parts"], m["pins"], [[ElParts.SOURCE, [0, 1], [9.0, 0.05, 5.0, 0.0, 0.0]]], m["count"])
	var laid: float = (Time.get_ticks_usec() - t0) / 1000.0
	for _i in 10:
		c.run(0.1, budget) # the first steps start everything
	var solves: int = 0
	var behind: float = 0.0
	t0 = Time.get_ticks_usec()
	for _i in 20:
		c.run(0.1, budget)
		solves += c.solves
		behind = maxf(behind, c.behind)
	var ms: float = (Time.get_ticks_usec() - t0) / 20000.0
	print("BENCH %-34s %5d components, %4d nodes, %4d elements, %4d gates: laid out in %.1f ms, step %.3f ms, load %.1f %%, %d solutions a step, at most %.0f %% not reached%s" % [
		name_, m["parts"].size(), c._nodes, c._elements, c._gates, laid, ms, ms, solves / 20, behind * 100.0, ", " + ElCircuit.STATUS[c.status] if c.status != 0 else ""])


func _boards(name_: String, d: Dictionary, boards: int) -> void:
	var all: Array = []
	for _i in boards:
		var m: Dictionary = _many(d, 1)
		var c: ElCircuit = ElCircuit.new()
		c.setup(m["parts"], m["pins"], [[ElParts.SOURCE, [0, 1], [9.0, 0.05, 1.0, 0.0, 0.0]]], m["count"])
		for _k in 10:
			c.run(0.1)
		all.append(c)
	var t0: int = Time.get_ticks_usec()
	for _i in 20:
		for c: ElCircuit in all:
			c.run(0.1)
	var ms: float = (Time.get_ticks_usec() - t0) / 20000.0
	print("BENCH %-34s %5d components on %d boards: step of all %.3f ms, load %.1f %%" % [name_, (d["parts"] as Array).size() * boards, boards, ms, ms])


func _solver() -> void:
	print("BENCH %s, headless" % OS.get_processor_name())
	GameSession.create_new(1, "creative")
	var blinker: Dictionary = ElExamples.lay("blinker") # two transistors, two capacitors, six resistors and lamps: never at rest
	var stage: Dictionary = ElExamples.lay("amplifier")
	for n: int in [1, 5, 10, 20]:
		_circuit("one net, blinkers x%d" % n, blinker, n)
	for n: int in [10, 20, 40]:
		_circuit("one net, amplifiers x%d" % n, stage, n)
	for n: int in [10, 50, 100]:
		_boards("boards, blinkers", blinker, n)
	for n: int in [1, 4, 8, 16]:
		_circuit("logic, counters with figures x%d" % n, ElExamples.lay("counter"), n)
	for n: int in [4, 16]:
		_circuit("logic, running lights x%d" % n, ElExamples.lay("shifter"), n)
	for n: int in [20, 50]:
		_boards("boards, counters with figures", ElExamples.lay("counter"), n)
	_programs()


## Era V: how long a drawing takes to be opened, checked and laid out, and what controllers cost while they work.
func _control() -> void:
	print("BENCH %s, headless" % OS.get_processor_name())
	Designs.open(GameSession.create_new(1, "creative"))
	for n: int in [10, 50, 100]: # single components: ten in each
		_circuit("single components, %d" % (n * 10), ElExamples.lay("blinker"), n)
	for id: String in ["BP-009", "BP-015", "BP-024", "BP-030"]:
		var t0: int = Time.get_ticks_usec()
		var sheet: Dictionary = Modules.sheet_of(id, 0, BlueprintBook.values(id, {}))
		var t1: int = Time.get_ticks_usec()
		var flat: Dictionary = SheetFlat.of(sheet)
		var t2: int = Time.get_ticks_usec()
		SheetRules.of(sheet, id)
		var t3: int = Time.get_ticks_usec()
		var pcb: Dictionary = SheetFlat.to_pcb(flat)
		var fits: bool = Pcb.make_all(pcb)
		print("BENCH %s %-22s %3d parts drawn, %3d after opening: read %.1f ms, opened %.1f ms, checked %.1f ms, laid out as a board %.0f ms%s" % [id, BlueprintBook.of(id)["name"], (sheet["parts"] as Array).size(), (flat["parts"] as Array).size(),
			(t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (t3 - t2) / 1000.0, (Time.get_ticks_usec() - t3) / 1000.0, "" if fits else ", no room on the largest board"])
	var kinds: PackedStringArray = ["BP-021", "BP-022", "BP-023", "BP-024", "BP-025", "BP-026", "BP-027", "BP-028", "BP-029", "BP-030"]
	for id: String in kinds:
		_controllers("%s %s" % [id, BlueprintBook.of(id)["name"]], [id], 10)
	for n: int in [10, 50, 100]:
		_controllers("one of each kind in turn", kinds, n)


func _controllers(name_: String, ids: PackedStringArray, many: int) -> void:
	var all: Array = []
	var parts: int = 0
	for i in many:
		var b: SheetBench = SheetBench.new(Modules.sheet_of(ids[i % ids.size()], 0, BlueprintBook.values(ids[i % ids.size()], {})))
		for q: Dictionary in b.flat["ports"]:
			if q["d"] == "in":
				b.put(q["n"], 10.0 if q["n"] in ["ENABLE", "AUTO", "RUN", "SOURCE_OK", "READY"] else 6.0 if String(q["n"]).contains("LEVEL") or q["n"] in ["TEMPERATURE", "PRESSURE", "SPEED", "MEASUREMENT"] else 0.0)
		b.run(1.0)
		parts += (b.flat["parts"] as Array).size()
		all.append(b)
	var worst: float = 0.0
	var t0: int = Time.get_ticks_usec()
	for _i in 30:
		var t1: int = Time.get_ticks_usec()
		for b: SheetBench in all:
			b.c.run(0.1)
		worst = maxf(worst, (Time.get_ticks_usec() - t1) / 1000.0)
	var ms: float = (Time.get_ticks_usec() - t0) / 30000.0
	print("BENCH %3d controllers, %-34s %5d components: a step of all %.2f ms, at most %.2f ms, load %.1f %%" % [many, name_, parts, ms, worst, ms])


func _programs() -> void:
	var busy: String = "loop: INC\n STA 0x800\n LDX 0x800\n DEX\n JMP loop\n" # never waits: the worst a program can do
	for n: int in [1, 8, 32, 100]:
		var all: Array = []
		for _i in n:
			var cpu: Processor = Processor.new(1024, 512)
			cpu.burn(Assembler.build(busy, 1024)["bytes"])
			cpu.reset()
			all.append(cpu)
		var t0: int = Time.get_ticks_usec()
		for _i in 20:
			for cpu: Processor in all:
				cpu.run(ElComputer.HZ, 0.1, false)
		var ms: float = (Time.get_ticks_usec() - t0) / 20000.0
		print("BENCH %3d programs that never wait: step of all %.3f ms, load %.1f %%, %.1f million instructions a second" % [n, ms, ms, float(all[0].of("count")) * n / (ms * 20000.0)])


## An electronics hall of twenty-one pieces next to its power station: two controllers with sensors, a housing with
## a circuit that never rests, a computer that computes, a station that writes everything down, a hub between them,
## four machines of the chip line and a tank with an electric pump.
func _industry():
	await _look(false, Vector3(10, 0, 10), 35, 50, 45.0)
	var s = w.session
	var line = [["industrial_engine", 2, 0], ["three_phase_alternator", 3, 0], ["busbar", 5, 0], ["lighting_transformer", 6, 0], ["control_transformer", 7, 0], ["electronics_housing", 8, 0], ["sensor_controller", 9, 0], ["motor_controller", 10, 0],
		["level_sensor", 10, 2], ["water_tank", 10, 1], ["computer", 5, 2], ["monitoring_station", 7, 2], ["data_hub", 9, 2], ["wafer_saw", 0, 2], ["die_saw", 1, 2], ["packaging_press", 2, 2], ["pcb_drill", 3, 2],
		["electric_pump", 9, 1], ["water_tank", 8, 1], ["voltage_sensor", 6, 1], ["busbar", 5, 1]]
	var cables = [[1, 2, "three_core_cable", 0, 0], [2, 3, "reinforced_cable", 0, 0], [3, 20, "reinforced_cable", 1, 0], [20, 4, "insulated_cable", 0, 0], [4, 5, "insulated_cable", 1, 0], [4, 6, "insulated_cable", 1, 0], [4, 7, "insulated_cable", 1, 0],
		[8, 7, "sensor_cable", 0, 0], [19, 6, "sensor_cable", 0, 0], [20, 10, "insulated_cable", 0, 0], [20, 11, "insulated_cable", 0, 0], [20, 12, "insulated_cable", 0, 0], [20, 13, "insulated_cable", 0, 0], [20, 14, "insulated_cable", 0, 0],
		[20, 15, "insulated_cable", 0, 0], [20, 16, "insulated_cable", 0, 0], [20, 7, "control_wire", 0, 16], [7, 17, "control_wire", 17, 0], [17, 20, "control_wire", 1, 1],
		[6, 12, "data_cable", 0, 0], [7, 12, "data_cable", 0, 0], [12, 11, "data_cable", 0, 0], [12, 10, "data_cable", 0, 0]]
	w.sim.set_physics_process(false)
	var works = 0
	process_frame.connect(func(): _steam_for(s.buildings.size() / line.size()))
	for target in [1, 5, 15, 30]:
		while works < target:
			var o = Vector2i((works % 5) * 13 - 25, (works / 5) * 5 - 15)
			for p in line:
				s.buildings[o + Vector2i(p[1], p[2])] = {"kind": p[0], "rot": 0}
			s.buildings[o + Vector2i(2, 0)]["set"] = 3
			s.buildings[o + Vector2i(8, 1)]["water"] = 60.0
			s.buildings[o + Vector2i(10, 2)]["rot"] = 1
			s.buildings[o + Vector2i(8, 0)]["bread"] = ElExamples.lay("blinker")
			s.buildings[o + Vector2i(5, 2)]["slots"] = {"processor_chip": 1, "rom_chip": 1, "ram_chip": 1, "serial_interface": 1}
			for l in cables:
				var from = s.buildings[o + Vector2i(line[l[0]][1], line[l[0]][2])]
				if not from.has("links"):
					from["links"] = []
				from["links"].append({"to": o + Vector2i(line[l[1]][1], line[l[1]][2]), "item": l[2], "n": 2, "fill": 0.0, "a": l[3], "b": l[4]})
			for saw in [[0, 2, "raw_wafer", "silicon_crystal"], [1, 2, "junction_die", "junction_wafer"]]:
				Processing.set_recipe(s, o + Vector2i(saw[0], saw[1]), saw[2])
				s.crusher_entry(o + Vector2i(saw[0], saw[1]))["in"] = {saw[3]: 9999}
				s.buildings[o + Vector2i(saw[0], saw[1])]["water"] = 1.0e9
			works += 1
			for p in line:
				w.build._spawn(o + Vector2i(p[1], p[2]))
		s.index_covers()
		w.build.buildings_changed.emit()
		w.sim.mark_dirty()
		w.sim.refresh()
		var o0 = Vector2i(-25, -15)
		for i in 1200:
			if i % 60 == 0:
				_steam_for(works)
			w.sim.advance(1.0 / 60.0)
			if i == 600:
				for n in works:
					var pc = w.sim.plant.boards.runs.get(Vector2i((n % 5) * 13 - 25, (n / 5) * 5 - 15) + Vector2i(5, 2))
					if pc != null and pc.on:
						pc.load_text(ProgramBook.ALL["count"]["text"])
		_steam_for(works)
		var t = Time.get_ticks_usec()
		for i in 600:
			if i % 60 == 0:
				_steam_for(works)
			w.sim.advance(1.0 / 60.0)
		var tick = (Time.get_ticks_usec() - t) / 600000.0
		t = Time.get_ticks_usec()
		for i in 60:
			w.sim.plant.boards.begin()
			w.sim.plant.boards.step()
		var boards = (Time.get_ticks_usec() - t) / 60000.0
		for i in 1200: # those steps had no power network beside them and drank the stores empty
			if i % 60 == 0:
				_steam_for(works)
			w.sim.advance(1.0 / 60.0)
			if i == 600:
				for n in works:
					var pc = w.sim.plant.boards.runs[Vector2i((n % 5) * 13 - 25, (n / 5) * 5 - 15) + Vector2i(5, 2)]
					if pc.on:
						pc.load_text(ProgramBook.ALL["count"]["text"])
		var pc0 = w.sim.plant.boards.runs[o0 + Vector2i(5, 2)]
		var station = w.sim.plant.boards.runs[o0 + Vector2i(7, 2)]
		var live = "computer %s \"%s\", station has %d lines, housing takes %.2f W" % ["on" if pc0.on else "off", pc0.screen.right(3), station.now.size(), float(s.buildings[o0 + Vector2i(8, 0)].get("took", 0.0))]
		w.sim.set_physics_process(true)
		await _measure("era 4, %d machines" % (works * line.size()), "| whole tick %.3f ms, one step of all boards %.3f ms, %d boards and programs, %s" % [tick, boards, w.sim.plant.boards.runs.size(), live])
		w.sim.set_physics_process(false)
	w.sim.set_physics_process(true)
	await _soak(int(OS.get_cmdline_user_args()[2]) if OS.get_cmdline_user_args().size() > 2 else 0)
