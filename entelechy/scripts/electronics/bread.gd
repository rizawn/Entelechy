class_name Bread
extends RefCounted
## A breadboard: holes, what joins them under the plastic, and where parts and wires may go.
##
## design: {board, parts: [{k, h, h2, r, set, ...}], wires: [[hole, hole, colour]], names: {hole: text}}
## A hole is row * 128 + column. Rows from the top:
##   0 the plus rail, 1 the minus rail, 2 to 6 rows a to e, 7 to 11 rows f to j, 12 plus rail, 13 minus rail,
##   14 the screws of the housing, which lead outside.
## Under the plastic the five holes a to e of one column are one piece of metal, and f to j another. A rail runs
## the whole length; on the laboratory board it is cut in the middle, so that it can carry two supplies.
## Parts with two legs reach from any hole to any other, three legs stand in one row, more than three straddle
## the gap in the middle: leg 1 in row f, on along it, and back along row e.

const WIDE: int = 128
const STRIP: int = 14
const PARTS_MAX: int = 120
const WIRES_MAX: int = 400
const REACH: float = 14.0 # holes that a leg can span
const BOARDS: Dictionary = {
	"breadboard_small": {"name": "Small breadboard", "columns": 20, "rails": false, "desc": "20 columns without rails: room for one or two chips."},
	"breadboard": {"name": "Breadboard", "columns": 40, "rails": true, "desc": "40 columns and two pairs of rails."},
	"breadboard_large": {"name": "Large breadboard", "columns": 63, "rails": true, "desc": "63 columns: a counter with its display."},
	"breadboard_lab": {"name": "Laboratory breadboard", "columns": 110, "rails": true, "cut": 55, "desc": "110 columns. Its rails are cut in the middle, for two supplies."},
}


static func hole(row: int, col: int) -> int:
	return row * WIDE + col


static func fresh(board: String) -> Dictionary:
	return {"board": board, "parts": [], "wires": [], "names": {}}


static func columns(d: Dictionary) -> int:
	return BOARDS[d["board"]]["columns"]


## Is there a hole? strip: screws of the housing.
static func exists(d: Dictionary, h: int, strip: int) -> bool:
	var row: int = h / WIDE
	var col: int = h % WIDE
	if h < 0 or row > STRIP:
		return false
	if row == STRIP:
		return col < strip
	return col < columns(d) and (BOARDS[d["board"]]["rails"] or not row in [0, 1, 12, 13])


## The piece of metal under a hole: the lowest hole that belongs to it.
static func metal(d: Dictionary, h: int) -> int:
	var row: int = h / WIDE
	var col: int = h % WIDE
	if row == STRIP:
		return h
	if row in [0, 1, 12, 13]:
		var cut: int = BOARDS[d["board"]].get("cut", WIDE)
		return hole(row, cut if col >= cut else 0)
	return hole(2 if row < 7 else 7, col)


## The holes its legs go into, one for each pin.
static func legs(p: Dictionary) -> PackedInt32Array:
	var n: int = ElParts.pins(p["k"]).size()
	var h: int = p["h"]
	if n <= 2:
		return PackedInt32Array([h, p.get("h2", h)]).slice(0, n)
	var out: PackedInt32Array = []
	if n == 3:
		for i in 3:
			out.append(h + (2 - i if int(p.get("r", 0)) == 1 else i))
		return out
	var side: int = ceili(n / 2.0)
	var col: int = h % WIDE
	for i in n: # turned round, leg 1 is at the upper right
		var c: int = i if i < side else n - 1 - i
		var low: bool = i < side
		if int(p.get("r", 0)) == 1:
			c = side - 1 - c
			low = not low
		out.append(hole(7 if low else 6, col + c))
	return out


## Holes in use: {hole: true}.
static func taken(d: Dictionary, without: int = -1) -> Dictionary:
	var out: Dictionary = {}
	for i in (d["parts"] as Array).size():
		if i != without:
			for h: int in legs(d["parts"][i]):
				out[h] = true
	for w: Array in d["wires"]:
		for h: int in [w[0], w[1]]:
			if h / WIDE != STRIP:
				out[h] = true
	return out


## Why this part cannot stand there; "" when it can.
static func problem(d: Dictionary, p: Dictionary, strip: int, without: int = -1) -> String:
	if not ElParts.has(p["k"]):
		return "This does not belong on a breadboard"
	if (d["parts"] as Array).size() >= PARTS_MAX + int(without >= 0):
		return "No more than %d parts" % PARTS_MAX
	var used: Dictionary = taken(d, without)
	var at: PackedInt32Array = legs(p)
	for h: int in at:
		if not exists(d, h, strip) or h / WIDE == STRIP:
			return "Its legs do not all find a hole"
		if used.has(h):
			return "There is something in %s already" % name_of(h)
	if at.size() == 2:
		if at[0] == at[1]:
			return "Choose a hole for its other leg"
		if Vector2(at[0] / WIDE - at[1] / WIDE, at[0] % WIDE - at[1] % WIDE).length() > REACH:
			return "Its legs do not reach that far"
		if metal(d, at[0]) == metal(d, at[1]):
			return "Both legs would stand on the same metal"
	elif at.size() == 3 and (at[0] / WIDE) in [0, 1, 12, 13]:
		return "All its legs would stand on one rail"
	return ""


static func wire_problem(d: Dictionary, a: int, b: int, strip: int) -> String:
	if not exists(d, a, strip) or not exists(d, b, strip):
		return "There is no hole"
	if (d["wires"] as Array).size() >= WIRES_MAX:
		return "No more than %d wires" % WIRES_MAX
	if metal(d, a) == metal(d, b):
		return "These two are one piece of metal already"
	var used: Dictionary = taken(d)
	for h: int in [a, b]:
		if used.has(h):
			return "There is something in %s already" % name_of(h)
	return ""


## "a12", "+7", "screw 3"
static func name_of(h: int) -> String:
	var row: int = h / WIDE
	if row == STRIP:
		return "screw %d" % (h % WIDE + 1)
	return "%s%d" % [["+", "-", "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "+", "-"][row], h % WIDE + 1]


## Nodes: {pins: [nodes of each part], strip: node of each screw, count, at: {metal: node}}.
static func nets(d: Dictionary, strip: int) -> Dictionary:
	var up: Dictionary = {}
	for w: Array in d["wires"]:
		var a: int = _root(up, metal(d, w[0]))
		var b: int = _root(up, metal(d, w[1]))
		up[maxi(a, b)] = mini(a, b)
	var node: Dictionary = {}
	var out: Dictionary = {"pins": [], "strip": PackedInt32Array()}
	for i in strip:
		var r: int = _root(up, hole(STRIP, i))
		out["strip"].append(node.get_or_add(r, node.size()))
	for p: Dictionary in d["parts"]:
		var on: PackedInt32Array = []
		for h: int in legs(p):
			on.append(node.get_or_add(_root(up, metal(d, h)), node.size()))
		out["pins"].append(on)
	for w: Array in d["wires"]:
		node.get_or_add(_root(up, metal(d, w[0])), node.size())
	out["count"] = maxi(node.size(), 1)
	out["at"] = {}
	for m: int in node:
		out["at"][m] = node[m]
	for m: int in up:
		out["at"][m] = node.get(_root(up, m), -1)
	return out


static func _root(up: Dictionary, m: int) -> int:
	while up.has(m) and up[m] != m:
		m = up[m]
	return m


## Node under a hole, -1 when nothing stands on that metal.
static func node_at(d: Dictionary, n: Dictionary, h: int) -> int:
	return n["at"].get(metal(d, h), -1)


## A free hole on the same metal, or on any metal of the same node; -1 when there is none.
static func free_hole(d: Dictionary, n: Dictionary, node: int, strip: int) -> int:
	var used: Dictionary = taken(d)
	for m: int in n["at"]:
		if n["at"][m] == node:
			if m / WIDE == STRIP:
				return m
			var h: int = free_on(d, used, m)
			if h >= 0:
				return h
	return -1


static func free_on(d: Dictionary, used: Dictionary, m: int) -> int:
	var row: int = m / WIDE
	if row in [0, 1, 12, 13]:
		var cut: int = BOARDS[d["board"]].get("cut", columns(d))
		for col in range(m % WIDE, columns(d) if m % WIDE > 0 else mini(cut, columns(d))):
			if not used.has(hole(row, col)):
				return hole(row, col)
		return -1
	for r in 5:
		if not used.has(m + (r if row == 7 else 4 - r) * WIDE):
			return m + (r if row == 7 else 4 - r) * WIDE
	return -1


## A place for a new part, for whoever works on the drawing only. {} when the board is full.
static func room_for(d: Dictionary, kind: String, strip: int) -> Dictionary:
	var n: int = ElParts.pins(kind).size()
	var used: Dictionary = taken(d)
	var clean: Callable = func(row: int, col: int) -> bool: # nothing on this piece of metal yet
		for r in 5:
			if used.has(hole(row + r, col)):
				return false
		return true
	for col in columns(d):
		for row: int in [7, 2]:
			var p: Dictionary = {"k": kind, "h": hole(row, col), "r": 0}
			var spots: Array = [[row, col], [row, col + 3]] if n == 2 else [[row, col], [row, col + 1], [row, col + 2]] if n == 3 else []
			if n == 2:
				p["h2"] = hole(row, col + 3)
			if n > 3:
				if row == 2:
					continue
				for i in ceili(n / 2.0):
					spots.append_array([[2, col + i], [7, col + i]])
			if spots.all(func(s: Array) -> bool: return s[1] < columns(d) and clean.call(s[0], s[1])) and problem(d, p, strip) == "":
				return p
	return {}


## What came out of a save, made safe: unknown parts, impossible places and spare numbers are left out.
static func read(v: Variant, strip: int) -> Dictionary:
	if not v is Dictionary or not BOARDS.has(v.get("board", "")):
		return {}
	var d: Dictionary = fresh(v["board"])
	for raw: Variant in (v["parts"] as Array if v.get("parts") is Array else []):
		var p: Dictionary = read_part(raw)
		if not p.is_empty() and problem(d, p, strip) == "":
			d["parts"].append(p)
	for w: Variant in (v["wires"] as Array if v.get("wires") is Array else []):
		if w is Array and w.size() >= 2 and (w[0] is float or w[0] is int) and (w[1] is float or w[1] is int) and wire_problem(d, int(w[0]), int(w[1]), strip) == "":
			d["wires"].append([int(w[0]), int(w[1]), clampi(int(w[2]) if w.size() > 2 and (w[2] is float or w[2] is int) else 0, 0, 7)])
	if v.get("names") is Dictionary:
		for h: Variant in v["names"]:
			if str(h).is_valid_int() and v["names"][h] is String and exists(d, str(h).to_int(), strip):
				d["names"][str(h).to_int()] = String(v["names"][h]).left(16)
	return d


## Numbers and switches that a part may carry in a save.
const KEYS: Dictionary = {"h": TYPE_INT, "h2": TYPE_INT, "r": TYPE_INT, "set": TYPE_INT, "bits": TYPE_INT, "x": TYPE_INT, "y": TYPE_INT, "q": TYPE_INT, "on": TYPE_BOOL, "in": TYPE_BOOL, "burnt": TYPE_BOOL, "held": TYPE_BOOL,
	"way0": TYPE_BOOL, "way1": TYPE_BOOL, "charge": TYPE_FLOAT, "speed": TYPE_FLOAT, "hot": TYPE_FLOAT, "note": TYPE_STRING, "text": TYPE_STRING}


static func read_part(raw: Variant) -> Dictionary:
	if not raw is Dictionary or not raw.get("k") is String or not ElParts.has(raw["k"]):
		return {}
	var p: Dictionary = {"k": raw["k"], "h": 0}
	for key: String in KEYS:
		var x: Variant = raw.get(key)
		if x == null:
			continue
		match KEYS[key]:
			TYPE_BOOL:
				if x is bool:
					p[key] = x
			TYPE_STRING:
				if x is String:
					p[key] = x.left(Assembler.TEXT_MAX if key == "text" else 16)
			_:
				if (x is float or x is int) and is_finite(float(x)):
					p[key] = float(x) if KEYS[key] == TYPE_FLOAT else int(x)
	var e: Dictionary = ElParts.of(p["k"])
	if e.has("sets"):
		p["set"] = clampi(int(p.get("set", 0)), 0, (e["sets"] as Array).size() - 1)
	if p.has("charge"):
		p["charge"] = clampf(p["charge"], 0.0, float(e.get("el", {}).get("kj", 0.0)) * 1000.0)
	if p.has("speed"):
		p["speed"] = clampf(p["speed"], -3.0, 3.0)
	if raw.get("cpu") is Dictionary and p["k"] == "microcontroller":
		p["cpu"] = Processor.from_payload(raw["cpu"]).to_payload()
	return p
