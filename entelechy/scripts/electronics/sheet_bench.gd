class_name SheetBench
extends RefCounted
## Tries a sheet on the solver that also runs it as a board in the world. A test is a line of text:
##
##   table: with EN=1; only A != B; S = A ^ B; C = A & B
##       every combination of the inputs, or a choice of 256; "with" holds some, "only" leaves some out
##   steps: D=1 CLK^ Q?1 LEVEL=30% wait=0.5 PUMP?1 off=1 Q?0
##       X=1 X=0 X=13 X=2.5V X=30% X=~    sets an input: level, number on a row, volts, reading of a sensor, nothing
##       X^ X^10                          one or ten pulses
##       X?1 X?13 X?x X?>6V X?4.8..5.2V X?5Hz X?30%   what has to stand there: level, number, none, volts, how often, share of the time
##       K1?1 burnt?0 I?<0.02             contact of a relay module, parts gone, amperes of the supply
##       wait=0.5 off=1 supply=5V load=Y:470 pull=Y:470 temp=60 light=1 settle=0.2

const ROWS: int = 256
const TOKENS: int = 400
const FREE: float = 1.0e7
const STRONG: float = 100.0
const PULSE: float = 0.02
const LONG: float = 30.0 # s a token may last
const HELD: Array = ["with ", "only "]

var c: ElCircuit = ElCircuit.new()
var sheet: Dictionary
var flat: Dictionary
var volts: float = 10.0
var why: String = ""
var got: Array = [] # [what was asked, what stood there, whether that is right]
var rows: int = 0
var settle: float = 0.05

var _net: Dictionary = {} # port -> net
var _tie: Dictionary = {} # port -> its tie
var _on: bool = true
var _feed: Array = [0, 1] # nets of plus and minus; a board made of copper has others


func _init(s: Dictionary, v: float = 10.0, opened: Dictionary = {}) -> void:
	sheet = s
	volts = v
	flat = opened if not opened.is_empty() else SheetFlat.of(s)
	why = flat["why"]
	if why != "":
		return
	_feed = flat.get("feed", _feed)
	reset()


## A fresh board, without current until now.
func reset() -> void:
	c = ElCircuit.new()
	_on = true
	var ties: Array = [[ElParts.SOURCE, _feed.duplicate(), [volts, 0.05, 3.0, 0.0, 0.0]]]
	for q: Dictionary in flat["ports"]:
		_net[q["n"]] = q["net"]
		_tie[q["n"]] = ties.size()
		ties.append([ElParts.SOURCE, [q["net"], _feed[1]], [0.0, STRONG if q["d"] == "in" else FREE, 0.0, 0.0, 0.0]])
	for q: Dictionary in flat["ports"]: # what hangs on it, see load and pull
		ties.append([ElParts.R, [q["net"], _feed[1]], [FREE * 100.0]])
	for q: Dictionary in flat["ports"]:
		ties.append([ElParts.R, [_feed[0], q["net"]], [FREE * 100.0]])
	c.setup((flat["parts"] as Array).duplicate(true), flat["on"], ties, (flat["nets"] as Array).size())


func run(seconds: float) -> void:
	while seconds > 0.0005:
		c.run(minf(0.1, seconds), 12000)
		seconds -= 0.1


func put(port: String, v: float, ohm: float = STRONG) -> void:
	c.tie(_tie[port], [v, ohm])


func at(port: String) -> float:
	return c.volts(_net[port]) - c.volts(_feed[1])


## 1, 0, or -1 for neither.
func level(port: String) -> int:
	var v: float = at(port)
	return 1 if v > volts * 0.6 else 0 if v < volts * 0.4 else -1


func volts_of(node: int) -> float:
	return c.volts(node) - c.volts(_feed[1])


## The same for any node, and -2 for one that nothing holds: a finger on it would move it.
func level_of(node: int) -> int:
	var v: float = volts_of(node)
	var l: int = 1 if v > volts * 0.6 else 0 if v < volts * 0.4 else -1
	return -2 if l == -1 and _held(node) == 0 else l


## How many things could hold a node: outputs that are on, and parts that are no chips.
func _held(node: int) -> int:
	var n: int = 0
	for i in c.parts.size():
		for k in c.pins[i].size():
			if c.pins[i][k] != node:
				continue
			var e: Dictionary = ElParts.of(c.parts[i]["k"])
			if e["as"] != "chip":
				n += 1
			elif (Chips.spec(e["chip"])["out"] as Array).any(func(y: Array) -> bool: return y[0] == e["pins"][k]) and c.level(i, e["pins"][k]) != 3:
				n += 1
	for q: Dictionary in flat["ports"]:
		n += int(q["net"] == node and q["d"] == "in")
	return n


## The ports a name stands for, the smallest bit first.
func ports_of(name: String) -> PackedStringArray:
	if _tie.has(name):
		return [name]
	var out: PackedStringArray = []
	while _tie.has(name + str(out.size())):
		out.append(name + str(out.size()))
	return out


func number(name: String) -> int:
	var x: int = 0
	var all: PackedStringArray = ports_of(name)
	for i in all.size():
		var l: int = level(all[i])
		if l < 0:
			return -1
		x |= l << i
	return x


func set_number(name: String, x: int) -> void:
	var all: PackedStringArray = ports_of(name)
	for i in all.size():
		put(all[i], volts * (x >> i & 1))


# ---------------------------------------------------------------- a whole test

## {ok, why, rows, got}
static func check(s: Dictionary, test: Dictionary, opened: Dictionary = {}) -> Dictionary:
	var b: SheetBench = SheetBench.new(s, float(test.get("v", 10.0)), opened)
	if b.why == "":
		b.why = b.table(test["x"]) if test["t"] == "table" else b.steps(test["x"])
	if b.why == "" and b.c.status != 0:
		b.why = "The solver says: " + ElCircuit.STATUS[clampi(b.c.status, 0, 5)]
	return {"ok": b.why == "", "why": b.why, "rows": b.rows, "got": b.got}


func table(text: String) -> String:
	var held: Dictionary = {}
	var only: Array = []
	var asks: Array = [] # [name of the output or "", SheetLogic, text]
	for piece: String in text.split(";", false):
		var t: String = piece.strip_edges()
		if t.begins_with("with "):
			for w: String in t.substr(5).split(" ", false):
				held[w.get_slice("=", 0)] = w.get_slice("=", 1)
			continue
		var equal: RegExMatch = RegEx.create_from_string("^([\\w.]+)\\s*=(?!=)(.*)$").search(t)
		var l: SheetLogic = SheetLogic.new(t.substr(5) if t.begins_with("only ") else equal.get_string(2) if equal != null else t)
		if l.why != "":
			return l.why
		for n: String in l.names() + (PackedStringArray([equal.get_string(1)]) if equal != null else PackedStringArray()):
			if ports_of(n).is_empty():
				return "There is no port %s" % n
		if t.begins_with("only "):
			only.append(l)
		else:
			asks.append([equal.get_string(1) if equal != null else "", l, t])
	for name: String in held:
		var bad: String = _enter(name, held[name])
		if bad != "":
			return bad
	var ins: PackedStringArray = []
	for q: Dictionary in flat["ports"]:
		if q["d"] == "in" and not held.has(q["n"]) and not held.has(String(q["n"]).rstrip("0123456789")):
			ins.append(q["n"])
	if asks.is_empty():
		return "The table says nothing about an output"
	if ins.size() > 20:
		return "%d inputs are too many for a table" % ins.size()
	var names: Dictionary = {}
	for a: Array in asks:
		for n: String in (a[1] as SheetLogic).names():
			names[n] = ports_of(n)
		if a[0] != "":
			names[a[0]] = ports_of(a[0])
	for l: SheetLogic in only:
		for n: String in l.names():
			names[n] = ports_of(n)
	run(settle)
	var all: int = 1 << ins.size()
	var pick: RandomNumberGenerator = RandomNumberGenerator.new()
	pick.seed = 5
	for k in mini(all, ROWS):
		var x: int = k if all <= ROWS else all - 1 if k == 1 else 0 if k == 0 else pick.randi() % all
		var wants: Dictionary = {}
		for i in ins.size():
			wants[ins[i]] = x >> i & 1
		for name: String in held:
			for i in ports_of(name).size():
				wants[ports_of(name)[i]] = int(held[name]) >> i & 1 if String(held[name]).is_valid_int() else 0
		if not only.all(func(l: SheetLogic) -> bool: return l.of(_env(names, wants)) != 0):
			continue
		for i in ins.size():
			put(ins[i], volts * (x >> i & 1))
		run(settle)
		rows += 1
		var bad: String = _row(asks, names, wants)
		if bad != "":
			return "With %s: %s" % [", ".join(Array(ins).map(func(n: String) -> String: return "%s = %d" % [n, wants[n]])), bad]
	return "" if rows > 0 else "The table leaves out every row"


## Numbers for all names: inputs as they were set, outputs as they stand.
func _env(names: Dictionary, wants: Dictionary, look: bool = false) -> Dictionary:
	var out: Dictionary = {}
	for n: String in names:
		var x: int = 0
		for i in (names[n] as PackedStringArray).size():
			var port: String = names[n][i]
			var l: int = wants[port] if wants.has(port) else level(port) if look else 0
			if l < 0:
				return {"": port}
			x |= l << i
		out[n] = x
	return out


func _row(asks: Array, names: Dictionary, wants: Dictionary) -> String:
	var env: Dictionary = _env(names, wants, true)
	if env.has(""):
		return "no clear level stands at %s, %.1f V" % [env[""], at(env[""])]
	for a: Array in asks:
		var want: int = (a[1] as SheetLogic).of(env)
		if a[0] == "" and want == 0:
			return "%s is not so: %s" % [a[2], ", ".join((a[1] as SheetLogic).names().slice(0, 6) as Array)]
		if a[0] != "" and env[a[0]] != want & (1 << (names[a[0]] as PackedStringArray).size()) - 1:
			return "%s is %d, it should be %d" % [a[0], env[a[0]], want]
	return ""


# ---------------------------------------------------------------- one step after the other

func steps(text: String) -> String:
	var waiting: bool = true
	var fresh: Dictionary = {} # ports that were set and have not been felt yet
	var all: PackedStringArray = text.split(" ", false)
	if all.size() > TOKENS:
		return "%d steps are too many" % all.size()
	for word: String in all:
		if word.contains(":="): # only where there is such a port
			if not _tie.has(word.get_slice(":=", 0)):
				continue
			word = word.replace(":=", "=")
		var bad: String = ""
		if word.contains("?"):
			if waiting:
				run(settle)
				waiting = false
			fresh.clear()
			bad = _ask(word.get_slice("?", 0), word.get_slice("?", 1))
			rows += 1
		elif word.contains("^"):
			if ports_of(word.get_slice("^", 0)).size() != 1:
				return "There is no port %s" % word.get_slice("^", 0)
			run(settle)
			for _i in clampi(word.get_slice("^", 1).to_int(), 0, 1000) if word.get_slice("^", 1) != "" else 1:
				put(word.get_slice("^", 0), volts)
				run(PULSE)
				put(word.get_slice("^", 0), 0.0)
				run(PULSE)
			waiting = true
		elif word.contains("="):
			if fresh.has(word.get_slice("=", 0)): # the same one again: the level before has to arrive first
				run(settle)
				fresh.clear()
			fresh[word.get_slice("=", 0)] = true
			bad = _enter(word.get_slice("=", 0), word.get_slice("=", 1))
			waiting = true
		else:
			bad = "\"%s\" is neither a value nor a question" % word
		if bad != "":
			return bad
	return ""


func _enter(name: String, to: String) -> String:
	match name:
		"wait":
			run(clampf(to.to_float(), 0.0, LONG))
			return ""
		"settle":
			settle = clampf(to.to_float(), 0.001, LONG)
			return ""
		"off":
			c.tie(0, [0.0, 1.0e6])
			for port: String in _tie:
				if c.ties[_tie[port]][2][1] < FREE:
					put(port, 0.0)
			run(0.1)
			_dead(clampf(to.to_float(), 0.0, LONG))
			return ""
		"supply":
			c.tie(0, [maxf(to.to_float(), 0.0), 0.05])
			return ""
		"temp":
			c.env["temp"] = clampf(to.to_float(), -40.0, 2000.0)
			return ""
		"light":
			c.env["light"] = clampf(to.to_float(), 0.0, 1.0)
			return ""
		"load", "pull":
			if not _tie.has(to.get_slice(":", 0)):
				return "There is no port %s" % to.get_slice(":", 0)
			c.tie(_tie[to.get_slice(":", 0)] + _tie.size() * (1 if name == "load" else 2), [maxf(to.get_slice(":", 1).to_float(), 0.01)])
			return ""
	var all: PackedStringArray = ports_of(name)
	if all.is_empty():
		return "There is no port %s" % name
	if to == "~":
		for port: String in all:
			put(port, 0.0, FREE)
	elif to.ends_with("V"):
		put(all[0], clampf(to.to_float(), -60.0, 60.0))
	elif to.ends_with("%"):
		put(all[0], ElSensors.volts_for(to.to_float() / 100.0))
	elif to.is_valid_int():
		set_number(name, to.to_int())
	else:
		return "%s cannot be set to \"%s\"" % [name, to]
	return ""


## Everything runs empty; then the supply comes back.
func _dead(seconds: float) -> void:
	var kept: Array = c.ties
	run(seconds)
	var parts: Array = c.parts
	var env: Dictionary = c.env
	for p: Dictionary in parts:
		p.erase("in")
	c = ElCircuit.new()
	c.env = env
	c.setup(parts, flat["on"], kept, (flat["nets"] as Array).size())
	c.tie(0, [volts, 0.05])


func _note(what: String, found: String, right: bool, wanted: String) -> String:
	got.append([what, found, right])
	return "" if right else "%s is %s, it should be %s" % [what, found, wanted]


func _ask(name: String, want: String) -> String:
	if name == "burnt":
		var gone: int = c.parts.filter(func(p: Dictionary) -> bool: return p.get("burnt", false)).size()
		return _note("The number of burnt parts", str(gone), gone == want.to_int() or (want == "1" and gone > 0), want)
	if name == "I":
		run(0.1)
		return _span("The current of the supply", -float(c.tie_seen[0]["a"]), want, "A")
	if name.begins_with("K") and name.substr(1).is_valid_int():
		var all: Array = range(c.parts.size()).filter(func(i: int) -> bool: return c.parts[i]["k"] == "relay_board")
		var k: int = name.substr(1).to_int()
		if k < 1 or k > all.size():
			return "There is no relay module for %s" % name
		var closed: int = int(c.parts[all[k - 1]].get("in", false))
		return _note("Contact " + name, "closed" if closed else "open", closed == want.to_int(), "closed" if want == "1" else "open")
	var all: PackedStringArray = ports_of(name)
	if all.is_empty():
		return "There is no port %s" % name
	if want == "x":
		return _note(name, "a clear level" if number(name) >= 0 else "no clear level", number(name) < 0, "no clear level")
	if want.ends_with("Hz") or want.ends_with("%"):
		return _pace(name, want)
	if want.contains("V"):
		return _span(name, at(name), want.replace("V", ""), "V")
	if not want.is_valid_int():
		return "\"%s\" is nothing that can stand at %s" % [want, name]
	var x: int = number(name)
	return _note(name, str(x) if x >= 0 else "no clear level, %.1f V" % at(all[0]), x == want.to_int(), want)


func _span(what: String, x: float, want: String, unit: String) -> String:
	var right: bool = x > want.substr(1).to_float() if want.begins_with(">") else x < want.substr(1).to_float() if want.begins_with("<") else x >= want.get_slice("..", 0).to_float() and x <= want.get_slice("..", 1).to_float()
	return _note(what, ElParts.figure(x, unit), right, "%s %s" % [want.replace("..", " to ").replace(">", "over ").replace("<", "under "), unit])


## How often a port rises in a second, or what share of the time it is high: within a tenth, or five hundredths.
func _pace(name: String, want: String) -> String:
	var seconds: float = clampf(8.0 / maxf(want.to_float(), 0.5), 1.0, 12.0) if want.ends_with("Hz") else 1.0
	var high: int = 0
	var rises: int = 0
	var last: bool = at(name) > volts * 0.5
	var n: int = 0
	for _i in roundi(seconds * 10.0):
		c.run(0.1, 12000, 200, PackedInt32Array([_net[name], 1]))
		for k in c.trace.size() / 2:
			var now: bool = c.trace[2 * k] - c.trace[2 * k + 1] > volts * 0.5
			rises += int(now and not last)
			high += int(now)
			last = now
			n += 1
	if want.ends_with("Hz"):
		return _note(name, "%.2f times a second" % (rises / seconds), absf(rises / seconds - want.to_float()) <= maxf(want.to_float() * 0.12, 0.6 / seconds), want)
	return _note(name, "high for %.0f %% of the time" % (100.0 * high / maxi(n, 1)), absf(100.0 * high / maxi(n, 1) - want.to_float()) <= 6.0, want)


# ---------------------------------------------------------------- what the tests of a design are

## Tests out of a save or file; what makes no sense is left out.
static func read(v: Variant) -> Array:
	var out: Array = []
	for raw: Variant in v if v is Array else []:
		if out.size() < 24 and raw is Dictionary and raw.get("x") is String and raw["x"].length() <= 2000 and raw.get("t") in ["table", "steps"]:
			out.append({"n": Designs.clean(str(raw.get("n", "Test"))), "t": raw["t"], "x": raw["x"].replace("\n", " "), "v": clampf(float(raw["v"]) if raw.get("v") is float or raw.get("v") is int else 10.0, 3.0, 60.0)})
	return out
