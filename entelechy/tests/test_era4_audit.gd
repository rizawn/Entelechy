extends "res://tests/era3_case.gd"
## What no single part of Era IV can show: a whole chain from a river to a decision, limits that hold however long
## something runs, and a planner that counts as the machines do.

## Tells the level of its tank, and does what it is told.
const OBEDIENT: String = "
        LDA #1
        OUT 1
        LDA #0
        OUT 13
loop:   IN 13
        JZ tell
        IN 12
        AND #1
        OUT 0
        JMP loop
tell:   LDA #255
        OUT 12
        IN 2
        OUT 12
        LDX #5
        JSR wait
        JMP loop
" + ProgramBook.WAIT
## Hears the level, decides, and gives the order.
const DECIDES: String = "
        LDA #0
        OUT 13
next:   IN 13
        JZ next
        IN 12
        CMP #255
        JNZ next
value:  IN 13
        JZ value
        IN 12
        CMP #77           ; a quarter
        JC low
        CMP #148          ; six tenths
        JC next
        LDA #0
        OUT 12
        LDA #'0'
        OUT 15
        JMP next
low:    LDA #1
        OUT 12
        LDA #'1'
        OUT 15
        JMP next
"


func _run_of(c: Vector2i) -> Object:
	return sim.plant.boards.runs.get(c)


## A river turbine with gearbox and alternator on its bank: [turbine, gearbox, alternator].
func _river_power() -> Array:
	var x: float = -400.0
	while cm.gen.river_distance(x, 0.0) > 0.0 and x < 700.0:
		x += 0.25
	cm.load_all_around(Vector3(x, 0, 30))
	for c: Vector2i in cm.chunks:
		cm.get_chunk(c).resources.clear()
	var all: Array = []
	for n in 1920:
		var c: Vector2i = Vector2i(int(x) - 16 + n % 32, n / 32)
		var v: float = absf(MechSim.wheel_flow(cm.gen, c, 2))
		if v > BuildingDB.WHEEL_MIN_FLOW and bm.check_place("waterwheel", c, 2)["ok"]:
			all.append([v, c])
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for x_: Array in all:
		var c: Vector2i = x_[1]
		var y: float = cm.gen.cell_height(c)
		for d in 4:
			bm.add_part("concrete_foundation", c - Vector2i(d, 0), 0, 0, maxf(y, cm.gen.water_level() + 0.4) if d > 0 else y)
		if bm.place("hydro_turbine", c, 2)["ok"] and bm.place("gearbox", c - Vector2i(1, 0), 2)["ok"] and bm.place("alternator", c - Vector2i(2, 0), 2)["ok"]:
			return [c, c - Vector2i(1, 0), c - Vector2i(2, 0)]
		for d in 4:
			bm.remove(c - Vector2i(d, 0))
			for k: Vector3i in s.structures.keys():
				if Vector2i(k.x, k.y) == c - Vector2i(d, 0):
					bm.remove_part(k)
	return []


## River, turbine, alternator, supply, computer, controller, pump: the water that turns the wheel pays for the
## decision, and the decision moves other water.
func test_a_river_feeds_a_computer_that_fills_a_tank() -> void:
	var river: Array = _river_power()
	if not check(river.size() == 3, "a turbine stands in the river"):
		return
	var gen: Vector2i = river[2]
	# on land behind it
	var o: Vector2i = gen + Vector2i(-10, 0)
	_floor(o)
	var tr: Vector2i = _put("control_transformer", o.x + 4, o.y)
	var pc: Vector2i = _put("computer", o.x, o.y)
	var k: Vector2i = _put("motor_controller", o.x + 4, o.y + 3)
	var lake: Vector2i = _put("water_tank", o.x - 2, o.y + 6)
	var pump: Vector2i = _put("electric_pump", o.x - 1, o.y + 6)
	var tank: Vector2i = _put("water_tank", o.x, o.y + 6)
	var f: Vector2i = _put("level_sensor", o.x + 1, o.y + 6)
	for r in 4:
		if BuildingDB.dir_of(r + 2) == Vector2i(-1, 0):
			bm.configure(f, "rot", r)
	var bar: Vector2i = _put("busbar", o.x + 4, o.y + 2)
	_cable(gen, bar)
	_cable(bar, tr)
	_cable(bar, pc)
	_cable(tr, k, "insulated_cable", 1, 0)
	_cable(f, k, "sensor_cable", 0, 0)
	var ways: Array = EraThree.ways_of("motor_controller", 1)
	var k1: int = ways.find_custom(func(w: Array) -> bool: return w[0] == "K1")
	_cable(bar, k, "control_wire", 0, k1)
	_cable(k, pump, "control_wire", k1 + 1, 0)
	_cable(bar, pump, "control_wire", 1, 1)
	_link(k, pc, "data_cable")
	var best: Array = [0.0, 0]
	for g in BuildingDB.GEARBOX.size():
		bm.configure(river[1], "gear", g)
		_run(40.0)
		if _part(gen).volts > best[0]:
			best = [_part(gen).volts, g]
	bm.configure(river[1], "gear", best[1])
	_run(20.0)
	print("  BENCH river: %.0f rpm, %.0f V, %.1f Hz" % [absf(sim.rpm_of(river[0])), _part(gen).volts, _part(gen).zone.hz])
	check(_part(gen).volts > 207.0, "the alternator gives %.0f V" % _part(gen).volts)
	bm.configure(pc, "slots", {"processor_chip": 1, "rom_chip": 1, "ram_chip": 1, "serial_interface": 1})
	_run(3.0)
	s.buildings[lake]["water"] = 190.0 # the controller's own program has already filled the tank
	s.buildings[tank]["water"] = 0.0
	eq((_run_of(k) as ElBrain).load_text(OBEDIENT)["errors"], [], "the controller's program is right")
	eq((_run_of(pc) as ElComputer).load_text(DECIDES)["errors"], [], "the computer's program is right")
	check((_run_of(pc) as ElComputer).on, "the river keeps a computer running, %.0f V" % _part(pc).volts)
	var before: Dictionary = {"water": sim.plant.stocks()["water"], "made": float(s.ledger.get("current_made", 0.0)), "ticks": sim.ticks_run}
	var most: float = 0.0
	for _i in 150:
		_run(1.0)
		most = maxf(most, _watts(pump))
	var level: float = float(s.buildings[tank]["water"]) / PlantSim.capacity(s.buildings[tank], "water")
	var peak: float = float(sim.readings(river[0])["source"]["peak"])
	var made: float = float(s.ledger.get("current_made", 0.0)) - before["made"]
	var seconds: float = (sim.ticks_run - before["ticks"]) * MechSim.TICK
	print("  BENCH chain: tank %.0f %%, pump up to %.0f W, computer %.0f W, %.1f kJ of current in %.0f s, the river could give %.0f W; orders '%s'" % [level * 100.0, most, _watts(pc), made / 1000.0, seconds, peak, (_run_of(pc) as ElComputer).screen])
	check(most > 5.0, "the pump took current, %.0f W" % most)
	check(level > 0.58 and level < 0.8, "the computer stopped it at six tenths and it ran out: %.0f %%" % (level * 100.0))
	check((_run_of(pc) as ElComputer).screen.begins_with("1") and (_run_of(pc) as ElComputer).screen.contains("0"), "it said on, then off")
	near(sim.plant.stocks()["water"], before["water"], 0.01, "no litre was made or lost")
	check(made > 0.0 and made <= peak * seconds, "no more current than the river gives")
	_balanced("river, computer and pump")
	# low again: it decides anew
	s.buildings[tank]["water"] = PlantSim.capacity(s.buildings[tank], "water") * 0.1
	_run(10.0)
	eq(s.buildings[k].get("rel", 0), 1, "an empty tank: on again")
	# no current: an order moves nothing
	bm.configure(gen, "links", [])
	_run(20.0)
	check(not (_run_of(pc) as ElComputer).on, "without the river the computer is dark")
	eq(s.buildings[k].get("rel", 0), 0, "and the contact is open")
	s.buildings[lake]["water"] = 20.0 # below the tank's level, or it would run over by itself
	var still: float = s.buildings[tank]["water"]
	(_run_of(k) as ElBrain).hear(1, 1)
	for _i in 200: # what its rotor still had is used up first
		if absf(sim.rpm_of(pump)) > 0.1:
			_run(1.0)
			still = s.buildings[tank]["water"]
	_run(20.0)
	near(float(s.buildings[tank]["water"]), still, 0.001, "an order without current moves no water")
	_balanced("after the cut")


## Foundations on one level for a small works, wherever the ground lies.
func _floor(o: Vector2i) -> void:
	var top: float = -INF
	for x in range(-3, 9):
		for z in range(-2, 9):
			top = maxf(top, cm.gen.cell_height(o + Vector2i(x, z)) + cm.gen.cell_relief(o + Vector2i(x, z)))
	for x in range(-3, 9):
		for z in range(-2, 9):
			bm.add_part("heavy_foundation", o + Vector2i(x, z), 0, 0, top + 0.1)


## Nothing that is written down grows without end, and nothing runs longer than its share of a step.
func test_histories_and_budgets_have_an_end() -> void:
	_pad(-6, -2, 0, 1)
	var g: Vector2i = _mains("alternator")
	var desk: Vector2i = _put("electronics_workbench", 3, 0)
	var pc: Vector2i = _put("computer", 3, 3)
	var st: Vector2i = _put("monitoring_station", 3, -3)
	for c: Vector2i in [desk, pc, st]:
		_cable(g, c, "reinforced_cable")
	_link(pc, st, "data_cable")
	bm.configure(desk, "tools", ["lab_supply", "oscilloscope"])
	bm.configure(desk, "lab", ElHouse.LAB.merged({"on": true}, true))
	bm.configure(desk, "bread", ElExamples.lay("blinker"))
	bm.configure(pc, "slots", {"processor_chip": 1, "rom_chip": 1, "ram_chip": 1, "serial_interface": 1})
	_go(3.0)
	# writes and sends without a pause, for ever
	eq((_run_of(pc) as ElComputer).load_text("        LDA #0\n        OUT 13\nagain:  LDA #'z'\n        OUT 15\n        OUT 12\n        JMP again\n")["errors"], [], "a program without an end")
	var h: ElHouse = _run_of(desk)
	h.listen(PackedInt32Array([h.strip[0], h.strip[2]]))
	var w: ElStation = _run_of(st)
	var t: int = Time.get_ticks_usec()
	_go(60.0)
	print("  BENCH a minute with a screen that never stops: %d ms" % ((Time.get_ticks_usec() - t) / 1000))
	for line: PackedFloat32Array in h.traces:
		check(line.size() > 1000 and line.size() <= ElHouse.KEEP, "a trace keeps %d of its points" % line.size())
	for _i in ElHouse.KEEP / ElHouse.SAMPLES + 20:
		h.step(ElPorts.STEP)
	for line: PackedFloat32Array in h.traces:
		eq(line.size(), ElHouse.KEEP, "and no more than so many")
	var r: ElComputer = _run_of(pc)
	check(r.screen.length() <= (ElComputer.COLUMNS + 1) * ElComputer.ROWS, "the screen holds %d signs" % r.screen.length())
	check(r.cpu.of("count") > 100000.0 and r.cpu.of("cycles") <= ElComputer.HZ * 130.0, "it ran %.0f cycles, its clock allows no more" % r.cpu.of("cycles"))
	for from in 40: # more senders than it has lines
		for code: int in [255, 1, 2, 3]:
			w.hear(from, code)
	eq(w.now.size(), ElStation.LINES, "a station has so many lines")
	for _i in 2600:
		s.buildings[st]["heat"] = 60.0
		w.step(ElPorts.STEP)
	for line: String in s.buildings[st]["log"]:
		check((s.buildings[st]["log"][line] as Array).size() <= ElStation.KEEP, "%s has %d points" % [line, (s.buildings[st]["log"][line] as Array).size()])
	for _i in 500:
		w.send(3, 1)
	check(w.post().size() <= 64, "orders wait in a short row")
	for q: Array in sim.plant.boards.data._waiting.values():
		check(q.size() <= DataNet.QUEUE, "so do bytes")
	# a circle of gates that never rests
	var ring: ElCircuit = ElCircuit.new()
	var d: Dictionary = ElExamples.build([["ic_inverter", 0, "a b b c c a - . . . . . . +"]], "breadboard")
	check(d.has("parts"), "a ring on a breadboard: %s" % str(d))
	var n: Dictionary = Bread.nets(d, ElExamples.SCREWS.size())
	ring.setup(d["parts"], n["pins"], [[ElParts.SOURCE, [n["strip"][0], n["strip"][1]], [5.0, 0.05, 1.0, 0.0, 0.0]]], n["count"])
	t = Time.get_ticks_usec()
	for _i in 10:
		ring.run(0.1, 3000)
	var ms: float = (Time.get_ticks_usec() - t) / 10000.0
	print("  BENCH a ring of three gates: %.1f ms a step" % ms)
	check(ms < 60.0, "a ring that never rests is given up in time: %.1f ms" % ms)
	# the library
	for i in Designs.MOST + 20:
		Designs.add(s, {"kind": "program", "name": "P%d" % i, "text": "HLT", "for": "computer"})
	check(s.designs.size() <= Designs.MOST, "%d designs" % s.designs.size())


## What the planner says about machines of this era is what they do.
func test_the_planner_counts_as_the_machines_work() -> void:
	for id: String in EraFour.MACHINES.keys() + EraFourItems.ITEMS.keys():
		if RecipeDB.making(id).any(func(r: String) -> bool: return not RecipeDB.by_hand(r)):
			for step: Dictionary in FactoryStats.plan(id, 6.0, 60.0)["steps"]:
				check(step["machines"] > 0 and step["watts"] > 0.0, "%s: %s has its machines and its watts" % [id, step["recipe"]])
				var at: String = RecipeDB.RECIPES[step["recipe"]]["at"]
				check(step["by"] == "current" or not EraFour.owns(at), "%s runs on current" % at)
	var p: Dictionary = FactoryStats.plan("microcontroller", 1.0, 60.0)
	check(p["steps"].size() > 12 and p["raw"].size() > 3, "a microcontroller: %d steps, raw %s" % [p["steps"].size(), p["raw"].keys()])
	check(p["steps"].any(func(x: Dictionary) -> bool: return x["litres"] > 0.0), "water for it is counted")
	_pad(-8, -4, 14, 12)
	var g: Vector2i = _mains("alternator")
	var saw: Vector2i = _put("wafer_saw", 4, 0)
	var oven: Vector2i = _put("process_chamber", 3, 4)
	_cable(g, saw)
	_cable(g, oven, "reinforced_cable")
	var e: Dictionary = s.crusher_entry(saw)
	e["recipe"] = "raw_wafer"
	e["in"] = {"silicon_crystal": 99}
	var f: Dictionary = s.crusher_entry(oven)
	f["recipe"] = "junction_wafer"
	f["in"] = {"polished_wafer": 99, "donor_material": 99, "acceptor_material": 99}
	var run: Callable = func(seconds: int) -> Array:
		var sum: Array = [0.0, 0.0]
		for _i in seconds:
			for c: Vector2i in [saw, oven]:
				s.buildings[c]["water"] = PlantSim.capacity(s.buildings[c], "water")
				s.crusher_entry(c)["out"] = {}
			_go(1.0)
			sum[0] += _watts(saw) / seconds
			sum[1] += _watts(oven) / seconds
		return sum
	run.call(60)
	var before: Array = [int(s.stats.get("made:raw_wafer", 0)), int(s.stats.get("made:junction_wafer", 0))]
	var used: Array = run.call(240)
	for x: Array in [["raw_wafer", 0], ["junction_wafer", 1]]:
		var a_minute: float = (int(s.stats.get("made:" + x[0], 0)) - before[x[1]]) / 4.0
		var one: Dictionary = FactoryStats.plan(x[0], a_minute, 60.0)["steps"].filter(func(y: Dictionary) -> bool: return y["recipe"] == x[0])[0]
		print("  BENCH %s: %.2f a minute, %.0f W; planned %.2f machines and %.0f W for that" % [x[0], a_minute, used[x[1]], one["exact"], one["watts"]])
		near(one["exact"], 1.0, 0.12, "%s: one machine for what one machine did" % x[0])
		near(one["watts"], used[x[1]], used[x[1]] * 0.25, "%s: about the watts it took" % x[0])


## Programs printed in the handbook and in the references can be typed in as they stand.
func test_programs_in_the_handbook_are_right() -> void:
	var seen: int = 0
	for dir: String in ["res://../docs/gitbook/guides", "res://../docs/gitbook/tutorials", "res://../docs/engineering"]:
		for f: String in DirAccess.get_files_at(ProjectSettings.globalize_path(dir)):
			var parts: PackedStringArray = FileAccess.get_file_as_string(dir + "/" + f).split("```")
			for i in range(1, parts.size(), 2):
				if not parts[i].contains("OUT ") and not parts[i].contains("LDA "):
					continue
				seen += 1
				eq(Assembler.build(parts[i])["errors"], [], "%s, block %d" % [f, i / 2 + 1])
				if f.begins_with("31-first"):
					var cpu: Processor = Processor.new(1024, 512)
					cpu.burn(Assembler.build(parts[i])["bytes"])
					cpu.run(20000.0, 0.5)
					eq(cpu.take(Processor.SCREEN).get_string_from_ascii(), "0123456789", "the first program counts")
	check(seen >= 4, "%d programs" % seen)
