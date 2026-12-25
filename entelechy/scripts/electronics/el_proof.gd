class_name ElProof
extends RefCounted
## Tries a circuit instead of believing it: a copy of the board gets known levels at its signal screws, and what
## comes out decides. Nothing of the player's board is touched, and nothing looks at how the circuit is built,
## except where a task is about the parts themselves.

const TASKS: Dictionary = {
	"lamp": ["A lamp that lasts", "A light-emitting diode between + and -, with 2 to 30 milliamperes through it."],
	"supply": ["Steady direct current", "Out of ~1 and ~2, without the plus screw: at least 3 V between screw 1 and minus, with 1 kilohm hung on it, that wander by less than a twentieth."],
	"amplifier": ["Three times as big", "What comes from GEN has to appear at screw 1 at least three times as big."],
	"converter": ["Volts to a number", "Lead screw 1 to the input of a converter chip. Its number has to rise with the voltage."],
	"switch": ["A switch works a lamp through a transistor", "The lamp follows the switch, and less than a third of its current flows through the switch."],
	"clock": ["It swings by itself", "Something has to go high and low three times in six seconds, without a clock module and without a controller."],
	"not": ["NOT", "From transistors, no chips. In: screw 1. Out: screw 2."],
	"half_adder": ["Half adder", "In: screws 1 and 2. Out: sum at 3, carry at 4."],
	"full_adder": ["Full adder", "In: screws 1, 2 and 3. Out: sum at 4, carry at 5."],
	"adder_4": ["Four-bit adder", "In: screws 1 to 4 and 5 to 8, the smallest bit first. Out: 9 to 12."],
	"register": ["Register", "In: screws 1 to 4. Screw 5 is the clock: when it rises, 6 to 9 take over what stands at the inputs and keep it."],
	"counter": ["Counts to nine", "A seven-segment display that shows 0 to 9 in order. A clock on the board or a pulse button drives it. Screw 1 goes high once at the start: use it to set the counter back."],
	"alu": ["Arithmetic unit", "In: A at screws 1 to 4, B at 5 to 8. Out: 9 to 12. With one setting of your switches it adds, with another it subtracts."],
	"memory": ["Memory", "With a memory chip. In: screws 1 to 4. While screw 5 is high it writes. Out: 6 to 9, and they have to stay when 5 is low."],
}
const PAIRS: Array = [[5, 3], [9, 8], [15, 15], [7, 1], [0, 0], [10, 5], [12, 6], [3, 14]]
const FREE: float = 1.0e7
const GEN: int = 2 # its tie
const FIRST: int = 3 # tie of screw 1

var c: ElCircuit = ElCircuit.new()
var strip: PackedInt32Array
var volts: float = 9.0


func _init(bread: Dictionary, v: float = 9.0) -> void:
	var d: Dictionary = bread.duplicate(true)
	volts = v
	var n: Dictionary = Bread.nets(d, ElExamples.SCREWS.size())
	strip = n["strip"]
	var ties: Array = [[ElParts.SOURCE, [strip[0], strip[1]], [v, 0.05, 1.0, 0.0, 0.0]], [ElParts.SOURCE, [strip[14], strip[15]], [0.0, 0.5, 0.0, 16.97, 50.0]],
		[ElParts.SOURCE, [strip[16], strip[1]], [0.0, 50.0, 0.0, 0.1, 50.0]]]
	for i in 12:
		ties.append([ElParts.SOURCE, [strip[2 + i], strip[1]], [0.0, FREE, 0.0, 0.0, 0.0]])
	for p: Dictionary in d["parts"]:
		p.erase("hot")
	c.env["light"] = 1.0
	c.setup(d["parts"], n["pins"], ties, n["count"])


## Sets a signal screw: volts, or nothing when `v` is below 0.
func put(screw: int, v: float) -> void:
	c.tie(FIRST + screw - 1, [maxf(v, 0.0), FREE if v < 0.0 else 100.0])


func number(first: int, bits: int, x: int) -> void:
	for i in bits:
		put(first + i, volts * (x >> i & 1))


func run(seconds: float) -> void:
	while seconds > 0.0005:
		c.run(minf(0.1, seconds), 12000)
		seconds -= 0.1


func at(screw: int) -> float:
	return c.volts(strip[1 + screw]) - c.volts(strip[1])


## Bits from a screw on as a number, -1 when one of them is neither high nor low.
func read(first: int, bits: int) -> int:
	var x: int = 0
	for i in bits:
		var v: float = at(first + i)
		if v > volts * 0.4 and v < volts * 0.6:
			return -1
		x |= int(v > volts * 0.5) << i
	return x


func find(kinds: Array) -> PackedInt32Array:
	var out: PackedInt32Array = []
	for i in c.parts.size():
		if kinds.has(c.parts[i]["k"]):
			out.append(i)
	return out


func _burnt() -> String:
	for i in c.parts.size():
		if c.parts[i].get("burnt", false):
			return "%s %d burns" % [ElParts.of(c.parts[i]["k"])["name"], i + 1]
	return ""


# ---------------------------------------------------------------- the tasks

## "" when the circuit does what the task asks, else what is missing.
static func of(id: String, bread: Dictionary) -> String:
	if (bread.get("parts", []) as Array).is_empty():
		return "There is nothing on the board"
	var p: ElProof = ElProof.new(bread)
	var why: String = p.call("_" + id)
	return why if why != "" else p._burnt()


func _lamp() -> String:
	run(2.5)
	var best: float = 0.0
	for i: int in find(["led"]):
		var a: float = c.seen[i]["a"]
		if a >= 0.002 and a <= 0.03 and not c.parts[i].get("burnt", false):
			return ""
		best = maxf(best, a)
	return "No light-emitting diode on the board" if find(["led"]).is_empty() else "%s flow through the diode" % ElParts.figure(best, "A") if best > 0.0001 else "No current flows through the diode"


## Lowest and highest volts of a screw against minus, for so long.
func _span(screw: int, seconds: float) -> Vector2:
	var out: Vector2 = Vector2(1e9, -1e9)
	c.run(seconds, 12000, 200, PackedInt32Array([strip[1 + screw], strip[1]]))
	for i in c.trace.size() / 2:
		var v: float = c.trace[2 * i] - c.trace[2 * i + 1]
		out = Vector2(minf(out.x, v), maxf(out.y, v))
	return out


func _supply() -> String:
	c.tie(0, [0.0, 1.0e6, 0.0])
	c.tie(FIRST, [0.0, 1000.0])
	run(1.5)
	var s: Vector2 = _span(1, 0.06)
	var mean: float = (s.x + s.y) / 2.0
	if mean < 3.0:
		return "Only %.1f V at screw 1" % mean
	return "" if s.y - s.x < 0.05 * mean else "Screw 1 goes from %.1f to %.1f V: a bigger capacitor fills the gaps" % [s.x, s.y]


func _amplifier() -> String:
	run(2.5)
	var s: Vector2 = _span(1, 0.06)
	var gain: float = (s.y - s.x) / 0.2
	return "" if gain >= 3.0 else "Screw 1 moves %.1f times as much as GEN" % gain


func _converter() -> String:
	var chips: PackedInt32Array = find(["ic_adc"])
	if chips.is_empty():
		return "No converter chip on the board"
	var said: Array = []
	for v: float in [0.2, 0.5, 0.8]:
		put(1, v * volts)
		run(0.2)
		var x: int = 0
		for k in 4:
			x |= int(c.level(chips[0], "D%d" % k) == 1) << k
		said.append(x)
	return "" if said[0] < said[1] and said[1] < said[2] else "At %.1f, %.1f and %.1f V its number is %d, %d and %d" % [0.2 * volts, 0.5 * volts, 0.8 * volts, said[0], said[1], said[2]]


func _most_light() -> float:
	return Array(find(["led"])).reduce(func(most: float, i: int) -> float: return maxf(most, c.seen[i]["a"]), 0.0)


func _switch() -> String:
	if find(["npn_transistor", "pnp_transistor", "nmos_transistor", "pmos_transistor", "power_transistor", "power_mosfet"]).is_empty():
		return "No transistor on the board"
	var all: PackedInt32Array = find(["toggle_switch", "push_button_no", "dip_switch"])
	if all.is_empty():
		return "No switch on the board"
	var last: String = "The lamp does not follow the switch"
	for i: int in all:
		var lit: Array = []
		var through: float = 0.0
		for on: bool in [false, true]:
			c.parts[i].merge({"on": on, "push": 9.0 if on else 0.0, "bits": 15 if on else 0}, true)
			run(0.6)
			lit.append(_most_light())
			through = maxf(through, absf(c.seen[i]["a"]))
		if maxf(lit[0], lit[1]) > 0.002 and minf(lit[0], lit[1]) < 0.0002:
			if through < maxf(lit[0], lit[1]) / 3.0:
				return ""
			last = "%s flow through the switch itself" % ElParts.figure(through, "A")
	return last


func _clock() -> String:
	if not find(["clock_module", "crystal_clock", "microcontroller"]).is_empty():
		return "There is a ready-made clock on the board"
	c.tie(GEN, [0.0, 50.0, 0.0, 0.0])
	c.tie(1, [0.0, 0.5, 0.0, 0.0])
	var high: Dictionary = {}
	var rises: Dictionary = {}
	for _i in 300:
		c.run(0.02, 4000)
		for i in c.pins.size():
			for node: int in c.pins[i]:
				var v: float = c.volts(node) - c.volts(strip[1])
				if v > volts * 0.6 and high.get(node) == false:
					rises[node] = int(rises.get(node, 0)) + 1
					if rises[node] >= 3:
						return ""
				if v > volts * 0.6 or v < volts * 0.4:
					high[node] = v > volts * 0.6
	return "Nothing swings: every point comes to rest" if rises.is_empty() else "It moved, but not three times in six seconds"


## Every row of [inputs, outputs wanted]; "" when all are right.
func _rows(rows: Array, ins: Array, outs: Array) -> String:
	for row: Array in rows:
		var from: int = 0
		for part: Array in ins:
			number(part[0], part[1], row[0] >> from)
			from += part[1]
		run(0.1)
		var got: int = read(outs[0], outs[1])
		if got != row[1]:
			var bits: String = ", ".join(range(from).map(func(i: int) -> String: return "%d" % (row[0] >> i & 1)))
			return "With %s at the inputs, %s at screw %d%s; it should be %s" % [bits, "no clear level stands" if got < 0 else _bits(got, outs[1]), outs[0], "" if outs[1] == 1 else " and on", _bits(row[1], outs[1])]
	return ""


static func _bits(x: int, n: int) -> String:
	return ", ".join(range(n).map(func(i: int) -> String: return str(x >> i & 1)))


func _not() -> String:
	if c.parts.any(func(p: Dictionary) -> bool: return ElParts.of(p["k"])["as"] == "chip"):
		return "There is a chip on the board: this one is for transistors"
	return _rows([[0, 1], [1, 0], [0, 1]], [[1, 1]], [2, 1])


func _half_adder() -> String:
	return _rows(range(4).map(func(x: int) -> Array: return [x, (x & 1) + (x >> 1)]), [[1, 2]], [3, 2])


func _full_adder() -> String:
	return _rows(range(8).map(func(x: int) -> Array: return [x, (x & 1) + (x >> 1 & 1) + (x >> 2)]), [[1, 3]], [4, 2])


func _adder_4() -> String:
	return _rows(PAIRS.map(func(p: Array) -> Array: return [p[0] | p[1] << 4, p[0] + p[1] & 15]), [[1, 4], [5, 4]], [9, 4])


func _register() -> String:
	put(5, 0.0)
	var kept: int = -1
	for x: int in [5, 10, 3]:
		number(1, 4, x)
		run(0.1)
		if kept >= 0 and read(6, 4) != kept:
			return "The outputs change without a clock"
		put(5, volts)
		run(0.1)
		number(1, 4, 15 - x)
		run(0.1)
		if read(6, 4) == 15 - x:
			return "The outputs follow the inputs while the clock is high: it has to take them over at the edge only"
		put(5, 0.0)
		run(0.1)
		if read(6, 4) != x:
			return "After the clock, screws 6 to 9 should show %s" % _bits(x, 4)
		kept = x
	return ""


func _memory() -> String:
	if find(["ic_memory"]).is_empty():
		return "No memory chip on the board"
	put(5, 0.0)
	for x: int in [6, 9]:
		number(1, 4, x)
		put(5, volts)
		run(0.1)
		put(5, 0.0)
		run(0.1)
		number(1, 4, 15 - x)
		run(0.1)
		if read(6, 4) != x:
			return "%s was written, and screws 6 to 9 do not show it" % _bits(x, 4)
	return ""


## Settings of all small switches: up to 64.
func _setting(all: Array, x: int) -> void:
	for s: Array in all:
		if s[1] < 0:
			c.parts[s[0]]["on"] = x & 1 == 1
		else:
			c.parts[s[0]]["bits"] = int(c.parts[s[0]].get("bits", 0)) & ~(1 << s[1]) | (x & 1) << s[1]
		x >>= 1


func _alu() -> String:
	var all: Array = []
	for i: int in find(["toggle_switch"]):
		all.append([i, -1])
	for i: int in find(["dip_switch"]):
		for k in 4:
			all.append([i, k])
	if all.is_empty() or all.size() > 6:
		return "It needs switches that choose what is done, at most six" if all.is_empty() else "More than six switches are too many to try"
	var add: bool = false
	var take: bool = false
	for x in 1 << all.size():
		_setting(all, x)
		add = add or _rows(PAIRS.slice(0, 4).map(func(p: Array) -> Array: return [p[0] | p[1] << 4, p[0] + p[1] & 15]), [[1, 4], [5, 4]], [9, 4]) == ""
		take = take or _rows(PAIRS.slice(0, 4).map(func(p: Array) -> Array: return [p[0] | p[1] << 4, p[0] - p[1] & 15]), [[1, 4], [5, 4]], [9, 4]) == ""
		if add and take:
			return ""
	return "It adds, but no setting subtracts" if add else "It subtracts, but no setting adds" if take else "No setting of the switches adds or subtracts"


## The figure a seven-segment display shows, -1 when it is none.
static func figure(circuit: ElCircuit, i: int) -> int:
	var lit: String = ""
	for k in 8:
		if k != 4 and circuit.pin_volts(i, k) - circuit.pin_volts(i, 4) > 2.0:
			lit += String(ElParts.pins("seven_segment")[k])
	return Chips.DIGITS.find(lit)


func _counter() -> String:
	var shows: PackedInt32Array = find(["seven_segment"])
	if shows.is_empty():
		return "No seven-segment display on the board"
	var presses: PackedInt32Array = find(["pulse_button"]) if find(["clock_module", "crystal_clock", "ic_timer", "ic_schmitt"]).is_empty() else PackedInt32Array()
	put(1, volts)
	run(0.3)
	put(1, -1.0)
	var last: int = -1
	var row: int = 0
	var best: int = 0
	for step in 260:
		if step % 4 == 0:
			for i: int in presses:
				c.parts[i]["push"] = 0.15
		c.run(0.1, 6000)
		var now: int = figure(c, shows[0])
		if now < 0 or now == last:
			continue
		row = row + 1 if now == last + 1 and row > 0 else 1 if now == 0 else 0
		best = maxi(best, row)
		if row == 10:
			return ""
		last = now
	return "The display shows no figure" if last < 0 else "The best was %d figures in order, starting at 0" % best


# ---------------------------------------------------------------- measuring without current

## Ohms between two nodes of a board that is switched off, with a tenth of a volt so that no diode opens; INF when nothing flows.
static func ohms(parts: Array, pins: Array, count: int, a: int, b: int) -> float:
	if a == b:
		return 0.0
	var x: ElCircuit = ElCircuit.new()
	x.setup(parts.duplicate(true), pins, [[ElParts.SOURCE, [a, b], [0.1, 1000.0, 0.0, 0.0, 0.0]]], count)
	for _i in 20:
		x.run(0.1, 6000)
	var amps: float = absf(x.tie_seen[0]["a"])
	return INF if amps < 2.0e-8 else maxf(0.1 / amps - 1000.0, 0.0)


# ---------------------------------------------------------------- a table of any circuit

## What stands at the output screws for every combination of the inputs: [[inputs, [0, 1 or -1 for each output]]].
static func table(bread: Dictionary, ins: Array, outs: Array) -> Array:
	var p: ElProof = ElProof.new(bread)
	var rows: Array = []
	for x in 1 << mini(ins.size(), 6):
		for i in ins.size():
			p.put(ins[i], p.volts * (x >> i & 1))
		p.run(0.1)
		rows.append([x, outs.map(func(s: int) -> int: return p.read(s, 1))])
	return rows


## Signal screws that something hangs on: those that a chip or transistor drives come out, the others go in.
static func sides(bread: Dictionary) -> Dictionary:
	var p: ElProof = ElProof.new(bread)
	p.run(0.1)
	var out: Dictionary = {"in": [], "out": []}
	for screw in range(1, 13):
		var node: int = p.strip[1 + screw]
		if node == p.strip[0] or node == p.strip[1] or not p.c.pins.any(func(on: PackedInt32Array) -> bool: return on.has(node)):
			continue
		var strong: bool = false
		for i in p.c.parts.size():
			var e: Dictionary = ElParts.of(p.c.parts[i]["k"])
			for k in p.c.pins[i].size():
				if p.c.pins[i][k] == node:
					strong = strong or (e["as"] == "chip" and (Chips.spec(e["chip"])["out"] as Array).any(func(y: Array) -> bool: return y[0] == e["pins"][k])) or (e["as"] in ["npn", "pnp", "nmos", "pmos"] and k > 0) or (e["as"] == "amp" and k == 0) or (e["as"] == "relay" and k in [1, 2, 3])
		out["out" if strong else "in"].append(screw)
	return out
