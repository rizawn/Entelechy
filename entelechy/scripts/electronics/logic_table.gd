class_name LogicTable
extends RefCounted
## One output as a table of its inputs, and gates for it: the fewest terms by the way of Quine and McCluskey, as a sum
## of products or in NAND gates alone. What comes out is short, not proven to be the shortest there is; whatever is
## drawn is compared with the table on the solver before it is handed over (see proven).

const MOST: int = 6 # inputs
const ANY: int = 2 # a row that does not matter

var names: PackedStringArray = [] # the first is the smallest bit of a row
var out: String = "Y"
var rows: PackedByteArray = [] # 0, 1 or ANY
var why: String = ""


## "Y = A & !B | C". A name behind "?" says when it does not matter: "Y = A | B ? A & B".
static func from_text(text: String) -> LogicTable:
	var t: LogicTable = LogicTable.new()
	var equal: RegExMatch = RegEx.create_from_string("^\\s*([A-Za-z_]\\w*)\\s*=(?!=)(.*)$").search(text)
	var rest: String = text if equal == null else equal.get_string(2)
	t.out = "Y" if equal == null else equal.get_string(1)
	var says: SheetLogic = SheetLogic.new(rest.get_slice("?", 0))
	var free: SheetLogic = SheetLogic.new(rest.get_slice("?", 1)) if rest.contains("?") else null
	t.why = says.why if says.why != "" or free == null else free.why
	if t.why != "":
		return t
	t.names = says.names()
	for n: String in free.names() if free != null else PackedStringArray():
		if not t.names.has(n):
			t.names.append(n)
	t.names.sort()
	if t.names.is_empty() or t.names.size() > MOST:
		t.why = "1 to %d inputs, this has %d" % [MOST, t.names.size()]
	elif t.names.has(t.out):
		t.why = "%s stands on both sides: that is a memory, not a table" % t.out
	if t.why != "":
		return t
	for x in 1 << t.names.size():
		var env: Dictionary = t.env(x)
		t.rows.append(ANY if free != null and free.of(env) != 0 else int(says.of(env) & 1))
	return t


## An empty table for so many inputs.
static func blank(many: int) -> LogicTable:
	var t: LogicTable = LogicTable.new()
	for i in clampi(many, 1, MOST):
		t.names.append(String.chr(65 + i))
	t.rows.resize(1 << t.names.size())
	return t


## What a drawing really does: every row tried on the solver. For one output of a sheet without memory.
static func measured(sheet: Dictionary, port: String) -> LogicTable:
	var t: LogicTable = LogicTable.new()
	t.out = port
	for q: Dictionary in sheet["ports"]:
		if q["d"] == "in":
			t.names.append(q["n"])
	if t.names.is_empty() or t.names.size() > MOST:
		t.why = "1 to %d inputs, this has %d" % [MOST, t.names.size()]
		return t
	var b: SheetBench = SheetBench.new(sheet)
	t.why = b.why
	var seen: Dictionary = {}
	var way: Array = range(1 << t.names.size())
	for x in 1 << t.names.size(): # every row again, come to from each of its neighbours: a memory gives itself away
		for i in t.names.size():
			way.append_array([x ^ 1 << i, x])
	for x: int in way if t.why == "" else []:
		for i in t.names.size():
			b.put(t.names[i], b.volts * (x >> i & 1))
		b.run(b.settle)
		var l: int = b.level(port)
		if l < 0:
			t.why = "%s is neither high nor low with %s" % [port, t.row_text(x)]
			return t
		if seen.get(x, l) != l:
			t.why = "%s depends on what was before: that is a memory, not a table" % port
			return t
		seen[x] = l
	for x in seen.size():
		t.rows.append(seen[x])
	return t


func env(x: int) -> Dictionary:
	var e: Dictionary = {}
	for i in names.size():
		e[names[i]] = x >> i & 1
	return e


func row_text(x: int) -> String:
	return " ".join(Array(names).map(func(n: String) -> String: return "%s=%d" % [n, x >> names.find(n) & 1]))


# ---------------------------------------------------------------- the fewest terms

## Terms that cover every 1 and no 0: [[bits, which inputs matter], ...]. [] is always low, [[0, 0]] always high.
func terms() -> Array:
	var ones: Array = range(rows.size()).filter(func(x: int) -> bool: return rows[x] == 1)
	if ones.is_empty():
		return []
	var all: int = rows.size() - 1
	var now: Dictionary = {}
	for x in rows.size():
		if rows[x] != 0:
			now[Vector2i(x, all)] = true
	var prime: Array = []
	while not now.is_empty():
		var next: Dictionary = {}
		var used: Dictionary = {}
		for a: Vector2i in now:
			for i in names.size():
				var b: Vector2i = Vector2i(a.x ^ 1 << i, a.y)
				if a.y >> i & 1 and now.has(b):
					used[a] = true
					next[Vector2i(a.x & ~(1 << i), a.y & ~(1 << i))] = true
		prime.append_array(now.keys().filter(func(a: Vector2i) -> bool: return not used.has(a)))
		now = next
	prime.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return _bits(a.y) < _bits(b.y) or _bits(a.y) == _bits(b.y) and (a.y < b.y or a.y == b.y and a.x < b.x))
	var picked: Array = []
	var open: Array = ones.duplicate()
	for x: int in ones: # a one that only a single term reaches settles that term
		var by: Array = prime.filter(func(a: Vector2i) -> bool: return x & a.y == a.x)
		if by.size() == 1 and not picked.has(by[0]):
			picked.append(by[0])
	open = open.filter(func(x: int) -> bool: return not picked.any(func(a: Vector2i) -> bool: return x & a.y == a.x))
	while not open.is_empty(): # then always the one that reaches the most of what is left
		var best: Vector2i = prime[0]
		var most: int = -1
		for a: Vector2i in prime:
			var n: int = open.filter(func(x: int) -> bool: return x & a.y == a.x).size()
			if n > most:
				most = n
				best = a
		picked.append(best)
		open = open.filter(func(x: int) -> bool: return x & best.y != best.x)
	return picked.map(func(a: Vector2i) -> Array: return [a.x, a.y])


static func _bits(x: int) -> int:
	var n: int = 0
	while x > 0:
		n += x & 1
		x >>= 1
	return n


func text(list: Array = terms()) -> String:
	if list.is_empty():
		return "%s = 0" % out
	return "%s = %s" % [out, " | ".join(list.map(func(t: Array) -> String:
		var word: String = " & ".join(range(names.size()).filter(func(i: int) -> bool: return int(t[1]) >> i & 1 == 1).map(func(i: int) -> String: return ("" if int(t[0]) >> i & 1 else "!") + names[i]))
		return "1" if word == "" else "(%s)" % word if list.size() > 1 and word.contains("&") else word))]


# ---------------------------------------------------------------- as gates

## A sheet of it: gates with two inputs, or only NAND. {} with `why` set when no gate is needed.
func sheet(nand: bool) -> Dictionary:
	var list: Array = terms()
	if list.is_empty() or int(list[0][1]) == 0:
		why = "It is always %s: that takes no gate" % ("low" if list.is_empty() else "high")
		return {}
	var lines: PackedStringArray = []
	for i in names.size():
		lines.append("in %s@%d" % [names[i], i + 1])
	lines.append("out %s@%d" % [out, names.size() + 1])
	var g: Gates = Gates.new(lines, nand)
	var ends: Array = list.map(func(t: Array) -> Array: return range(names.size()).filter(func(i: int) -> bool: return int(t[1]) >> i & 1 == 1).map(func(i: int) -> String: return names[i] if int(t[0]) >> i & 1 else "!" + names[i]))
	if not nand:
		var sums: Array = ends.map(func(e: Array) -> String: return g.tree("and", e.map(g.of)))
		g.last(g.tree("or", sums), out)
	elif ends.size() == 1:
		g.last(g.inverse(g.nand_of(ends[0])), out)
	else: # a sum of products is a NAND of NANDs
		g.last(g.nand_of(ends.map(func(e: Array) -> String: return "=" + (g.nand_of(e) if e.size() > 1 else g.of(e[0].substr(1) if e[0].begins_with("!") else "!" + e[0])))), out)
	var r: Dictionary = SheetText.read("\n".join(g.lines), {})
	why = r["why"]
	if why != "":
		return {}
	SheetLayout.arrange(r["sheet"])
	return r["sheet"]


## Whether a sheet does what the table says: "" or the first row where not. Rows that do not matter are left out.
func proven(s: Dictionary) -> String:
	var b: SheetBench = SheetBench.new(s)
	if b.why != "":
		return b.why
	for x in rows.size():
		for i in names.size():
			b.put(names[i], b.volts * (x >> i & 1))
		b.run(b.settle)
		if rows[x] != ANY and b.level(out) != rows[x]:
			return "With %s it gives %s, wanted is %d" % [row_text(x), SheetCanvas.MARKS.get(b.level(out), "nothing"), rows[x]]
	return ""


## Gates of a drawing without which every output stays what it is, found by trying: numbers of parts. For drawings
## without memory; [] also when there are too many inputs to try.
static func idle_gates(sheet_: Dictionary) -> Array:
	var outs: Array = (sheet_["ports"] as Array).filter(func(q: Dictionary) -> bool: return q["d"] == "out")
	var was: Array = outs.map(func(q: Dictionary) -> LogicTable: return measured(sheet_, q["n"]))
	if was.any(func(t: LogicTable) -> bool: return t.why != ""):
		return []
	var found: Array = []
	for i in (sheet_["parts"] as Array).size():
		if not Sheet.GATES.has(sheet_["parts"][i]["k"]):
			continue
		var pins: PackedStringArray = Sheet.pins(sheet_["parts"][i])
		var to: String = sheet_["parts"][i]["n"].get(pins[-1], "")
		for k in pins.size() - 1: # an input led straight to where the output goes
			var other: Dictionary = sheet_.duplicate(true)
			var from: String = other["parts"][i]["n"].get(pins[k], "")
			if from == "" or to == "":
				break
			other["parts"].remove_at(i)
			if outs.any(func(q: Dictionary) -> bool: return q["n"] == to):
				continue # the port would lose its name: the gate in front of it is asked instead
			for p: Dictionary in other["parts"]:
				for pin: String in p["n"]:
					if p["n"][pin] == to:
						p["n"][pin] = from
			var now: Array = outs.map(func(q: Dictionary) -> LogicTable: return measured(other, q["n"]))
			if range(outs.size()).all(func(o: int) -> bool: return now[o].why == "" and now[o].rows == was[o].rows):
				found.append(i)
				break
	return found


# ---------------------------------------------------------------- a map for the eye

## Rows and columns of a map for 2 to 4 inputs, each neighbour different in one input: {across, down, at: rows of row numbers}.
func map() -> Dictionary:
	var n: int = names.size()
	if n < 2 or n > 4:
		return {}
	var gray: Callable = func(bits: int) -> Array: return range(1 << bits).map(func(i: int) -> int: return i ^ i >> 1)
	var low: int = 2 if n > 2 else 1 # inputs across
	return {"across": gray.call(low), "down": gray.call(n - low), "low": low, "at": gray.call(n - low).map(func(d: int) -> Array: return gray.call(low).map(func(a: int) -> int: return d << low | a))}


## Writes gates as lines of a sheet; equal ones are made once.
class Gates extends RefCounted:
	var lines: PackedStringArray
	var nand: bool
	var _made: Dictionary = {}
	var _n: int = 0

	func _init(l: PackedStringArray, only_nand: bool) -> void:
		lines = l
		nand = only_nand

	func gate(kind: String, a: String, b: String) -> String:
		var key: String = "%s %s" % [kind, " ".join([a, b] if a < b else [b, a])]
		if not _made.has(key):
			_n += 1
			_made[key] = "w%d" % _n
			lines.append("%s %s w%d" % [kind, "%s %s" % [a, b] if kind != "not" else a, _n])
		return _made[key]

	func inverse(net: String) -> String:
		return gate("nand", net, net) if nand else gate("not", net, net)

	## "A", "!A" or "=net" as a net.
	func of(word: String) -> String:
		return word.substr(1) if word.begins_with("=") else inverse(word.substr(1)) if word.begins_with("!") else word

	func tree(kind: String, ends: Array) -> String:
		var all: Array = ends.duplicate()
		while all.size() > 1:
			all.append(gate(kind, all.pop_front(), all.pop_front()))
		return all[0]

	func nand_of(words: Array) -> String:
		var all: Array = words.map(of)
		while all.size() > 2:
			all.append(inverse(gate("nand", all.pop_front(), all.pop_front())))
		return gate("nand", all[0], all[-1])

	func last(net: String, out: String) -> void:
		var line: int = Array(lines).find_custom(func(l: String) -> bool: return l.ends_with(" " + net) and net.begins_with("w"))
		if line >= 0 and not Array(lines).any(func(l: String) -> bool: return l != lines[line] and l.split(" ").slice(1).has(net)):
			lines[line] = lines[line].trim_suffix(net) + out
		else:
			lines.append("join %s %s" % [net, out] if net.begins_with("w") else "not %s back\nnot back %s" % [net, out] if not nand else "nand %s %s back\nnand back back %s" % [net, net, out])
