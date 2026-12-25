class_name SheetText
extends RefCounted
## A sheet as text, one part a line. The official blueprints are written in it and any sheet can be shown in it.
##
##   in A@1 B@2          ports: in, out or io, and the screw of a housing
##   r:4.7k A b          a part, its value, and the nets in the order of its pins. "." leaves a pin free
##   npn b c -           + and - are the supply; pins that only feed a part are not written
##   ic_counter C=clk Q0=x      or pin by pin
##   BP-005(make=2) A B Y       a circuit inside of this one, with its settings
##   ?make=0 ...         only when that is so;   @i<n ... once for i = 0, 1 ... n-1
##   {i+1} is worked out, {$i} is the letter A, B, C ...;   [i<4 D{i}=d{i}] the same within a line
##   join a b            makes two nets one

const SHORT: Dictionary = {"r": "carbon_resistor", "rp": "precision_resistor", "rw": "power_resistor", "pot": "potentiometer", "c": "ceramic_capacitor", "cf": "film_capacitor", "ce": "electrolytic_capacitor", "d": "signal_diode",
	"dr": "rectifier_diode", "dz": "zener_diode", "npn": "npn_transistor", "pnp": "pnp_transistor", "nmos": "nmos_transistor", "pmos": "pmos_transistor", "opamp": "operational_amplifier", "reg": "voltage_regulator",
	"relay": "signal_relay", "dip": "dip_switch", "clock": "clock_module"}
const FEEDS: Dictionary = {"VCC": "+", "V+": "+", "VM": "+", "GND": "-", "V-": "-"}
const POWERS: Dictionary = {"p": 1e-12, "n": 1e-9, "u": 1e-6, "m": 1e-3, "k": 1e3, "M": 1e6}
const LINES: int = 600


## {sheet, why}: why names the line that makes no sense.
static func read(text: String, v: Dictionary = {}) -> Dictionary:
	var s: Dictionary = Sheet.fresh()
	var joins: Array = []
	for row: String in text.split("\n"):
		var why: String = "" if row.strip_edges().begins_with("//") else _line(s, joins, row.strip_edges(), v)
		if why != "":
			return {"sheet": {}, "why": "%s: %s" % [row.strip_edges(), why]}
	for j: Array in joins:
		var a: String = j[0]
		var b: String = j[1]
		if Sheet.fixed(s, a) and Sheet.fixed(s, b):
			return {"sheet": {}, "why": "%s and %s cannot be one net" % j}
		Sheet.rename_net(s, b if Sheet.fixed(s, a) else a, a if Sheet.fixed(s, a) else b)
	if (s["parts"] as Array).size() > Sheet.PARTS_MAX:
		return {"sheet": {}, "why": "Too many parts"}
	return {"sheet": s, "why": ""}


static func _line(s: Dictionary, joins: Array, row: String, v: Dictionary) -> String:
	if row == "":
		return ""
	if row.begins_with("?"):
		var on: Variant = holds(row.get_slice(" ", 0).substr(1), v)
		return "what is asked makes no sense" if on == null else _line(s, joins, row.substr(row.find(" ") + 1).strip_edges(), v) if on else ""
	if row.begins_with("@"):
		var head: String = row.get_slice(" ", 0).substr(1)
		var times: int = mini(number(head.get_slice("<", 1), v), 64)
		for i in times:
			var why: String = _line(s, joins, row.substr(row.find(" ") + 1).strip_edges(), v.merged({head.get_slice("<", 0): i}, true))
			if why != "":
				return why
		return ""
	var words: PackedStringArray = fill(row, v).split(" ", false)
	if (s["parts"] as Array).size() >= LINES:
		return "too many parts"
	var tail: PackedStringArray = words.slice(1)
	if Sheet.DIRS.has(words[0]):
		for w: String in tail:
			var screw: int = w.get_slice("@", 1).to_int() if w.contains("@") else 0
			if Sheet.clean(w.get_slice("@", 0)) != w.get_slice("@", 0) or not Sheet.port(s, w.get_slice("@", 0)).is_empty():
				return "%s cannot be the name of a port" % w
			s["ports"].append({"n": w.get_slice("@", 0), "d": words[0], "s": screw if screw <= 12 else 0, "x": 0, "y": 0})
		return ""
	if words[0] == "join":
		joins.append([tail[0], tail[1]])
		return ""
	return _part(s, words[0], tail)


static func _part(s: Dictionary, word: String, tail: PackedStringArray) -> String:
	var p: Dictionary = {"k": word, "x": 0, "y": 0, "r": 0, "n": {}}
	if word.begins_with("BP-") or RegEx.create_from_string("^d\\d+!").search(word) != null:
		var id: String = word.get_slice("(", 0)
		if not Modules.sound(id.get_slice("!", 0)):
			return "there is no %s" % id
		var given: Dictionary = {}
		for x: String in word.get_slice("(", 1).trim_suffix(")").split(",", false) if word.contains("(") else PackedStringArray():
			given[x.get_slice("=", 0)] = x.get_slice("=", 1).to_int()
		p.merge({"k": "m:" + id.get_slice("!", 0), "rev": id.get_slice("!", 1).to_int() if id.contains("!") else 0, "v": Modules.values(id.get_slice("!", 0), given)}, true)
	else:
		var kind: String = word.get_slice(":", 0).get_slice("#", 0)
		kind = "g:" + kind if Sheet.GATES.has("g:" + kind) else SHORT.get(kind, kind)
		p["k"] = kind
		if not Sheet.GATES.has(kind):
			if not ElParts.has(kind):
				return "nobody knows a %s" % kind
			if kind == "dip_switch" and word.contains("#"):
				p["bits"] = word.get_slice("#", 1).to_int()
			elif ElParts.of(kind).has("sets"):
				p["set"] = word.get_slice("#", 1).to_int() if word.contains("#") else nearest(kind, word.get_slice(":", 1)) if word.contains(":") else int(ElParts.USUAL.get(kind, 0))
	var pins: PackedStringArray = Sheet.pins(p)
	var row: Array = Array(pins).filter(func(x: String) -> bool: return Sheet.is_module(p["k"]) or not FEEDS.has(x))
	if not Sheet.is_module(p["k"]):
		for x: String in pins:
			if FEEDS.has(x):
				p["n"][x] = FEEDS[x]
	var at: int = 0
	for w: String in tail:
		var named: bool = w.contains("=")
		var pin: String = w.get_slice("=", 0) if named else String(row[at]) if at < row.size() else ""
		at += int(not named)
		if not pins.has(pin):
			return "it has no pin %s" % w
		var net: String = w.get_slice("=", 1) if named else w
		if net == ".":
			p["n"].erase(pin)
		else:
			if Sheet.clean(net) != net:
				return "%s cannot be the name of a net" % net
			p["n"][pin] = net
	s["parts"].append(p)
	return ""


## The setting whose value is next to "4.7k", "green" or "5".
static func nearest(kind: String, word: String) -> int:
	var e: Dictionary = ElParts.of(kind)
	if e["unit"] == "colour":
		return maxi(0, ElParts.COLOURS.find_custom(func(x: Array) -> bool: return x[0] == word))
	var x: float = word.to_float() * float(POWERS.get(word.right(1), 1.0))
	var best: int = 0
	for i in (e["sets"] as Array).size():
		if absf(log(maxf(e["sets"][i], 1e-15) / maxf(x, 1e-15))) < absf(log(maxf(e["sets"][best], 1e-15) / maxf(x, 1e-15))):
			best = i
	return best


# ---------------------------------------------------------------- small sums with whole numbers

## Everything in braces worked out, everything in square brackets as often as it says.
static func fill(row: String, v: Dictionary) -> String:
	var at: int = 0
	while row.find("[", at) >= 0:
		var a: int = row.find("[", at)
		var b: int = row.find("]", a)
		if b < 0:
			break
		var inner: String = row.substr(a + 1, b - a - 1)
		var head: String = inner.get_slice(" ", 0)
		if not head.contains("<"): # the place of a list
			at = b
			continue
		var often: PackedStringArray = []
		for i in clampi(number(head.get_slice("<", 1), v), 0, 256):
			often.append(fill(inner.substr(head.length() + 1), v.merged({head.get_slice("<", 0): i}, true)))
		row = row.left(a) + " ".join(often) + row.substr(b + 1)
	var out: String = ""
	var from: int = 0
	while true:
		var a: int = row.find("{", from)
		var b: int = row.find("}", a)
		if a < 0 or b < 0:
			return out + row.substr(from)
		var inner: String = row.substr(a + 1, b - a - 1)
		out += row.substr(from, a - from) + (char(65 + number(inner.substr(1), v)) if inner.begins_with("$") else str(number(inner, v)))
		from = b + 1
	return out


## "n-2", "i*4+1": from left to right, one after the other. / rounds down, % is what is left over, ^ a power.
static func number(text: String, v: Dictionary) -> int:
	var out: int = 0
	var sign_now: String = "+"
	var word: String = ""
	for c: String in text.replace(" ", "") + "+":
		if not c in ["+", "-", "*", "/", "%", "^"]:
			word += c
			continue
		var x: int = int(v[word]) if v.has(word) else word.to_int()
		match sign_now:
			"+": out += x
			"-": out -= x
			"*": out *= x
			"/": out = out / x if x != 0 else 0
			"%": out = out % x if x != 0 else 0
			"^": out = roundi(pow(out, clampi(x, 0, 30)))
		sign_now = c
		word = ""
	return out


## "make=0", "i>=n", "n<4", "n<4|i>2" for one or the other: null when it is no such question.
static func holds(text: String, v: Dictionary) -> Variant:
	if text.contains("|"):
		var each: Array = Array(text.split("|")).map(func(x: String) -> Variant: return holds(x, v))
		return null if each.has(null) else each.has(true)
	for sign_now: String in ["!=", "<=", ">=", "<", ">", "="]:
		if text.contains(sign_now):
			var a: int = number(text.get_slice(sign_now, 0), v)
			var b: int = number(text.get_slice(sign_now, 1), v)
			match sign_now:
				"!=": return a != b
				"<=": return a <= b
				">=": return a >= b
				"<": return a < b
				">": return a > b
			return a == b
	return null


# ---------------------------------------------------------------- writing

static func values_text(v: Dictionary) -> String:
	return "" if v.is_empty() else "(%s)" % ",".join(v.keys().map(func(k: String) -> String: return "%s=%d" % [k, v[k]]))


## One part as a line.
static func part(p: Dictionary) -> String:
	var kind: String = p["k"]
	var word: String = kind
	if Sheet.GATES.has(kind):
		word = kind.substr(2)
	elif Sheet.is_module(kind):
		word = kind.substr(2) + ("!%d" % int(p.get("rev", 0)) if not Modules.official(kind.substr(2)) else "") + values_text(p.get("v", {}))
	else:
		word = SHORT.find_key(kind) if SHORT.find_key(kind) != null else kind
		if kind == "dip_switch":
			word += "#%d" % int(p.get("bits", 0))
		elif ElParts.of(kind).has("sets"):
			word += "#%d" % int(p.get("set", 0))
	var out: PackedStringArray = [word]
	for pin: String in Sheet.pins(p):
		var net: String = p["n"].get(pin, "")
		if Sheet.is_module(kind) or not FEEDS.has(pin):
			out.append("." if net == "" else net)
		elif net != FEEDS[pin]:
			out.append("%s=%s" % [pin, "." if net == "" else net])
	return " ".join(out)


static func write(s: Dictionary) -> String:
	var out: PackedStringArray = []
	for q: Dictionary in s["ports"]:
		out.append("%s %s%s" % [q["d"], q["n"], "@%d" % q["s"] if q["s"] > 0 else ""])
	for p: Dictionary in s["parts"]:
		out.append(part(p))
	return "\n".join(out)
