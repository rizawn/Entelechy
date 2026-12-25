extends "res://tests/era3_case.gd"
## Things of Era IV at work with others, which no other suite shows one by one: components in a circuit that needs just
## them, sensors at a machine that changes, instruments on a circuit that runs. What was seen goes into the audit.

const Rig: GDScript = preload("res://tests/test_era4_circuits.gd").Rig


func _circuit(list: Array, volts: float = 9.0, board: String = "breadboard_large") -> RefCounted:
	var d: Dictionary = ElExamples.build(list, board)
	check(not d.is_empty(), "%s fits on a %s" % [list[0][0], board])
	return Rig.new(d, volts)


func test_resistors_diodes_and_coils() -> void:
	var r: RefCounted = _circuit([["trimmer_resistor", 6, "+ 1"], ["carbon_resistor", 10, "1 -"]], 10.0)
	r.run(0.2)
	var half: float = r.at(1)
	r.c.parts[0]["set"] = 9 # turned up to 100 kilohm while it runs
	r.c.setup(r.d["parts"], r.n["pins"], r.c.ties, r.n["count"])
	r.run(0.2)
	note("together", "trimmer_resistor", absf(half - 5.0) < 0.3 and r.at(1) < 1.1, "a divider gives %.2f V, turned up %.2f" % [half, r.at(1)])
	r = _circuit([["board_transformer", 0, "~1 ~2 a b"], ["rectifier_diode", 0, "a 1"], ["rectifier_diode", 0, "b 1"], ["rectifier_diode", 0, "- a"], ["rectifier_diode", 0, "- b"],
		["reservoir_capacitor", 0, "1 -"], ["carbon_resistor", 7, "1 -"]])
	r.run(1.5)
	var top: float = ElParts.of("board_transformer")["ratio"] * 16.97 # the bench gives 12 V
	note("together", "board_transformer", r.at(1) > top - 2.5 and r.at(1) < top, "12 V alternating become %.1f V direct, at most %.1f" % [r.at(1), top])
	var held: Array = []
	for v: float in [9.0, 15.0]:
		r = Rig.new(ElExamples.lay("zener"), v)
		r.run(0.2)
		held.append(r.at(1))
	note("together", "zener_diode", absf(held[0] - 5.1) < 0.3 and absf(held[1] - held[0]) < 0.35, "from 9 and from 15 V: %.2f and %.2f" % held)


func test_transistors_switch() -> void:
	var r: RefCounted = _circuit([["pnp_transistor", 0, "b 1 +"], ["carbon_resistor", 10, "2 b"], ["carbon_resistor", 6, "1 a"], ["led", 0, "a -"]])
	var seen: Array = []
	for level: int in [0, 1]:
		r.put(2, level)
		r.run(0.2)
		seen.append(r.amps("led"))
	note("together", "pnp_transistor", seen[0] > 0.01 and seen[1] < 0.0005, "the lamp behind it: %.4f A, then %.4f" % seen)
	r = Rig.new(ElExamples.lay("cmos_not"))
	seen = []
	for level: int in [0, 1]:
		r.put(1, level)
		r.run(0.2)
		seen.append(r.bit(2))
	for id: String in ["pmos_transistor", "nmos_transistor"]:
		note("together", id, seen == [1, 0], "a NOT of two MOSFETs: %s" % str(seen))
	r = Rig.new(ElExamples.lay("motor_control"), 24.0, 3.0)
	r.put(1, 1)
	r.put(2, 0)
	r.run(3.0)
	var speed: float = r.c.parts[r.part("bench_motor")].get("speed", 0.0)
	r.put(1, 0)
	r.put(2, 1)
	r.run(4.0)
	note("together", "motor_bridge", speed > 0.5 and float(r.c.parts[r.part("bench_motor")].get("speed", 0.0)) < -0.5, "a motor one way and back")


func test_drivers_and_relays() -> void:
	var r: RefCounted = _circuit([["line_driver", 0, "1 - - - - . . . c +"], ["signal_relay", 0, "+ + . 2 . c"], ["carbon_resistor", 10, "2 -"]], 12.0)
	var seen: Array = []
	for level: int in [0, 1, 0]:
		r.put(1, level)
		r.run(0.3)
		seen.append(r.bit(2))
	for id: String in ["line_driver", "signal_relay"]:
		note("together", id, seen == [0, 1, 0], "the driver works the relay, its contact screw 2: %s" % str(seen))


func test_a_finger_a_counter_and_two_figures() -> void:
	var r: RefCounted = _circuit([["pulse_button", 0, "- . k +"], ["ic_counter", 0, "k 1 + - - - - - - . 5 4 3 2 . +"], ["binary_display", 0, "2 3 4 5 - - - - - +"], ["carbon_resistor", 13, "1 -"]], 5.0)
	r.put(1, 1)
	r.run(0.2)
	r.put(1, -1)
	r.run(0.2)
	var button: Dictionary = r.c.parts[r.part("pulse_button")]
	var figures: Array = []
	for _i in 5:
		figures.append(_figure(r))
		button["push"] = 0.2
		r.run(0.6)
	figures.append(_figure(r))
	for id: String in ["pulse_button", "binary_display"]:
		note("together", id, figures == [0, 1, 2, 3, 4, 5], "one more for each press: %s" % str(figures))


## The number at the pins of a two-figure display.
func _figure(r: RefCounted) -> int:
	var k: int = r.part("binary_display")
	return range(8).reduce(func(sum: int, i: int) -> int: return sum | maxi(r.c.level(k, "D%d" % i), 0) << i, 0)


func test_signs_and_volts_out_of_bits() -> void:
	var r: RefCounted = _circuit([["character_display", 0, "1 2 3 4 5 6 7 - 8 9 10 . . . . +"]], 5.0)
	for level: int in [1, 0]: # what remembers knows nothing before it was set back
		r.put(10, level)
		r.run(0.2)
	for sign_: String in ["O", "K"]:
		for i in 8:
			r.put(i + 1, sign_.unicode_at(0) >> i & 1)
		r.put(9, 0)
		r.run(0.2)
		r.put(9, 1)
		r.run(0.2)
	note("together", "character_display", String(r.c.texts.get(0, "")).strip_edges() == "OK", "it shows \"%s\"" % r.c.texts.get(0, ""))
	r = _circuit([["ic_dac", 0, "1 2 3 4 5 - 6 7 8 . o +"], ["operational_amplifier", 0, "9 9 o - . . . +"], ["carbon_resistor", 10, "9 -"]], 10.0)
	var off: float = 0.0
	for x: int in [16, 64, 128, 170]:
		for i in 8:
			r.put(i + 1, x >> i & 1)
		r.run(0.2)
		off = maxf(off, absf(r.at(9) - 10.0 * x / 256.0))
	note("together", "ic_dac", off < 0.15, "through an amplifier no more than %.3f V beside the number" % off)


## An adder, a register behind it and its lamps on one board: too much for any of the smaller ones.
func test_the_largest_breadboard() -> void:
	var list: Array = [["ic_adder", 0, "1 5 2 6 3 7 - - . 4 8 a b c d +"], ["ic_register", 0, "a b c d 9 + - - + h g f e +"], ["led_array", 0, "e f g h - . . . . ."]]
	for i in 9:
		list.append(["carbon_resistor", 13, "%d -" % (i + 1)])
	for i in 12:
		list.append(["film_capacitor", 0, "+ -"])
	check(ElExamples.build(list, "breadboard").is_empty(), "no room on the middle one")
	var r: RefCounted = _circuit(list, 5.0, "breadboard_lab")
	for i in 4:
		r.put(i + 1, 6 >> i & 1)
		r.put(i + 5, 7 >> i & 1)
	for level: int in [0, 1]:
		r.put(9, level)
		r.run(0.2)
	var k: int = r.part("ic_register")
	var kept: int = range(4).reduce(func(sum: int, i: int) -> int: return sum | maxi(r.c.level(k, "Q%d" % i), 0) << i, 0)
	note("together", "breadboard_lab", kept == 13, "6 and 7 added and kept: %d" % kept)


## Each sensor stands at a machine and feeds a controller. Its reading, the volts at the post and the byte the program
## sees have to follow what the machine does.
func test_sensors_follow_their_machines() -> void:
	_pad(-8, -3, 12, 8)
	var g: Vector2i = _mains("alternator")
	var k: Vector2i = _put("sensor_controller", 0, 4)
	_cable(_full(_put("battery_bank", -3, 4), 0.9), k)
	var knife: Vector2i = _put("knife_switch", 0, 0)
	var lamp: Vector2i = _put("arc_floodlight", 4, 0)
	_cable(g, knife, "reinforced_cable")
	_cable(knife, lamp, "reinforced_cable", 1, 0)
	var pump: Vector2i = _put("electric_pump", 8, 4)
	_cable(lamp, pump, "reinforced_cable")
	var from: Vector2i = _put("water_tank", 7, 4)
	_put("water_tank", 9, 4)
	s.buildings[from]["water"] = 200.0
	var crate: Vector2i = _put("electric_conveyor", 4, 6)
	var at: Dictionary = {"voltage_sensor": [Vector2i(4, 1), lamp], "current_sensor": [Vector2i(5, 0), lamp], "speed_sensor": [Vector2i(8, 5), pump], "flow_sensor": [Vector2i(8, 3), pump],
		"position_sensor": [Vector2i(0, 1), knife], "proximity_sensor": [Vector2i(4, 5), crate]}
	for on: bool in [false, true]:
		bm.configure(knife, "on", on)
		if on:
			sim.logistics.give(crate, "gravel", crate + Vector2i(-1, 0))
		for id: String in at:
			var f: Vector2i = at[id][0]
			if not s.buildings.has(f):
				_put(id, f.x, f.y)
				for r in 4:
					if BuildingDB.dir_of(r + 2) == at[id][1] - f:
						bm.configure(f, "rot", r)
				if id in ["voltage_sensor", "speed_sensor"]:
					bm.configure(f, "set", 0)
			for other: String in at: # one at a time on the same post
				if s.buildings.has(at[other][0]):
					bm.configure(at[other][0], "links", null)
			_cable(f, k, "sensor_cable")
			_go(4.0 if on and id == "voltage_sensor" else 1.0)
			var b: Dictionary = s.buildings[f]
			var share: float = ElSensors.value(sim.plant, at[id][1], BuildingDB.INFO[id]["reads"]) / ElSensors.full(id, b)
			var volts: float = _part(k).posts[0].volts
			var byte: float = ElSensors.from_byte(int((sim.plant.boards.runs[k] as ElBrain).cpu.m[Processor.IN + 2]), 1.0)
			var right: bool = ElSensors.target(sim.plant, f, b) == at[id][1] and (share > 0.02) == on and absf(volts - ElSensors.volts_for(share)) < 0.35 and absf(byte - clampf(share, 0.0, 1.0)) < 0.06
			note("together", id, right, "%s: %.3f of its scale, %.2f V at the post, the program reads %.3f; %s" % ["on" if on else "off", share, volts, byte, ElSensors.text(sim.plant, f, b)])


## Instruments read a circuit on a bench in the world; the screens around them are looked at by lab_check.gd.
func test_instruments_on_a_running_circuit() -> void:
	_pad(-8, -3, 8, 6)
	var g: Vector2i = _mains("alternator")
	var w: Vector2i = _put("electronics_workbench", 3, 0)
	_cable(g, w)
	bm.configure(w, "tools", ["lab_supply", "frequency_counter", "logic_analyzer", "component_tester"])
	bm.configure(w, "bread", ElExamples.build([["ic_timer", 0, "- c 1 + . c d +"], ["carbon_resistor", 10, "+ d"], ["carbon_resistor", 11, "d c"], ["electrolytic_capacitor", 0, "c -"],
		["ic_counter", 0, "1 6 + - - - - - - . 5 4 3 2 . +"], ["carbon_resistor", 13, "6 -"]], "breadboard_large"))
	bm.configure(w, "lab", ElHouse.LAB.duplicate(true).merged({"on": true, "volts": 9.0}, true))
	_go(1.0)
	var h: ElHouse = sim.plant.boards.runs[w]
	for up: int in [ElHouse.UPPER, ElHouse.WATCH]: # sets the counter back
		s.buildings[w]["lab"]["in"][5] = up
		h.wake()
		_go(0.6)
	h.listen(PackedInt32Array([2, 3, 4, 5, 6].map(func(n: int) -> int: return h.strip[n])))
	_go(4.0)
	var hz: float = Instruments.hertz(h.traces[0])
	var second: float = Instruments.hertz(h.traces[1])
	note("together", "frequency_counter", hz > 5.0 and absf(second * 2.0 - hz) < hz * 0.1, "the clock %.2f Hz, the first place of the counter %.2f" % [hz, second])
	var numbers: Array = []
	for i in h.traces[1].size():
		var x: int = range(4).reduce(func(sum: int, k: int) -> int: return sum | int(h.traces[k + 1][i] > 4.5) << k, 0)
		if numbers.is_empty() or numbers[-1] != x:
			numbers.append(x)
	numbers = numbers.slice(1, -1)
	var steps: int = 0
	for i in range(1, numbers.size()):
		steps += int(numbers[i] == (numbers[i - 1] + 1) % 16)
	note("together", "logic_analyzer", numbers.size() > 10 and steps == numbers.size() - 1, "four lines as one number: %s" % str(numbers).left(120))
	var bread: Dictionary = ElExamples.lay("half_adder")
	var sides: Dictionary = ElProof.sides(bread)
	var rows: Array = ElProof.table(bread, sides["in"], sides["out"])
	note("together", "component_tester", sides == {"in": [1, 2], "out": [3, 4]} and rows == [[0, [0, 0]], [1, [1, 0]], [2, [1, 0]], [3, [0, 1]]], "the table of a half adder: %s %s" % [sides, rows])
	# the probe in the hand, at a housing with one screw high and one low
	var house: Vector2i = _put("electronics_housing", 3, 4)
	_cable(_full(_put("battery_bank", 0, 4), 0.9), house)
	bm.configure(house, "bread", ElExamples.build([["carbon_resistor", 7, "+ 1"], ["carbon_resistor", 7, "2 -"]], "breadboard"))
	var ways: Array = EraThree.ways_of("sensor_controller", 1)
	var other: Vector2i = _put("sensor_controller", 6, 4)
	for n: String in ["1", "2"]:
		_cable(house, other, "control_wire", EraThree.ways_of("electronics_housing", 1).find_custom(func(x: Array) -> bool: return x[0] == n), ways.find_custom(func(x: Array) -> bool: return x[0] == n))
	_go(1.0)
	var said: String = ElText.probe(sim.plant, house)
	note("together", "logic_probe", ElText.tool(house, s.buildings[house], "logic_probe") == "probe" and said.contains("1 high") and said.contains("2 low"), said)
	# the first board of every workshop, in a housing with current and without
	var glow: Vector2i = _put("electronics_housing", 3, 6)
	s.inventory.add("board_" + Designs.PRACTICE, 1)
	eq(ElWork.lay_board(s, s.buildings[glow], "board_" + Designs.PRACTICE), "", "the practice board goes into a housing")
	bm.buildings_changed.emit()
	_go(0.5)
	var dark: bool = sim.plant.boards.runs.get(glow) == null or not (sim.plant.boards.runs[glow] as ElHouse).fed()
	_cable(Vector2i(0, 4), glow)
	_go(1.0)
	var run: ElHouse = sim.plant.boards.runs[glow]
	var amps: float = run.c.seen[run.c.parts.find_custom(func(x: Dictionary) -> bool: return x["k"] == "led")]["a"]
	note("together", "board_" + Designs.PRACTICE, dark and amps > 0.005 and amps < 0.04, "its lamp takes %.4f A" % amps)
	_balanced("instruments")
