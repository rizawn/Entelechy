class_name ElCircuit
extends RefCounted
## One electronic board while it runs: the parts and the nodes their pins stand on, as rows of numbers for the
## native solver, and what comes back. A breadboard, a drawing and a made board all end up here.
##
## Relays, motors, controllers and displays change what the solver sees between its calls. A board that has one of
## them runs in steps of 10 ms, any other in steps of 100 ms.

const STATUS: PackedStringArray = ["", "too many parts for one board", "a value that cannot be", "no solution: this circuit contradicts itself", "faster than the simulation can follow", "gates chase each other in a circle"]
const FINE: float = 0.01
const LIVE: PackedStringArray = ["ntc", "ldr", "pd", "relay", "bridge", "module", "three", "pot", "r", "dip"] # their numbers may change while the board runs
const STEPPED: PackedStringArray = ["relay", "bridge", "module"]
const DRIVES: int = 1 | 1 << 2 # a memory gate that holds a high; a low is 0
const BURN: float = 2.0 # s at twice the allowed heat

var cool: PackedFloat32Array = [] # how much more heat each part stands on its board, 1 where nothing is said
var parts: Array = [] # {k, set, ...} the records of the design; what a part remembers is written into them
var pins: Array = [] # PackedInt32Array of nodes for each part
var ties: Array = [] # [native kind, [nodes], [values]] from the housing: supplies, probes, posts
var env: Dictionary = {"temp": 20.0, "light": 0.0}
var state: PackedFloat64Array = []
var status: int = 0
var seen: Array = [] # for each part {v, a, peak, w, rms}: means of the last run
var tie_seen: Array = [] # the same for each tie
var solves: int = 0
var behind: float = 0.0 # share of the last run that was not reached
var trace: PackedFloat64Array = []
var processors: Dictionary = {} # part index -> Processor
var texts: Dictionary = {} # part index -> what a character display shows

var _a: PackedFloat64Array = []
var _laid: Array = [] # the parts as they were when it was laid out: the design may have grown since
var _first: PackedInt32Array = [] # first element of each part, one more at the end
var _chip_of: Dictionary = {} # part index -> index among the chips
var _chips: Array = [] # [part, spec, first gate, first pin]
var _nodes: int = 0
var _outer: int = 0 # nodes without those inside parts
var _elements: int = 0
var _gates: int = 0
var _pins: int = 0
var _fine: bool = false
var restless: bool = false # something on it goes on by itself even when no voltage changes
var _last: Dictionary = {} # part index -> pin levels a step ago
var _due: Dictionary = {} # part index -> what the pulses of a controller still owe


## Lays the board out for the solver. Nodes are numbers from 0; every pin has one.
func setup(p: Array, on: Array, extra: Array, nodes: int) -> void:
	var old: ElCircuit = null
	if not state.is_empty():
		old = ElCircuit.new()
		for f: String in ["_laid", "pins", "state", "_first", "_chip_of", "_chips", "_nodes", "_elements", "_gates", "_pins"]:
			old.set(f, get(f))
	parts = p
	_laid = p.duplicate()
	pins = on
	ties = extra
	_nodes = nodes
	_outer = nodes
	var rows: Array = []
	var chips: Array = []
	var ports: Array = []
	var clocks: Array = []
	var gates: Array = []
	var gate_pins: PackedFloat64Array = []
	var wires: int = 0
	_first = []
	_chip_of = {}
	_chips = []
	_fine = false
	restless = false
	for i in parts.size():
		var kind: String = parts[i]["k"]
		var e: Dictionary = ElParts.of(kind)
		_first.append(rows.size())
		var inner: int = _nodes
		for m: Array in ElParts.model(kind, parts[i], i, env):
			rows.append(_row(m, pins[i], inner))
			for n: int in m[1]:
				_nodes = maxi(_nodes, inner + n - ElParts.INNER + 1 if n >= ElParts.INNER else 0)
		_fine = _fine or STEPPED.has(e["as"]) or kind in ["microcontroller", "character_display"] or (e["as"] == "three" and (e["el"].has("coil") or e["el"]["type"] == "dc_motor"))
		restless = restless or kind in ["microcontroller", "character_display"] or (e["as"] == "three" and e["el"]["type"] in ["dc_motor", "battery"])
		if e["as"] != "chip" or parts[i].get("burnt", false):
			continue
		var s: Dictionary = Chips.spec(e["chip"])
		var names: Array = e["pins"]
		_chip_of[i] = _chips.size()
		_chips.append([i, s, gates.size(), ports.size(), clocks.size() if s["clock"] >= 0 else -1])
		var node_of: Callable = func(name: String) -> int:
			return inner + name.substr(1).to_int() if name.begins_with("#") else pins[i][names.find(name)]
		var in_at: int = ports.size()
		for x: Array in s["in"]:
			ports.append([node_of.call(x[0]), wires + x[1], x[2], x[3], x[4]])
		var out_at: int = ports.size()
		for x: Array in s["out"]:
			ports.append([node_of.call(x[0]), wires + x[1], 0.3, 0.7, 0])
		if e.has("ladder"):
			rows.append_array(_ladder(inner, pins[i][names.find("OUT")], pins[i][names.find("GND")]))
			_nodes = inner + 15
		chips.append([pins[i][names.find("VCC")], pins[i][names.find("GND")], in_at, (s["in"] as Array).size(), out_at, (s["out"] as Array).size(), gates.size(), (s["gates"] as Array).size(),
			Chips.LEAST, s["ohm"], ElChips.idle(e["chip"]), 1e-6])
		if s["clock"] >= 0:
			clocks.append([_chip_of[i], wires + s["clock"], ElParts.value(kind, parts[i], i)])
		for g: Array in s["gates"]:
			gates.append([g[0], gate_pins.size(), (g[1] as Array).size(), wires + g[2], 20 if g[0] < 10 else 40])
			for w: int in g[1]:
				gate_pins.append(wires + w)
		wires += s["wires"]
	_first.append(rows.size())
	for t: Array in ties:
		rows.append(_row(t, [], 0))
	_elements = rows.size()
	_gates = gates.size()
	_pins = ports.size()
	_a = [_nodes, rows.size(), chips.size(), ports.size(), clocks.size(), gates.size(), gate_pins.size(), wires]
	for list: Array in [rows, chips, ports, clocks, gates]:
		for r: Array in list:
			_a.append_array(PackedFloat64Array(r))
	_a.append_array(gate_pins)
	state = []
	if old != null:
		_carry_over(old)
	for i: int in processors.keys():
		if i >= parts.size() or parts[i]["k"] != "microcontroller":
			processors.erase(i)


func _row(m: Array, on: Variant, inner: int) -> Array:
	var r: Array = [m[0], 0, 0, 0, 0, 0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for k in (m[1] as Array).size():
		var n: int = m[1][k]
		r[1 + k] = n if (on as Array if on is Array else []).is_empty() and not on is PackedInt32Array else inner + n - ElParts.INNER if n >= ElParts.INNER else on[n]
	for k in (m[2] as Array).size():
		r[6 + k] = m[2][k]
	return r


## R-2R: eight bits, seven nodes between them, the last one is the output.
func _ladder(inner: int, out: int, ground: int) -> Array:
	var rows: Array = [_row([ElParts.R, [inner + 8, ground], [20000.0]], [], 0)]
	for i in 8:
		var here: int = out if i == 7 else inner + 8 + i
		rows.append(_row([ElParts.R, [inner + i, here], [20000.0]], [], 0))
		if i < 7:
			rows.append(_row([ElParts.R, [here, out if i == 6 else here + 1], [10000.0]], [], 0))
	return rows


## Puts what the board remembered into the new layout, so that a wire more does not empty a counter.
func _carry_over(old: ElCircuit) -> void:
	state.resize(length())
	state.fill(0.0)
	state[0] = 1e-4
	for i in _gates:
		state[1 + _elements + _nodes + i] = 42.0 # DIG_NEW
	for i in _pins:
		state[1 + _elements + _nodes + _gates + i] = 2.0
	for i in parts.size():
		var j: int = i if i < old._laid.size() and is_same(old._laid[i], parts[i]) else old._laid.find_custom(func(x: Dictionary) -> bool: return is_same(x, parts[i]))
		if j < 0:
			continue
		for k in mini(_first[i + 1] - _first[i], old._first[j + 1] - old._first[j]):
			state[1 + _first[i] + k] = old.state[1 + old._first[j] + k]
		for k in mini(pins[i].size(), old.pins[j].size()):
			state[1 + _elements + pins[i][k]] = old.state[1 + old._elements + old.pins[j][k]]
		if _chip_of.has(i) and old._chip_of.has(j):
			var a: Array = _chips[_chip_of[i]]
			var b: Array = old._chips[old._chip_of[j]]
			for k in (a[1]["gates"] as Array).size():
				state[1 + _elements + _nodes + a[2] + k] = old.state[1 + old._elements + old._nodes + b[2] + k]
			var here: int = 1 + _elements + _nodes + _gates
			var there: int = 1 + old._elements + old._nodes + old._gates
			for k in (a[1]["in"] as Array).size() + (a[1]["out"] as Array).size(): # without these two gates that hold each other forget what they held
				state[here + a[3] + k] = old.state[there + b[3] + k]
			if a[4] >= 0:
				state[here + _pins + a[4]] = old.state[there + old._pins + b[4]]


func length() -> int:
	return 1 + _elements + _nodes + _gates + _pins + int(_a[4]) + int(_a[2])


## Changes the numbers of one tie without a new layout.
func tie(i: int, values: Array) -> void:
	for k in values.size():
		_a[8 + 11 * (_first[parts.size()] + i) + 6 + k] = values[k]
		ties[i][2][k] = values[k]


func _update() -> void:
	for i in parts.size():
		if not LIVE.has(ElParts.of(parts[i]["k"])["as"]) or parts[i].get("burnt", false):
			continue
		var m: Array = ElParts.model(parts[i]["k"], parts[i], i, env)
		for k in mini(m.size(), _first[i + 1] - _first[i]):
			for x in (m[k][2] as Array).size():
				_a[8 + 11 * (_first[i] + k) + 6 + x] = m[k][2][x]


# ---------------------------------------------------------------- running

## Runs for some seconds. budget: solutions it may take; samples of the probed nodes go into trace.
func run(seconds: float, budget: int = 3000, samples: int = 0, probes: PackedInt32Array = []) -> int:
	solves = 0
	behind = 0.0
	trace = []
	var sums: PackedFloat64Array = []
	sums.resize(5 * _elements + _chips.size())
	var steps: int = maxi(1, roundi(seconds / FINE)) if _fine else 1
	var each: int = samples / steps
	for k in steps:
		_update()
		_before()
		var b: PackedFloat64Array = [seconds / steps, maxi(budget - solves, 20), each, probes.size() if each > 0 else 0]
		if each > 0:
			b.append_array(PackedFloat64Array(Array(probes)))
		b.append_array(state)
		var r: PackedFloat64Array = SimBridge.plant_step(7, _a, b)
		if r.is_empty():
			status = 2
			return status
		status = int(r[0])
		solves += int(r[2])
		if status in [1, 2]:
			return status
		var n: int = int(r[5])
		state = r.slice(6, 6 + n)
		var share: float = r[1] / seconds
		behind += (seconds / steps - r[1]) / seconds
		var at: int = 6 + n
		for i in _elements:
			sums[5 * i] += r[at] * share
			sums[5 * i + 1] += r[at + 1] * share
			sums[5 * i + 2] = maxf(sums[5 * i + 2], r[at + 2])
			sums[5 * i + 3] += r[at + 3]
			sums[5 * i + 4] += r[at + 4] * r[at + 4] * share
			at += 5
		for i in _chips.size():
			sums[5 * _elements + i] += r[at]
			at += 1
		if each > 0:
			trace.append_array(r.slice(at))
		_tell(sums, seconds)
		_after(seconds / steps, r, 6 + n)
		if status == 3:
			break
	var gone: bool = false
	for i in parts.size():
		gone = _warm(i, seconds) or gone
	if gone: # a burnt part is another kind of element to the solver
		var last: Array = seen
		setup(parts, pins, ties, _outer)
		seen = last
	return status


## Means over the run so far, for each part and tie.
func _tell(sums: PackedFloat64Array, seconds: float) -> void:
	seen.resize(parts.size())
	for i in parts.size():
		var s: Dictionary = {"v": 0.0, "a": 0.0, "peak": 0.0, "w": 0.0, "rms": 0.0}
		for k in range(_first[i], _first[i + 1]):
			s["peak"] = maxf(s["peak"], sums[5 * k + 2])
			s["w"] += sums[5 * k + 3] / seconds
		if _first[i + 1] > _first[i]:
			var k: int = 5 * _first[i]
			s["v"] = sums[k]
			s["a"] = sums[k + 1]
			s["rms"] = sqrt(sums[k + 4])
		if _chip_of.has(i):
			s["w"] += sums[5 * _elements + _chip_of[i]] / seconds
			s["v"] = supply(i)
			s["a"] = s["w"] / maxf(s["v"], 0.1)
		seen[i] = s
	tie_seen.resize(ties.size())
	for i in ties.size():
		var k: int = 5 * (_first[parts.size()] + i)
		tie_seen[i] = {"v": sums[k], "a": sums[k + 1], "peak": sums[k + 2], "w": sums[k + 3] / seconds, "rms": sqrt(sums[k + 4])}


## Volts of a node after the last run, against the lowest of its island: only differences mean something.
func volts(node: int) -> float:
	return state[1 + _elements + node] if state.size() > 1 + _elements + node and node >= 0 else 0.0


func pin_volts(part: int, pin: int) -> float:
	return volts(pins[part][pin])


## Volts between the supply pins of a chip.
func supply(part: int) -> float:
	var c: int = 8 + 11 * _elements + 12 * int(_chip_of.get(part, 0))
	return volts(int(_a[c])) - volts(int(_a[c + 1])) if _chip_of.has(part) else 0.0


## Level at a pin of a chip: 0, 1, 2 unknown, 3 open; -1 for a pin that is neither input nor output.
func level(part: int, name: String) -> int:
	if not _chip_of.has(part) or state.size() < length():
		return -1
	var c: Array = _chips[_chip_of[part]]
	var i: int = c[3]
	for x: Array in c[1]["in"] + c[1]["out"]:
		if x[0] == name:
			return int(state[1 + _elements + _nodes + _gates + i])
		i += 1
	return -1


## What a gate of a chip remembers, by the name of its wire: 0, 1, 2 unknown.
func bit(part: int, wire: String) -> int:
	var c: Array = _chips[_chip_of[part]]
	var w: int = (c[1]["names"] as Array).find(wire)
	for i in (c[1]["gates"] as Array).size():
		if c[1]["gates"][i][2] == w:
			return int(state[1 + _elements + _nodes + c[2] + i]) >> 2 & 3
	return 2


func _hold(part: int, wire: String, on: bool) -> void:
	if state.size() < length():
		return
	var c: Array = _chips[_chip_of[part]]
	var w: int = (c[1]["names"] as Array).find(wire)
	for i in (c[1]["gates"] as Array).size():
		if c[1]["gates"][i][2] == w:
			state[1 + _elements + _nodes + c[2] + i] = DRIVES if on else 0


# ---------------------------------------------------------------- what has a life of its own

func _before() -> void:
	if state.is_empty() and _gates > 0: # the first step only shows what is fed
		return
	for i: int in _chip_of:
		match parts[i]["k"]:
			"pulse_button":
				_hold(i, "OUT", float(parts[i].get("push", 0.0)) > 0.0)
			"microcontroller":
				_drive_pins(i)


func _drive_pins(i: int) -> void:
	var cpu: Processor = processors.get(i)
	var alive: bool = cpu != null and supply(i) >= Chips.LEAST and cpu.stopped() == 0
	for k in 8:
		var on: bool = alive and cpu.out(0) >> k & 1 == 1
		if alive and k >= 6 and cpu.out(k) > 0: # pulses: as many steps of 10 ms high as the share asks for
			var due: Array = _due.get_or_add(i, [0, 0])
			due[k - 6] += cpu.out(k)
			on = due[k - 6] >= 255
			due[k - 6] -= 255 if on else 0
		_hold(i, "d%d" % k, on)
		_hold(i, "e%d" % k, alive and cpu.out(1) >> k & 1 == 1)


func _after(dt: float, r: PackedFloat64Array, at: int) -> void:
	for i in parts.size():
		var p: Dictionary = parts[i]
		var e: Dictionary = ElParts.of(p["k"])
		if p.get("burnt", false):
			continue
		var row: int = at + 5 * _first[i]
		match e["as"]:
			"relay":
				p["in"] = absf(r[row]) > e["coil"] * (0.25 if p.get("in", false) else 0.65)
			"module":
				p["in"] = pin_volts(i, 2) - pin_volts(i, 1) > 3.5 and pin_volts(i, 0) - pin_volts(i, 1) > 0.5 * (pin_volts(i, 2) - pin_volts(i, 1))
			"bridge":
				var fed: float = pin_volts(i, 7) - pin_volts(i, 2)
				for k in 2:
					p["way%d" % k] = fed > 3.0 and pin_volts(i, k) - pin_volts(i, 2) > 0.5 * fed
			"three":
				_older(p, e["el"], r[row], r[row + 1], r[row + 3], dt)
			"chip":
				match p["k"]:
					"microcontroller":
						_think(i, dt)
					"character_display":
						_write(i)
		if p.has("push"):
			p["push"] = maxf(float(p["push"]) - dt, 0.0)


func _older(p: Dictionary, el: Dictionary, v: float, a: float, joule: float, dt: float) -> void:
	match el["type"]:
		"battery": # gives and takes; what it takes in excess is heat
			p["charge"] = clampf(float(p.get("charge", 0.0)) + joule * (0.85 if joule > 0.0 else 1.0), 0.0, el["kj"] * 1000.0)
		"dc_motor":
			var ohm: float = el["v"] * el["v"] * 0.15 / el["w"]
			var push: float = a / (el["w"] / el["v"]) # share of its rated torque
			var speed: float = float(p.get("speed", 0.0))
			p["speed"] = clampf(speed + dt * (push - 0.08 * signf(speed) - 0.25 * speed) / 0.25, -3.0, 3.0) if absf(speed) > 0.001 or absf(push) > 0.08 else 0.0
			p["load"] = v / maxf(ohm, 0.01)
		"contact":
			if el.has("coil"):
				p["in"] = absf(v) > el["v"] * (0.3 if p.get("in", false) else 0.7)


## One controller: volts to its ports, some clocks, its ports to the pins at the next step.
func _think(i: int, dt: float) -> void:
	var cpu: Processor = processors.get(i)
	if cpu == null:
		cpu = Processor.from_payload(parts[i].get("cpu"))
		cpu.fit(1024, 128)
		processors[i] = cpu
	var u: float = supply(i)
	if u < Chips.LEAST or level(i, "RST") == 1:
		if float(cpu.of("cycles")) > 0.0 or cpu.stopped() != 0:
			cpu.reset() # it forgets everything but its program
		return
	if parts[i].get("held", false):
		return
	var now: int = 0
	for k in 8:
		now |= int(level(i, "P%d" % k) == 1) << k
	var rose: int = now & ~int(_last.get(i, now))
	_last[i] = now
	cpu.put_in(0, now)
	for k in 4:
		cpu.put_in(2 + k, roundi(255.0 * clampf((pin_volts(i, 10 + k) - pin_volts(i, 7)) / u, 0.0, 1.0)))
	cpu.run(ControllerBook.HZ, dt, rose & cpu.out(8) != 0)


func _write(i: int) -> void:
	if supply(i) < Chips.LEAST:
		texts.erase(i)
		_last.erase(i)
		return
	var turn: int = bit(i, "turn")
	if level(i, "R") == 1:
		texts[i] = ""
	elif turn != 2 and _last.has(i) and _last[i] != turn:
		var c: int = 0
		for k in 8:
			c |= int(bit(i, "q%d" % k) == 1) << k
		texts[i] = scroll(texts.get(i, ""), c, 16, 2)
	if turn != 2:
		_last[i] = turn


## Adds one sign to a small screen of so many columns and rows; the oldest line leaves at the top.
static func scroll(text: String, code: int, columns: int, rows: int) -> String:
	if code == 12:
		return ""
	if code == 8:
		return text.left(-1) if text != "" and not text.ends_with("\n") else text
	var lines: PackedStringArray = text.split("\n")
	if code == 10 or lines[-1].length() >= columns:
		lines.append("")
	if code >= 32 and code < 127:
		lines[-1] += String.chr(code)
	return "\n".join(lines.slice(maxi(0, lines.size() - rows)))


## Too much heat, current or voltage for too long and the part is gone.
func _warm(i: int, seconds: float) -> bool:
	var p: Dictionary = parts[i]
	if p.get("burnt", false):
		return false
	var over: float = strain(i)
	var hot: float = maxf(float(p.get("hot", 0.0)) + (minf(over, 20.0) - 1.0) * seconds / BURN, 0.0)
	if hot > 0.0:
		p["hot"] = hot
	else:
		p.erase("hot")
	if hot >= 1.0:
		p["burnt"] = true
		p.erase("hot")
		p.erase("in")
	return hot >= 1.0


## How much is asked of a part, 1 is all it stands.
func strain(i: int) -> float:
	var e: Dictionary = ElParts.of(parts[i]["k"])
	var s: Dictionary = seen[i] if i < seen.size() else {}
	if s.is_empty():
		return 0.0
	var most: float = 0.0
	if e.has("w"):
		most = maxf(most, s["w"] / e["w"] / (cool[i] if i < cool.size() else 1.0))
	if e.has("a") and e["as"] != "chip":
		most = maxf(most, absf(s["a"]) / e["a"] if e["as"] in ["r", "l", "trafo", "reg"] else s["peak"] / e["a"] if e["as"] != "relay" else 0.0)
	if e["as"] == "c":
		most = maxf(most, s["rms"] / e["v"])
		if e.get("polar", false) and s["v"] < -1.0:
			most = maxf(most, -s["v"])
	elif e["as"] == "chip":
		most = maxf(most, maxf(absf(supply(i)) / e.get("v", Chips.MOST), 10.0 if supply(i) < -1.0 else 0.0))
	elif e["as"] == "three":
		var el: Dictionary = e["el"]
		if el["type"] == "load":
			most = maxf(most, s["rms"] / el["v"] if el.has("v") else 0.0)
			most *= most
		elif el.has("amps"):
			most = maxf(most, s["peak"] / el["amps"])
	return most


## For the save: programs and texts of what thinks, the rest as one block.
func keep() -> String:
	for i: int in processors:
		parts[i]["cpu"] = (processors[i] as Processor).to_payload()
	return Marshalls.raw_to_base64(state.to_byte_array().compress(FileAccess.COMPRESSION_DEFLATE)) if not state.is_empty() else ""


func restore(text: String) -> void:
	if text == "" or text.length() > 400000:
		return
	var raw: PackedFloat64Array = Marshalls.base64_to_raw(text).decompress(length() * 8, FileAccess.COMPRESSION_DEFLATE).to_float64_array()
	if raw.size() != length() or Array(raw).any(func(x: float) -> bool: return not is_finite(x)):
		return
	var probe: PackedFloat64Array = [1e-6, 50, 0, 0]
	probe.append_array(raw)
	if not SimBridge.plant_step(7, _a, probe).is_empty(): # the core refuses what cannot be
		state = raw
