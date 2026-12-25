class_name Sheet
extends RefCounted
## The drawing of a circuit, the one truth behind breadboard, board and bill: which pin of which part hangs on
## which net. Where a part stands and how it is turned are only looks.
##
## sheet: {parts: [{k, x, y, r, n: {pin: net}, set, text, bits, on, rev, v}], ports: [{n, d, s, x, y}]}
##   k      a component of ElParts; a gate, "g:nand"; or a module, "m:BP-005" or "m:d12" with rev and v
##   n      nets by name. "+" and "-" are the supply everywhere, inside of modules too
##   ports  what leads outside: d "in", "out" or "io", s the screw of a housing, 0 for none

const PARTS_MAX: int = 200
const PORTS_MAX: int = 64
const NAME_MAX: int = 20
const WIDE: int = 2000 # grid steps to each side
const DIRS: PackedStringArray = ["in", "out", "io"]

const SIX: Array = [["1A", "1Y"], ["2A", "2Y"], ["3A", "3Y"], ["4A", "4Y"], ["5A", "5Y"], ["6A", "6Y"]]
const FOUR: Array = [["1A", "1B", "1Y"], ["2A", "2B", "2Y"], ["3A", "3B", "3Y"], ["4A", "4B", "4Y"]]
## Gates one can draw singly: their pins, and which pins of which chip are such a gate. Whoever makes the board packs them.
const GATES: Dictionary = {
	"g:not": {"name": "NOT", "pins": ["A", "Y"], "chip": "ic_inverter", "units": SIX},
	"g:schmitt": {"name": "Schmitt NOT", "pins": ["A", "Y"], "chip": "ic_schmitt", "units": SIX},
	"g:and": {"name": "AND", "pins": ["A", "B", "Y"], "chip": "ic_and", "units": FOUR},
	"g:or": {"name": "OR", "pins": ["A", "B", "Y"], "chip": "ic_or", "units": FOUR},
	"g:nand": {"name": "NAND", "pins": ["A", "B", "Y"], "chip": "ic_nand", "units": FOUR},
	"g:nor": {"name": "NOR", "pins": ["A", "B", "Y"], "chip": "ic_nor", "units": FOUR},
	"g:xor": {"name": "XOR", "pins": ["A", "B", "Y"], "chip": "ic_xor", "units": FOUR},
	"g:xnor": {"name": "XNOR", "pins": ["A", "B", "Y"], "chip": "ic_xnor", "units": FOUR},
	"g:tri": {"name": "Three-state", "pins": ["A", "E", "Y"], "chip": "ic_buffer", "units": [["1A", "1E", "1Y"], ["2A", "2E", "2Y"], ["3A", "3E", "3Y"], ["4A", "4E", "4Y"]]},
	"g:sr": {"name": "Set-reset latch", "pins": ["S", "R", "Q"], "chip": "ic_latch", "units": [["1S", "1R", "1Q"], ["2S", "2R", "2Q"]]},
	"g:latch": {"name": "Latch", "pins": ["D", "E", "Q"], "chip": "ic_latch", "units": [["3D", "3E", "3Q"], ["4D", "4E", "4Q"]]},
	"g:dff": {"name": "D flip-flop", "pins": ["D", "C", "R", "Q", "N"], "chip": "ic_flipflop", "units": [["1D", "1C", "1R", "1Q", "1N"], ["2D", "2C", "2R", "2Q", "2N"]]},
	"g:jk": {"name": "JK flip-flop", "pins": ["J", "K", "C", "R", "Q", "N"], "chip": "ic_jk", "units": [["1J", "1K", "1C", "1R", "1Q", "1N"], ["2J", "2K", "2C", "2R", "2Q", "2N"]]},
}
const GATE_OUT: PackedStringArray = ["Y", "Q", "N"]


static func fresh() -> Dictionary:
	return {"parts": [], "ports": []}


static func is_module(kind: String) -> bool:
	return kind.begins_with("m:")


## Pins of anything that can stand on a sheet, without the ones that lead nowhere.
static func pins(p: Dictionary) -> PackedStringArray:
	var kind: String = p["k"]
	if GATES.has(kind):
		return PackedStringArray(GATES[kind]["pins"])
	if is_module(kind):
		return PackedStringArray((Modules.sheet_of(kind.substr(2), int(p.get("rev", 0)), p.get("v", {})).get("ports", []) as Array).map(func(q: Dictionary) -> String: return q["n"]))
	return PackedStringArray(ElParts.pins(kind).filter(func(x: String) -> bool: return x != "NC"))


## What drives the net at this pin: "out", "tri" for one that can let go, "in" for one that only listens, "" for the rest.
static func way(p: Dictionary, pin: String) -> String:
	var kind: String = p["k"]
	if GATES.has(kind):
		return "in" if not GATE_OUT.has(pin) else "tri" if kind == "g:tri" else "out"
	if is_module(kind):
		for q: Dictionary in Modules.sheet_of(kind.substr(2), int(p.get("rev", 0)), p.get("v", {})).get("ports", []):
			if q["n"] == pin:
				return "" if q["d"] == "io" else q["d"]
		return ""
	var e: Dictionary = ElParts.of(kind)
	if e.get("as", "") != "chip":
		return ""
	var s: Dictionary = Chips.spec(e["chip"])
	for g: Array in s["out"]:
		if g[0] == pin:
			for x: Array in s["gates"]:
				if x[2] == g[1]:
					return "tri" if Chips.GATES[x[0]] == "TRI" else "out"
			return "out"
	return "in" if (s["in"] as Array).any(func(x: Array) -> bool: return x[0] == pin) and kind != "ic_timer" else ""


static func name_of(p: Dictionary) -> String:
	var kind: String = p["k"]
	if GATES.has(kind):
		return GATES[kind]["name"]
	if is_module(kind):
		return Modules.name_of(kind.substr(2))
	return ElParts.of(kind).get("name", kind)


# ---------------------------------------------------------------- nets

## {net: [[part, pin], ...]}; part -1 is a port, then pin is its number.
static func nets(s: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for i in (s["ports"] as Array).size():
		out.get_or_add(s["ports"][i]["n"], []).append([-1, i])
	for i in (s["parts"] as Array).size():
		var n: Dictionary = s["parts"][i]["n"]
		for pin: String in n:
			if n[pin] != "":
				out.get_or_add(n[pin], []).append([i, pin])
	return out


static func port(s: Dictionary, name: String) -> Dictionary:
	for q: Dictionary in s["ports"]:
		if q["n"] == name:
			return q
	return {}


## A net name nobody uses yet.
static func new_net(s: Dictionary) -> String:
	var used: Dictionary = nets(s)
	var i: int = 1
	while used.has("n%d" % i):
		i += 1
	return "n%d" % i


## Joins two pins, [part, pin] each, part -1 with the number of a port. "" or why not. The nets become one;
## the supply and a port keep their names.
static func join(s: Dictionary, a: Array, b: Array) -> String:
	var x: String = net_at(s, a)
	var y: String = net_at(s, b)
	if a == b:
		return "Choose another pin"
	if x != "" and x == y:
		return "They are joined already"
	if fixed(s, x) and fixed(s, y):
		return "%s and %s are both given: they cannot be one" % [x, y]
	var name: String = x if fixed(s, x) else y if fixed(s, y) else x if x != "" else y if y != "" else new_net(s)
	for end: Array in [a, b]:
		if end[0] >= 0:
			s["parts"][end[0]]["n"][end[1]] = name
	for old: String in [x, y]:
		if old != "" and old != name:
			rename_net(s, old, name)
	return ""


static func net_at(s: Dictionary, end: Array) -> String:
	return s["ports"][end[1]]["n"] if end[0] < 0 else s["parts"][end[0]]["n"].get(end[1], "")


static func fixed(s: Dictionary, net: String) -> bool:
	return net in ["+", "-"] or not port(s, net).is_empty()


static func rename_net(s: Dictionary, old: String, new: String) -> void:
	for p: Dictionary in s["parts"]:
		for pin: String in p["n"]:
			if p["n"][pin] == old:
				p["n"][pin] = new


## A name for ports and nets: letters, figures, _ . ' and signs that mean nothing else.
static func clean(name: String) -> String:
	var out: String = ""
	for c: String in name.strip_edges().left(NAME_MAX):
		out += c if (c >= "A" and c <= "Z") or (c >= "a" and c <= "z") or (c >= "0" and c <= "9") or c in ["_", ".", "+", "-", "/", "#"] else ""
	return out


# ---------------------------------------------------------------- save

## A sheet out of a save or a file, {} when it is none. What makes no sense in it is left out.
static func read(v: Variant) -> Dictionary:
	if not v is Dictionary or not v.get("parts") is Array or not v.get("ports") is Array:
		return {}
	if v["parts"].size() > PARTS_MAX or v["ports"].size() > PORTS_MAX:
		return {}
	var out: Dictionary = fresh()
	for raw: Variant in v["ports"]:
		if not raw is Dictionary or not raw.get("n") is String or clean(raw["n"]) == "" or not port(out, clean(raw["n"])).is_empty() or clean(raw["n"]) in ["+", "-"]:
			continue
		out["ports"].append({"n": clean(raw["n"]), "d": raw["d"] if DIRS.has(str(raw.get("d"))) else "io", "s": clampi(_int(raw.get("s")), 0, 12), "x": _place(raw.get("x")), "y": _place(raw.get("y"))})
	for raw: Variant in v["parts"]:
		if not raw is Dictionary or not raw.get("k") is String or not raw.get("n") is Dictionary:
			continue
		var kind: String = raw["k"]
		var p: Dictionary = {"k": kind, "x": _place(raw.get("x")), "y": _place(raw.get("y")), "r": posmod(_int(raw.get("r")), 4), "n": {}}
		if is_module(kind):
			if not Modules.sound(kind.substr(2)):
				continue
			p["rev"] = clampi(_int(raw.get("rev")), 0, 9999)
			p["v"] = Modules.values(kind.substr(2), raw.get("v"))
		elif not GATES.has(kind):
			var part: Dictionary = Bread.read_part({"k": kind, "set": raw.get("set"), "text": raw.get("text"), "bits": raw.get("bits"), "on": raw.get("on")})
			if part.is_empty():
				continue
			part.erase("h")
			p.merge(part, true)
		for pin: Variant in raw["n"]:
			if pin is String and pin.length() <= NAME_MAX and raw["n"][pin] is String and clean(raw["n"][pin]) != "":
				p["n"][pin] = clean(raw["n"][pin])
		out["parts"].append(p)
	return out


static func _int(v: Variant) -> int:
	return int(v) if (v is float or v is int) and is_finite(float(v)) else 0


static func _place(v: Variant) -> int:
	return clampi(_int(v), -WIDE, WIDE)
