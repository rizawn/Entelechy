class_name Board
extends RefCounted
## The board of an electrical workstation or control cabinet: components on a grid, wires between their
## posts. {"parts": [{kind, x, y, r, and what it remembers}], "wires": [[part, post, part, post]]}; part -1
## is the strip along the lower edge, whose posts are those of the building itself.

const ROWS: int = 20
const STRIP: float = 18.6 # row of the strip's posts
const PARTS_MAX: int = 40
const WIRES_MAX: int = 120
## Setting of a part -> kept in a plan as well?
const KEPT: Dictionary = {"on": true, "set": true, "in": false, "tripped": false, "charge": false, "hot": false, "volts": false, "sum": false, "wait": false}


static func of(b: Dictionary) -> Dictionary:
	return b.get("board", {"parts": [], "wires": []})


static func size_of(kind: String, r: int) -> Vector2i:
	var s: Array = EraThreeParts.PARTS[kind]["size"]
	return Vector2i(s[0], s[1]) if r % 2 == 0 else Vector2i(s[1], s[0])


static func rect(p: Dictionary) -> Rect2i:
	return Rect2i(Vector2i(p["x"], p["y"]), size_of(p["kind"], p["r"]))


## Why a component cannot go there, "" when it can. `skip`: a part that is being moved.
static func problem(kind: String, board: Dictionary, part: String, x: int, y: int, r: int, skip: int = -1) -> String:
	if (board["parts"] as Array).size() >= PARTS_MAX and skip < 0:
		return "The board is full"
	var own: Rect2i = Rect2i(Vector2i(x, y), size_of(part, r))
	if not Rect2i(0, 0, BuildingDB.INFO[kind]["board"], ROWS - 2).encloses(own):
		return "It does not lie on the board"
	for i in (board["parts"] as Array).size():
		if i != skip and rect(board["parts"][i]).intersects(own):
			return "Something is mounted there"
	return ""


## Where a post is, in board steps. A part's first posts lie along its upper edge, the others below.
static func post_at(kind: String, board: Dictionary, part: int, post: int) -> Vector2:
	if part < 0:
		return Vector2((post + 0.5) * float(BuildingDB.INFO[kind]["board"]) / (EraThree.el_of(kind)["posts"] as Array).size(), STRIP)
	var p: Dictionary = board["parts"][part]
	var n: int = (EraThree.el_of(p["kind"])["posts"] as Array).size()
	var s: Vector2 = size_of(p["kind"], 0)
	var top: int = ceili(n / 2.0)
	var at: Vector2 = Vector2(0.15 if post == 0 else s.x - 0.15, s.y * 0.5) if n == 2 \
		else Vector2((post + 0.5) * s.x / top, 0.15) if post < top else Vector2((post - top + 0.5) * s.x / (n - top), s.y - 0.15)
	at = (at - s * 0.5).rotated(int(p["r"]) * PI * 0.5) + Vector2(size_of(p["kind"], p["r"])) * 0.5
	return Vector2(p["x"], p["y"]) + at


static func posts(kind: String, board: Dictionary, part: int) -> int:
	return (EraThree.el_of(kind if part < 0 else board["parts"][part]["kind"])["posts"] as Array).size()


static func mounted(board: Dictionary, part: String, x: int, y: int, r: int) -> Dictionary:
	return {"parts": (board["parts"] as Array) + [{"kind": part, "x": x, "y": y, "r": r}], "wires": board["wires"]}


## Without one part and the wires on it.
static func without(board: Dictionary, part: int) -> Dictionary:
	var wires: Array = []
	for w: Array in board["wires"]:
		if int(w[0]) != part and int(w[2]) != part:
			wires.append([w[0] - int(w[0] > part), w[1], w[2] - int(w[2] > part), w[3]])
	var parts: Array = (board["parts"] as Array).duplicate()
	parts.remove_at(part)
	return {"parts": parts, "wires": wires}


## A wire between two posts, or none there any more when there was one. {board, added}
static func wired(board: Dictionary, a: Array, b: Array) -> Dictionary:
	var rest: Array = (board["wires"] as Array).filter(func(w: Array) -> bool: return not (w == a + b or w == b + a))
	var added: bool = rest.size() == (board["wires"] as Array).size()
	return {"board": {"parts": board["parts"], "wires": rest + [a + b] if added else rest}, "added": added}


## Adds what is mounted and wired to a list of items.
static func contents(b: Dictionary, out: Dictionary) -> void:
	for p: Dictionary in of(b)["parts"]:
		out[p["kind"]] = int(out.get(p["kind"], 0)) + 1
	if not (of(b)["wires"] as Array).is_empty():
		out["control_wire"] = int(out.get("control_wire", 0)) + (of(b)["wires"] as Array).size()


## A copy for the disk; for a plan without what the parts remember.
static func copy(board: Dictionary, plan: bool = false) -> Dictionary:
	return {"wires": (board["wires"] as Array).duplicate(true), "parts": (board["parts"] as Array).map(func(p: Dictionary) -> Dictionary:
		var row: Dictionary = {}
		for k: String in ["kind", "x", "y", "r"] + KEPT.keys().filter(func(x: String) -> bool: return KEPT[x] or not plan):
			if p.has(k):
				row[k] = p[k]
		return row)}


## A board from an untrusted file, or null when anything in it is wrong.
static func read(v: Variant, kind: String) -> Variant:
	if not BuildingDB.INFO[kind].has("board") or typeof(v) != TYPE_DICTIONARY or typeof(v.get("parts")) != TYPE_ARRAY or typeof(v.get("wires")) != TYPE_ARRAY \
			or (v["parts"] as Array).size() > PARTS_MAX or (v["wires"] as Array).size() > WIRES_MAX:
		return null
	var out: Dictionary = {"parts": [], "wires": []}
	for e: Variant in v["parts"]:
		if typeof(e) != TYPE_DICTIONARY or typeof(e.get("kind")) != TYPE_STRING or not EraThreeParts.PARTS.has(e["kind"]):
			return null
		var p: Dictionary = {"kind": String(e["kind"]), "x": GameSession._int_in(e.get("x"), 0, 99), "y": GameSession._int_in(e.get("y"), 0, ROWS), "r": GameSession._int_in(e.get("r"), 0, 3)}
		if p.values().has(null) or problem(kind, out, p["kind"], p["x"], p["y"], p["r"]) != "":
			return null
		for k: String in ["on", "in", "tripped"]:
			if e.has(k):
				if typeof(e[k]) != TYPE_BOOL:
					return null
				p[k] = e[k]
		if e.has("set"):
			p["set"] = GameSession._int_in(e["set"], 0, 9)
			if p["set"] == null:
				return null
		for prop: Array in [["charge", 1000.0 * float(EraThree.el_of(p["kind"]).get("kj", 0.0))], ["hot", 1.0e6], ["volts", 20000.0], ["sum", 1.0e15], ["wait", 1000.0]]:
			if e.has(prop[0]):
				if not GameSession._number(e[prop[0]], float(prop[1]) * 1.000001) or float(e[prop[0]]) < 0.0 and prop[0] != "volts":
					return null
				p[prop[0]] = minf(absf(float(e[prop[0]])), prop[1])
		(out["parts"] as Array).append(p)
	for w: Variant in v["wires"]:
		if typeof(w) != TYPE_ARRAY or (w as Array).size() != 4:
			return null
		var row: Array = []
		for i in [0, 2]:
			var part: Variant = GameSession._int_in(w[i], -1, (out["parts"] as Array).size() - 1)
			var post: Variant = GameSession._int_in(w[i + 1], 0, posts(kind, out, part) - 1) if part != null else null
			if post == null:
				return null
			row.append_array([part, post])
		if row.slice(0, 2) == row.slice(2):
			return null
		(out["wires"] as Array).append(row)
	return out
