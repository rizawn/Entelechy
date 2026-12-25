extends "res://tests/era4_kit.gd"
## Era IV in survival, from the world era3_check.gd left behind. Same rules: every piece is dug, processed, cast
## and crafted; circuits, boards and programs go through the pages of the laboratory. The player is moved instead
## of walked, machine time runs fast. Nothing is given.
##   godot --path <game> -s res://tests/era4_check.gd -- <dir> [first phase] [last phase]
## One phase for each stage of the era, then expansion and a power cut, then a new process that only loads.


# ------------------------------------------------------------------ 1: from sand to a transistor

## Current over a line of poles, and two transformers that make 230 V of it.
func _supply(station: Vector2i) -> void:
	var need: Dictionary = {"busbar": 3, "lighting_transformer": 2}
	await have_ready(need)
	let_go(need)
	for p: Vector2i in [BAR, HOT, TURN]:
		await build("busbar", p.x, p.y)
	for x: Array in [[7, HOT], [11, TURN]]:
		var t: Vector2i = await build("lighting_transformer", x[0], 6)
		await wire(at(BAR.x, BAR.y), t, "reinforced_cable")
		await wire(t, at(x[1].x, x[1].y), "reinforced_cable", 1, 0)
	var bar: Vector2i = station + Vector2i(10, 2)
	var poles: Array[Vector2i] = await pole_line(bar + Vector2i(0, 4), at(9, 0))
	await wire(bar, poles[0], "overhead_line")
	await wire(poles[-1], at(BAR.x, BAR.y), "overhead_line")
	await machines(10.0)
	check("works.current", volts(at(7, 6)) > 200.0 and volts(at(11, 6)) > 200.0, "behind the transformers %.0f and %.0f V" % [volts(at(7, 6)), volts(at(11, 6))])
	save_ready()


func _phase_1() -> void:
	check("era3.done", Quests.tier(s) == 29, HudText.quest_text(s, w.sim))
	await keep_fire()
	var station: Vector2i = _mark("Power station")
	if lab_site() == Vector2i.ZERO:
		await site_near(station + Vector2i(4, 14), 22, 14, "Electronics works")
	site = lab_site()
	if not s.buildings.has(at(BAR.x, BAR.y)):
		await _supply(station)
	# sand, quartz, silicon
	await make("quartz_powder", 12)
	check("quartz.ground", int(s.stats.get("made:quartz_powder", 0)) >= 12, "%d ground from washed sand" % int(s.stats.get("made:quartz_powder", 0)))
	var most: Array = [0.0, INF]
	await own("silicon_furnace")
	watch = func() -> void:
		most[0] = maxf(most[0], watts(yard["silicon_furnace"]))
		most[1] = minf(most[1], volts(yard["silicon_furnace"]))
	await make("industrial_silicon", 6)
	watch = Callable()
	check("silicon.melted", have("industrial_silicon") >= 6 and most[0] > 4000.0, "furnace up to %.0f W, never below %.0f V" % most)
	for kind: String in ["crystal_grower", "wafer_saw"]:
		await own(kind)
	await make("raw_wafer", 8)
	check("wafer.sawn", have("raw_wafer") >= 8, "%d wafers of one crystal, %.0f s of machine time so far" % [have("raw_wafer"), machine_seconds])
	for kind: String in ["wafer_polisher", "process_chamber", "die_saw"]:
		await own(kind)
	await make("rectifier_diode", 8)
	await make("npn_transistor", 8)
	check("semiconductors.made", have("rectifier_diode") >= 8 and have("npn_transistor") >= 8, "%d diodes, %d transistors, %d dies of each left: %d" % [have("rectifier_diode"), have("npn_transistor"), have("junction_die"), have("transistor_die")])
	await stage_done(29)


# ------------------------------------------------------------------ 2: a workbench, instruments, the first signals

func _phase_2() -> void:
	await own("electronics_workbench")
	await equip(["lab_supply", "digital_multimeter"])
	var amps_: Callable = func(h: ElHouse) -> String: return "%.1f mA through the lamp, %.2f V at plus" % [absf(h.c.seen[1]["a"]) * 1000.0, screw(h, 0)]
	await prove("lamp", ElExamples.lay("led"), amps_)
	check("lamp.burns", app.lab.bench.house() == null or absf(app.lab.bench.house().c.seen[1]["a"]) > 0.002, "on the bench itself, not only in the trial")
	await prove("supply", ElExamples.lay("rectifier"), func(h: ElHouse) -> String: return "%.2f V at screw 1 out of 12 V alternating" % screw(h, 2))
	await equip(["oscilloscope", "function_generator"])
	var stage: Dictionary = ElExamples.lay("amplifier")
	await prove("amplifier", stage)
	# measured with the probes of the oscilloscope: input and output side by side
	var v: LabView = await sit(desk())
	v.bench.side.set_lab("peak", 0.2)
	v.bench.side.set_lab("hz", 50.0)
	v.bench.probes[0] = Bread.hole(Bread.STRIP, 16)
	v.bench.probes[1] = Bread.hole(Bread.STRIP, 2)
	v.bench.refresh()
	for _i in 10:
		await machines(0.2)
	var h: ElHouse = v.bench.house()
	var swing: Array = h.traces.map(func(line: PackedFloat32Array) -> float: return (Array(line).max() - Array(line).min()) if not line.is_empty() else 0.0)
	check("amplifier.measured", swing.size() >= 2 and swing[0] > 0.1 and swing[1] > 3.0 * swing[0], "from %.2f V at the generator to %.2f V at the collector, peak to peak" % [swing[0] if swing.size() > 0 else 0.0, swing[1] if swing.size() > 1 else 0.0])
	v.bench.probes.fill(null)
	await rise()
	# warmth becomes volts, volts become a number, four lamps show it
	var parts: Array = [["thermistor", 0, "+ 1"], ["precision_resistor", 11, "1 -"], ["ic_adc", 0, "1 . . - q0 q1 q2 q3 . +"]]
	for i in 4:
		parts.append_array([["carbon_resistor", 8, "q%d l%d" % [i, i]], ["led", 0, "l%d -" % i]])
	await prove("converter", ElExamples.build(parts, "breadboard"), func(h_: ElHouse) -> String:
		return "%.2f V from the thermistor, lamps show %s" % [screw(h_, 2), "".join(range(3, -1, -1).map(func(i: int) -> String: return "1" if h_.c.seen[4 + 2 * i]["a"] > 0.001 else "0"))])
	await stage_done(30)


# ------------------------------------------------------------------ 3: the laboratory

func _phase_3() -> void:
	await prove("switch", ElExamples.lay("switch"))
	await prove("clock", ElExamples.lay("blinker"))
	# a lamp the wrong way round: the bench says so, it is turned, and the bench is content
	var d: Dictionary = ElExamples.lay("led")
	var wrong: Dictionary = d.duplicate(true)
	var a: int = wrong["parts"][1]["h"]
	wrong["parts"][1]["h"] = wrong["parts"][1]["h2"]
	wrong["parts"][1]["h2"] = a
	var v: LabView = await lay(wrong)
	await machines(2.0)
	v.bench.side.show_now()
	var said_: String = v.bench.side._faults.text
	check("repair.found", said_.contains("wrong way round"), said_)
	v.bench.take_off(1)
	v.bench.mount(d["parts"][1].duplicate(true))
	await machines(2.0)
	v.bench.side.show_now()
	check("repair.done", int(s.stats.get("bench:repair", 0)) >= 1 and v.bench.side._faults.text == "Nothing found.", v.bench.side._faults.text)
	v.library.keep_circuit()
	check("design.kept", s.designs.values().any(func(x: Dictionary) -> bool: return x["kind"] == "circuit"), "%d designs in the library" % s.designs.size())
	await rise()
	await stage_done(31)


# ------------------------------------------------------------------ 4: gates, sums, memory, a number that counts

func _phase_4() -> void:
	await prove("not", ElExamples.lay("not_gate"))
	await prove("half_adder", ElExamples.lay("half_adder"))
	await prove("full_adder", ElExamples.lay("full_adder"))
	var v: LabView = await sit(desk()) # the full adder becomes a chip of its own
	v.library.keep_chip()
	check("chip.designed", s.designs.values().any(func(x: Dictionary) -> bool: return x["kind"] == "chip"), v.library._note)
	await rise()
	await prove("adder_4", ElExamples.lay("adder_4"))
	await prove("register", ElExamples.lay("register"))
	await prove("counter", ElExamples.lay("counter"), func(h: ElHouse) -> String: return "the display shows %d" % ElProof.figure(h.c, 4))
	v = await sit(desk()) # screw 1 high for a moment: the counter begins at 0
	for up: int in [ElHouse.UPPER, ElHouse.WATCH]:
		var all: Array = (v.bench.side.lab()["in"] as Array).duplicate()
		all[0] = up
		v.bench.side.set_lab("in", all)
		await machines(1.0)
	await rise()
	var shown: Dictionary = {}
	for _i in 40:
		await machines(0.5)
		var run: ElHouse = w.sim.plant.boards.runs[desk()]
		shown[ElProof.figure(run.c, 4)] = true
	check("counter.shows", shown.size() >= 6, "figures seen on the bench: %s" % [shown.keys()])
	await stage_done(32)


# ------------------------------------------------------------------ 5: boards and chips by machine

## A clock of one gate that works a relay: an alarm light for the hall.
func _flasher() -> Dictionary:
	return ElExamples.build([["ic_schmitt", 0, "c 1 - . - . - . - . - . - +"], ["carbon_resistor", 14, "1 c"], ["electrolytic_capacitor", 1, "c -"], ["relay_board", 0, "1 - +"], ["carbon_resistor", 8, "1 l"], ["led", 0, "l -"]], "breadboard")


## The first board, by hand and into a housing. Returns its item.
func _first_board() -> String:
	await own("laminator")
	await make("copper_clad_board", 6)
	var v: LabView = await lay(_flasher())
	if not v.bench.side.lab()["on"]:
		v.bench.side.power()
	var seen: Dictionary = {}
	for _i in 60:
		await machines(0.2)
		seen[bool(v.bench.house().c.parts[3].get("in", false))] = true
	check("flasher.swings", seen.size() == 2, "the relay on the breadboard goes in and out")
	v.make_board()
	check("board.designed", v.page == "Circuit boards", v.bench.note)
	var id: String = v.boards.id
	v.boards.all_of_it()
	var rules: Array = Pcb.check(v.boards.d())
	v.boards.release()
	check("board.released", s.designs[id].get("ok", false) and rules.is_empty(), "%s: %d parts, %d faults" % [v.boards.note, v.boards.d()["parts"].size(), rules.size()])
	await rise()
	# the first one with drill, lacquer and soldering iron
	var item: String = "board_" + id
	await make(item, 1)
	check("board.by_hand", have(item) >= 1, "etched, drilled and soldered at the bench")
	var low: Vector2i = await build("control_transformer", 1, 8)
	await wire(e4(HOT), low, "insulated_cable")
	var box: Vector2i = await build("electronics_housing", 0, 9)
	await wire(low, box, "insulated_cable", 1, 0)
	var lamp: Vector2i = await build("factory_lamp", 0, 11)
	await wire(e4(HOT), box, "control_wire", 0, 16)
	await wire(box, lamp, "control_wire", 17, 0)
	await wire(e4(HOT), lamp, "control_wire", 1, 1)
	await make(item, 1) # out of the crate it was put into
	v = await sit(box)
	v.bench.take_up(item)
	check("board.in_housing", s.buildings[box].get("made", "") == item, v.bench.note)
	await rise()
	var most: Array = [0.0, INF]
	watch = func() -> void:
		most[0] = maxf(most[0], watts(lamp))
		most[1] = minf(most[1], watts(lamp))
	await machines(15.0)
	watch = Callable()
	check("board.works", most[0] > 20.0 and most[1] < 1.0, "the lamp flashes over K1: %.0f W and %.0f W; %s" % [most[0], most[1], why(box)])
	return item


func _phase_5() -> void:
	var done: Array = s.designs.keys().filter(func(x: String) -> bool: return s.designs[x]["kind"] == "board" and s.designs[x]["ok"])
	var item: String = "board_" + String(done[0]) if s.buildings.has(e4(Vector2i(0, 9))) and not done.is_empty() else await _first_board() # "5a" goes on where it was left
	# chips out of the machines
	for kind: String in ["wafer_furnace", "pattern_projector", "die_bonder", "packaging_press"]:
		await own(kind)
	await make("ic_comparator", 4)
	check("chips.packed", have("ic_comparator") >= 4, "out of logic wafers")
	await own("chip_tester")
	var chip: String = "chip_" + String(s.designs.keys().filter(func(x: String) -> bool: return s.designs[x]["kind"] == "chip")[0])
	await make(chip, 1)
	var legs: PackedStringArray = []
	for pin: String in Chips.pins_of(chip):
		legs.append("+" if pin == "VCC" else "-" if pin == "GND" else "." if pin == "NC" else pin.trim_prefix("P"))
	var tries: int = int(s.stats.get("bench:full_adder", 0))
	await prove("full_adder", ElExamples.build([[chip, 0, " ".join(legs)]], "breadboard"))
	check("chip.own_works", int(s.stats.get("bench:full_adder", 0)) == tries + 1, "one chip of my own does what three did: %s" % " ".join(legs))
	# the same board again, without a hand on it
	for kind: String in ["pcb_printer", "pcb_drill", "pcb_finisher", "component_placer", "reflow_oven", "board_tester"]:
		await own(kind)
	var made: int = int(s.stats.get("made:" + item, 0))
	await make(item, 3)
	check("board.by_machine", have(item) >= 3 and int(s.stats.get("made:" + item, 0)) >= made + 3, "%d boards through six machines" % (int(s.stats.get("made:" + item, 0)) - made))
	await stage_done(33)


# ------------------------------------------------------------------ 6: a computer

const SUM: String = "; Adds the numbers from 1 to 10 and shows the sum.
        LDA #0
        STA sum
        LDX #10
next:   TXA
        ADD sum
        STA sum
        DEX
        JNZ next
        LDA #'1'
        OUT 15
        LDA #'+'
        OUT 15
        LDA #'.'
        OUT 15
        OUT 15
        LDA #'+'
        OUT 15
        LDA #'1'
        OUT 15
        LDA #'0'
        OUT 15
        LDA #'='
        OUT 15
        LDA sum
        JSR print
        HLT
sum = 0x800
"


func _phase_6() -> void:
	await prove("alu", ElExamples.lay("alu"))
	await prove("memory", ElExamples.lay("memory"))
	await make("processor_chip", 1)
	await make("ram_chip", 1)
	await make("rom_chip", 1)
	check("chips.for_a_computer", have("processor_chip") > 0 and have("ram_chip") > 0 and have("rom_chip") > 0, "processor, memory, program memory")
	for id: String in ["processor_chip", "ram_chip", "rom_chip"]:
		kept[id] = int(kept.get(id, 0)) + 1
	await own("computer")
	var pc: Vector2i = e4(PLACES["computer"])
	for id: String in ["processor_chip", "ram_chip", "rom_chip"]:
		kept[id] = int(kept[id]) - 1
	var v: LabView = await sit(pc)
	for id: String in ["processor_chip", "ram_chip", "rom_chip"]:
		v.program._socket(ElWork.fit(s, s.buildings[pc], id))
	check("computer.fitted", ElComputer.missing(s.buildings[pc]) == "", v.program._said.text)
	await rise()
	await machines(3.0)
	await program(pc, SUM + ProgramBook.PRINT)
	await machines(5.0)
	var r: ElComputer = brain(pc)
	check("computer.computes", r.on and r.screen.contains("1+..+10=055"), "on the glass: %s; %.0f instructions" % [r.screen.c_escape(), r.cpu.of("count")])
	await stage_done(34)
