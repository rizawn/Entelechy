extends TestCase
## Electronics of Era IV on a breadboard: every example works as its text says, chips do what their names
## say in every combination, and what is wrong is found and explained.

const E: Array = ElExamples.SCREWS


class Rig extends RefCounted:
	## A board on a workbench, without the workbench.
	var d: Dictionary
	var n: Dictionary
	var c: ElCircuit = ElCircuit.new()
	var volts: float = 9.0

	func _init(design: Dictionary, v: float = 9.0, amps: float = 1.0) -> void:
		d = design
		volts = v
		n = Bread.nets(d, E.size())
		var s: PackedInt32Array = n["strip"]
		var ties: Array = [[ElParts.SOURCE, [s[0], s[1]], [v, 0.05, amps, 0.0, 0.0]], [ElParts.SOURCE, [s[14], s[15]], [0.0, 0.5, 0.0, 16.97, 50.0]], [ElParts.SOURCE, [s[16], s[1]], [0.0, 50.0, 0.0, 0.1, 50.0]]]
		for i in 12:
			ties.append([ElParts.R, [s[2 + i], s[1]], [1e7, 0.0]]) # looked at only
		c.setup(d["parts"], n["pins"], ties, n["count"])

	## Sets a screw: 0 or 1, -1 lets go.
	func put(screw: int, level: int) -> void:
		var s: PackedInt32Array = n["strip"]
		c.ties[2 + screw] = [ElParts.R, [s[1 + screw], s[1]], [1e7, 0.0]] if level < 0 else [ElParts.SOURCE, [s[1 + screw], s[1]], [volts * level, 100.0]]
		c.setup(d["parts"], n["pins"], c.ties, n["count"])

	func run(seconds: float) -> Rig:
		while seconds > 0.001:
			c.run(minf(0.1, seconds), 20000)
			seconds -= 0.1
		return self

	func at(screw: int) -> float:
		return c.volts(n["strip"][1 + screw]) - c.volts(n["strip"][1])

	func bit(screw: int) -> int:
		return 1 if at(screw) > volts * 0.7 else 0 if at(screw) < volts * 0.3 else 2

	func part(kind: String, nth: int = 0) -> int:
		for i in (d["parts"] as Array).size():
			if d["parts"][i]["k"] == kind:
				if nth == 0:
					return i
				nth -= 1
		return -1

	func amps(kind: String, nth: int = 0) -> float:
		return c.seen[part(kind, nth)]["a"]


func _rig(id: String, volts: float = 9.0, amps: float = 1.0) -> Rig:
	return Rig.new(ElExamples.lay(id), volts, amps)


func test_every_example_fits_and_is_clean() -> void:
	for id: String in ElExamples.ALL:
		var d: Dictionary = ElExamples.lay(id)
		if not check(not d.is_empty(), "%s fits on its board" % id):
			continue
		eq((d["parts"] as Array).size(), (ElExamples.ALL[id]["parts"] as Array).size(), "%s: every part is on it" % id)
		var again: Dictionary = Bread.read(JSON.parse_string(JSON.stringify(d)), E.size())
		eq((again["parts"] as Array).size(), (d["parts"] as Array).size(), "%s: parts survive a save" % id)
		eq((again["wires"] as Array).size(), (d["wires"] as Array).size(), "%s: wires survive a save" % id)
		var r: Rig = Rig.new(d).run(0.3)
		check(r.c.status == 0, "%s: %s" % [id, ElCircuit.STATUS[r.c.status]])
		for i in r.c.parts.size():
			check(not r.c.parts[i].get("burnt", false) and (id == "rectifier" or r.c.strain(i) < 1.1), "%s: part %d (%s) is asked for %.2f of what it stands" % [id, i, r.c.parts[i]["k"], r.c.strain(i)])


func test_simple_circuits() -> void:
	near(_rig("led").run(0.2).amps("led"), 0.0152, 0.001, "9 V over 470 ohm and a red diode")
	near(_rig("divider").run(0.1).at(1), 4.5, 0.02, "half the supply")
	near(_rig("zener").run(0.2).at(1), 5.1, 0.25, "a Zener diode holds its volts")
	var r: Rig = _rig("switch").run(0.1)
	check(r.amps("led") < 1e-5, "no light while the switch is open")
	r.c.parts[r.part("toggle_switch")]["on"] = true
	r.run(0.1)
	check(r.amps("led") > 0.012, "the transistor switches the lamp, %.1f mA" % (r.amps("led") * 1000.0))
	check(r.c.seen[r.part("toggle_switch")]["a"] < 0.0005, "with a fraction of its current")
	r = _rig("delay")
	r.c.parts[r.part("toggle_switch")]["on"] = true
	near(r.run(1.0).at(1) / 9.0 * 1.1, 0.63, 0.08, "two thirds after a second")
	r = _rig("rectifier").run(0.6)
	near(r.at(1), 9.0, 0.1, "regulated")
	near(_rig("amplifier").run(1.0).at(1), 4.8, 1.0, "the collector rests in the middle")


func test_analog_gain() -> void:
	var r: Rig = _rig("amplifier").run(2.0)
	r.c.run(0.1, 20000, 200, PackedInt32Array([r.n["strip"][2], r.n["strip"][16], r.n["strip"][1]]))
	var out: Vector2 = Vector2(1e9, -1e9)
	var into: Vector2 = Vector2(1e9, -1e9)
	for i in r.c.trace.size() / 3:
		var low: float = r.c.trace[3 * i + 2]
		out = Vector2(minf(out.x, r.c.trace[3 * i] - low), maxf(out.y, r.c.trace[3 * i] - low))
		into = Vector2(minf(into.x, r.c.trace[3 * i + 1] - low), maxf(into.y, r.c.trace[3 * i + 1] - low))
	near((out.y - out.x) / (into.y - into.x), 4.57, 0.4, "gain of one transistor: 4.7 k over 1 k and its own 28 ohm")
	r = _rig("sensor_amplifier")
	r.c.ties[3] = [ElParts.SOURCE, [r.n["strip"][2], r.n["strip"][1]], [0.4, 1000.0]]
	r.c.setup(r.d["parts"], r.n["pins"], r.c.ties, r.n["count"])
	check(r.run(0.5).at(2) > 1.0, "a small signal grows: %.2f V" % r.at(2))


func test_proofs_accept_what_works_and_nothing_else() -> void:
	var good: Dictionary = {"lamp": ["led"], "supply": ["rectifier"], "amplifier": ["amplifier"], "converter": ["thermometer"], "switch": ["switch"], "clock": ["blinker", "rc_clock", "timer"], "not": ["not_gate", "cmos_not"],
		"half_adder": ["half_adder"], "full_adder": ["full_adder"], "adder_4": ["adder_4"], "register": ["register"], "counter": ["counter"], "alu": ["alu"], "memory": ["memory"]}
	eq(good.keys(), ElProof.TASKS.keys(), "every task is tried")
	for id: String in good:
		for x: String in good[id]:
			eq(ElProof.of(id, ElExamples.lay(x)), "", "%s proves %s" % [x, id])
		for x: String in ["divider", "nand_gate", "relay_driver"]:
			check(ElProof.of(id, ElExamples.lay(x)) != "", "%s is not a %s" % [x, id])
		check(ElProof.of(id, Bread.fresh("breadboard")) != "", "an empty board is not a %s" % id)
	for x: Array in [["half_adder", "full_adder"], ["full_adder", "half_adder"], ["register", "memory"], ["memory", "register"], ["clock", "counter"], ["supply", "zener"]]:
		check(ElProof.of(x[0], ElExamples.lay(x[1])) != "", "%s is not a %s" % [x[1], x[0]])
	var sides: Dictionary = ElProof.sides(ElExamples.lay("full_adder"))
	eq(sides, {"in": [1, 2, 3], "out": [4, 5]}, "it sees which screws go in and which come out")
	var rows: Array = ElProof.table(ElExamples.lay("full_adder"), sides["in"], sides["out"])
	eq(rows.map(func(r: Array) -> int: return int(r[1][0]) + 2 * int(r[1][1])), [0, 1, 1, 2, 1, 2, 2, 3], "and draws its table")


func test_oscillators() -> void:
	for x: Array in [["timer", 1, 1.4 / ((10e3 + 2 * 47e3) * 1e-5), 0.25], ["rc_clock", 1, 1.0 / (2 * 0.6931 * 100e3 * 1e-6), 0.25]]:
		var r: Rig = _rig(x[0]).run(3.0)
		var turns: int = 0
		var was: int = r.bit(x[1])
		for _i in 600:
			r.c.run(0.01, 20000)
			var now: int = r.bit(x[1])
			turns += int(now == 1 and was == 0)
			was = now if now < 2 else was
		near(turns / 6.0, x[2], x[2] * x[3], "%s swings as often as it should" % x[0])
	var r: Rig = _rig("blinker").run(1.0)
	var lit: Array = [0, 0]
	for _i in 40:
		r.c.run(0.05, 20000)
		for k in 2:
			lit[k] += int(r.amps("led", k) > 0.005)
	check(lit[0] > 5 and lit[1] > 5 and lit[0] < 36 and lit[1] < 36, "both lamps blink in turn: %s of 40" % str(lit))


func _table(id: String, ins: Array, outs: Array, want: Callable, volts: float = 5.0) -> void:
	var r: Rig = _rig(id, volts)
	for x in 1 << ins.size():
		for i in ins.size():
			r.c.ties[2 + ins[i]] = [ElParts.SOURCE, [r.n["strip"][1 + ins[i]], r.n["strip"][1]], [volts * (x >> i & 1), 100.0]]
		r.c.setup(r.d["parts"], r.n["pins"], r.c.ties, r.n["count"])
		r.run(0.1)
		var got: int = 0
		for i in outs.size():
			got |= r.bit(outs[i]) << i
		eq(got, want.call(x), "%s with %s" % [id, String.num_int64(x, 2)])


func test_gates_from_transistors() -> void:
	for volts: float in [5.0, 9.0, 12.0]:
		_table("not_gate", [1], [2], func(x: int) -> int: return 1 - x, volts)
		_table("nand_gate", [1, 2], [3], func(x: int) -> int: return int(x != 3), volts)
		_table("cmos_not", [1], [2], func(x: int) -> int: return 1 - x, volts)
	var r: Rig = _rig("cmos_not", 5.0)
	r.put(1, 1)
	r.run(0.2)
	check(absf(r.c.tie_seen[0]["w"]) < 1e-4, "it rests without current: %.7f W" % r.c.tie_seen[0]["w"])


func test_adders() -> void:
	_table("half_adder", [1, 2], [3, 4], func(x: int) -> int: return (x & 1) + (x >> 1))
	_table("full_adder", [1, 2, 3], [4, 5], func(x: int) -> int: return (x & 1) + (x >> 1 & 1) + (x >> 2))
	_table("adder_4", [1, 2, 3, 4, 5, 6, 7, 8], [9, 10, 11, 12], func(x: int) -> int: return ((x & 15) + (x >> 4)) & 15)


func test_what_remembers() -> void:
	var r: Rig = _rig("register", 5.0)
	for x: int in [5, 10, 0, 15, 6]:
		for i in 4:
			r.put(1 + i, x >> i & 1)
		r.put(5, 0)
		r.run(0.1)
		r.put(5, 1)
		r.run(0.1)
		for i in 4:
			r.put(1 + i, 1 - (x >> i & 1))
		r.run(0.1)
		eq(range(4).reduce(func(s: int, i: int) -> int: return s | r.bit(6 + i) << i, 0), x, "it keeps %d when its inputs have moved on" % x)
	r = _rig("counter", 5.0)
	r.put(1, 1)
	r.run(0.2)
	r.put(1, 0)
	r.run(2.3) # 2 Hz
	var k: int = r.part("ic_decade")
	var now: int = range(4).reduce(func(s: int, i: int) -> int: return s | r.c.level(k, "Q%d" % i) << i, 0)
	check(now in [4, 5], "counts with its clock: %d after two seconds" % now)
	var seg: int = r.part("ic_display_decoder")
	var lit: String = ""
	for x: String in ["a", "b", "c", "d", "e", "f", "g"]:
		lit += x if r.c.level(seg, x) == 1 else ""
	eq(lit, Chips.DIGITS[now], "and the figure shows it")


func test_sensors_relays_and_motors() -> void:
	var r: Rig = _rig("thermometer", 5.0)
	var was: int = 99
	for t: float in [0.0, 27.0, 60.0, 100.0]:
		r.c.env["temp"] = t
		r.run(0.2)
		var k: int = r.part("ic_adc")
		var now: int = range(4).reduce(func(s: int, i: int) -> int: return s | r.c.level(k, "D%d" % i) << i, 0)
		var share: float = 10000.0 / (10000.0 + ElParts.ntc(t))
		eq(now, mini(int(share * 16.0), 15), "converter at %d degrees" % int(t))
		check(now != was, "another number than before")
		was = now
	r = _rig("relay_driver", 12.0)
	r.put(1, 0)
	r.run(0.2)
	eq(r.bit(2), 0, "relay at rest")
	r.put(1, 1)
	r.run(0.2)
	eq(r.bit(2), 1, "relay worked by a signal")
	r = _rig("motor_control", 24.0, 3.0)
	for x: Array in [[1, 0, 1.0], [0, 1, -1.0], [0, 0, 0.0]]:
		r.put(1, x[0])
		r.put(2, x[1])
		r.run(3.0)
		var speed: float = float(r.c.parts[r.part("bench_motor")].get("speed", 0.0))
		check(absf(speed) < 0.15 if x[2] == 0.0 else speed * x[2] > 0.5, "motor with %s: %.2f" % [str(x), speed])


func test_a_controller() -> void:
	var r: Rig = _rig("controller", 5.0)
	var seen: Array = [0, 0]
	var most: float = 0.0
	var least: float = 1.0
	for _i in 40:
		r.run(0.1)
		seen[int(r.amps("led") > 0.003)] += 1
		most = maxf(most, r.amps("led", 1))
		least = minf(least, r.amps("led", 1))
	check(seen[0] > 12 and seen[1] > 12, "P0 blinks: %s of 40" % str(seen))
	check(most > 0.004 and least < 0.002, "P6 is turned up and down by pulses: %.4f to %.4f A" % [least, most])
	var cpu: Processor = r.c.processors[0]
	eq(cpu.stopped(), 0, "it runs")
	r.c.tie(0, [0.0])
	r.run(0.3)
	eq(cpu.of("cycles"), 0.0, "without current it forgets")
	r.c.tie(0, [5.0])
	r.run(0.5)
	check(cpu.of("cycles") > 1000.0, "and starts again")


func test_what_is_wrong_is_said() -> void:
	var d: Dictionary = ElExamples.lay("led")
	d["parts"][1]["h2"] = d["parts"][1]["h"]
	d["parts"][1]["h"] = Bread.legs(ElExamples.lay("led")["parts"][1])[1]
	_says(d, 9.0, "wrong way round", "a lamp turned round")
	d = ElExamples.build([["led", 0, "+ -"]], "breadboard_small")
	var r: Rig = Rig.new(d, 9.0, 1.0).run(3.0)
	check(r.c.parts[0].get("burnt", false), "without a resistor it burns out")
	check(" ".join(ElFaults.of(r.c)).contains("burnt out"), "and that is said")
	eq(r.c.status, 0, "the rest of the circuit goes on")
	near(r.c.tie_seen[0]["a"], 0.0, 1e-3, "and nothing flows through it any more")
	_says(ElExamples.build([["power_resistor", 0, "+ -"]], "breadboard_small"), 9.0, "all it can", "short circuit")
	_says(ElExamples.build([["electrolytic_capacitor", 3, "- +"]], "breadboard_small"), 5.0, "minus side", "capacitor turned round")
	_says(ElExamples.build([["ic_nand", 0, ". 1 2 . . . - . . . . . . +"]], "breadboard_small"), 5.0, "floats", "an open input")
	_says(ElExamples.build([["ic_nand", 0, "1 2 3 . . . . . . . . . . +"]], "breadboard_small"), 5.0, "no supply", "a chip without its minus")
	_says(ElExamples.build([["ic_inverter", 0, "+ 1 - 1 . . - . . . . . . +"]], "breadboard_small"), 5.0, "against each other", "two outputs on one line")
	_says(ElExamples.build([["ic_nand", 0, "+ + 1 . . . + . . . . . . -"]], "breadboard_small"), 5.0, "wrong way round", "a chip turned round")
	_says(ElExamples.build([["carbon_resistor", 6, "+ ."]], "breadboard_small"), 5.0, "nothing is joined", "a leg in the air")
	_says(ElExamples.build([["carbon_resistor", 0, "+ -"]], "breadboard_small"), 9.0, "overloaded", "8 W in a quarter-watt resistor")


func _says(d: Dictionary, volts: float, words: String, what: String) -> void:
	var r: Rig = Rig.new(d, volts, 2.0).run(0.1)
	var all: String = "; ".join(ElFaults.of(r.c, PackedInt32Array([r.n["strip"][0], r.n["strip"][1]])))
	check(all.contains(words), "%s: \"%s\" says \"%s\"" % [what, all, words])


func test_adding_a_wire_keeps_what_runs() -> void:
	var r: Rig = _rig("counter", 5.0)
	r.put(1, 1)
	r.run(0.2)
	r.put(1, 0)
	r.run(1.6)
	var k: int = r.part("ic_decade")
	var q: Callable = func() -> int: return range(4).reduce(func(s: int, i: int) -> int: return s | r.c.bit(k, "Q%d" % i) << i, 0)
	var was: int = q.call()
	check(was in [2, 3, 4], "it has counted: %d" % was)
	r.d["parts"].append({"k": "carbon_resistor", "h": Bread.hole(2, 61), "h2": Bread.hole(7, 61), "set": 3})
	r.n = Bread.nets(r.d, E.size())
	r.c.setup(r.d["parts"], r.n["pins"], r.c.ties, r.n["count"])
	eq(q.call(), was, "another part on the board, the count stays")
	var kept: String = r.c.keep()
	var other: Rig = Rig.new(Bread.read(JSON.parse_string(JSON.stringify(r.d)), E.size()), 5.0)
	other.c.restore(kept)
	eq(other.c.state.size(), r.c.state.size(), "a saved state fits")
	other.c.restore("nonsense")
	eq(range(4).reduce(func(s: int, i: int) -> int: return s | other.c.bit(k, "Q%d" % i) << i, 0), was, "the count is there after loading")


## Whatever is built or set anywhere lays every board out anew. No board may notice.
func test_a_change_elsewhere_leaves_memories_alone() -> void:
	for id: String in ElExamples.ALL:
		var r: Rig = _rig(id, 5.0).run(0.3)
		var was: PackedFloat64Array = r.c.state
		r.c.setup(r.d["parts"], r.n["pins"], r.c.ties, r.n["count"])
		var nodes: int = 1 + r.c._elements
		var other: Array = range(1, was.size() - r.c._chips.size()).filter(func(i: int) -> bool:
			var loose: bool = i > r.c._first[-1] and i < nodes or i >= nodes and i < nodes + r.c._outer and not r.c.pins.any(func(on: PackedInt32Array) -> bool: return on.has(i - nodes))
			return was[i] != r.c.state[i] and not loose) # what hangs on the screws starts anew, it has no memory
		eq(other.size(), 0, "%s: %d of %d numbers are others after it, the first is %s" % [id, other.size(), was.size(), str(other).left(20)])
	# two NAND gates that hold each other: S and R rest high
	var names: PackedStringArray = ElParts.pins("ic_nand")
	var on: Dictionary = {"VCC": 0, "GND": 1, "1A": 2, "1B": 5, "1Y": 4, "2A": 3, "2B": 4, "2Y": 5}
	var pins: Array = [Array(names).map(func(n: String) -> int: return on.get(n, 1 if n.ends_with("A") or n.ends_with("B") else 6 + names.find(n)))]
	var parts: Array = [{"k": "ic_nand"}]
	var c: ElCircuit = ElCircuit.new()
	var set_: Callable = func(s_: float, r_: float) -> void:
		c.setup(parts, pins, [[ElParts.SOURCE, [0, 1], [5.0, 0.05, 1.0, 0.0, 0.0]], [ElParts.SOURCE, [2, 1], [s_, 100.0]], [ElParts.SOURCE, [3, 1], [r_, 100.0]]], 6 + names.size())
		c.run(0.05, 20000)
	for turn in 4:
		var high: bool = turn % 2 == 0
		set_.call(0.0 if high else 5.0, 5.0 if high else 0.0)
		for _i in 3:
			set_.call(5.0, 5.0)
		near(c.volts(4) - c.volts(1), 5.0 if high else 0.0, 0.3, "the latch still holds what it was told")
		near(c.volts(5) - c.volts(1), 0.0 if high else 5.0, 0.3, "and so does its other side")
