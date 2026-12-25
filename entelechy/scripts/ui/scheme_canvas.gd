class_name SchemeCanvas
extends Control
## The same circuit as a drawing: symbols, names and lines. It has no wiring of its own, everything is read from the
## breadboard or board underneath; only where a symbol stands (x, y, q of a part) belongs to the drawing.

const WIDE: int = 156 # cells of the sheet
const TALL: int = 114
const HUES: Array = [Color("8fd0c8"), Color("e6c26e"), Color("b9a2e8"), Color("9ccf7a"), Color("ef9f86"), Color("84b6ea"), Color("d8a0c4"), Color("c9c1ab")]
const NOWHERE: Vector2i = Vector2i(-99, -99)

var design: Dictionary = {} # parts; the rest is asked for through nets
var nets: Dictionary = {} # pins, strip, count
var circuit: ElCircuit = null
var unit: float = 9.0
var origin: Vector2 = Vector2.ZERO
var part: int = -1
var pin: Array = [] # [part, pin] under the pointer
var node: int = -1 # node of the line or pin under the pointer
var chosen: int = -1
var from: Array = [] # [part, pin] a line starts at
var ghost: Dictionary = {}
var ill: Dictionary = {} # parts that something is wrong with
var probes: Array = [] # [node, colour]
var missing: int = 0

var _runs: Array = [] # [node, from, to]
var _dots: Dictionary = {}
var _key: int = 0
var _late: bool = false

static var _shapes: Dictionary = {}


func _init() -> void:
	clip_contents = true


func show_design(d: Dictionary, n: Dictionary, c: ElCircuit = null) -> void:
	_late = _late or not is_same(design.get("parts"), d["parts"]) # another circuit: show all of it
	design = d
	nets = n
	circuit = c
	_place()
	var now: int = hash([n["pins"], n["strip"], (d["parts"] as Array).map(func(p: Dictionary) -> Array: return [p["k"], p["x"], p["y"], p.get("q", 0)])])
	if now != _key:
		_key = now
		_route()
	if _late and not (d["parts"] as Array).is_empty():
		_late = false
		fit()
	queue_redraw()


# ---------------------------------------------------------------- symbols

## Pins and body of a symbol in cells: {pins: [Vector2i], body: Rect2i}. NC pins are not shown.
static func shape(kind: String) -> Dictionary:
	if not _shapes.has(kind):
		_shapes[kind] = _shape(kind)
	return _shapes[kind]


static func _shape(kind: String) -> Dictionary:
	var e: Dictionary = ElParts.of(kind)
	var names: Array = e["pins"]
	match names.size():
		2:
			return {"pins": [Vector2i(0, 0), Vector2i(6, 0)], "body": Rect2i(1, -1, 4, 2)}
		3:
			if e["as"] == "pot":
				return {"pins": [Vector2i(0, 0), Vector2i(3, 3), Vector2i(6, 0)], "body": Rect2i(1, -1, 4, 3)}
			if e["as"] == "reg":
				return {"pins": [Vector2i(0, 0), Vector2i(4, 4), Vector2i(8, 0)], "body": Rect2i(1, -2, 6, 5)}
			if e["as"] == "module":
				return {"pins": [Vector2i(0, 0), Vector2i(4, 4), Vector2i(4, -4)], "body": Rect2i(1, -3, 6, 6)}
			return {"pins": [Vector2i(0, 0), Vector2i(4, -4), Vector2i(4, 4)], "body": Rect2i(1, -3, 4, 6)}
	var left: Array = []
	var right: Array = []
	var top: Array = []
	var down: Array = []
	var outs: Dictionary = {}
	if e["as"] == "chip":
		for y: Array in Chips.spec(e["chip"])["out"]:
			outs[y[0]] = true
	for i in names.size():
		var n: String = names[i]
		if n == "NC":
			continue
		if n in ["VCC", "V+", "VM"]:
			top.append(i)
		elif n in ["GND", "V-"]:
			down.append(i)
		elif e["as"] == "chip":
			(right if outs.has(n) else left).append(i)
		elif n.begins_with("OUT") or n.ends_with("Y") or n.ends_with("'") or n in ["11", "12", "14"] or (e["as"] == "trafo" and i >= 2):
			right.append(i)
		else:
			left.append(i)
	for side: Array in [left, right]:
		side.sort_custom(func(a: int, b: int) -> bool: return String(names[a]).naturalnocasecmp_to(String(names[b])) < 0)
	var high: int = 2 * maxi(maxi(left.size(), right.size()), 2)
	var pins: Array = []
	pins.resize(names.size())
	pins.fill(NOWHERE)
	for k in left.size():
		pins[left[k]] = Vector2i(0, 2 * k)
	for k in right.size():
		pins[right[k]] = Vector2i(12, 2 * k)
	for k in top.size():
		pins[top[k]] = Vector2i(6 + 3 * k, -3)
	for k in down.size():
		pins[down[k]] = Vector2i(6 + 3 * k, high + 1)
	return {"pins": pins, "body": Rect2i(1, -2, 10, high + 2)}


static func turned(v: Vector2i, q: int) -> Vector2i:
	return v if v == NOWHERE else Pcb.turned(v, q)


static func spots(p: Dictionary) -> Array:
	var at: Vector2i = Vector2i(p["x"], p["y"])
	return (shape(p["k"])["pins"] as Array).map(func(v: Vector2i) -> Vector2i: return v if v == NOWHERE else at + turned(v, int(p.get("q", 0))))


## Body of a placed symbol; a point at x counts to x + 1 so that both edges belong to it.
static func room(p: Dictionary) -> Rect2i:
	var r: Rect2i = shape(p["k"])["body"]
	var a: Vector2i = turned(r.position, int(p.get("q", 0)))
	var b: Vector2i = turned(r.end, int(p.get("q", 0)))
	return Rect2i(Vector2i(p["x"], p["y"]) + a.min(b), (b - a).abs())


static func hull(p: Dictionary) -> Rect2i:
	var r: Rect2i = room(p)
	for v: Vector2i in spots(p):
		if v != NOWHERE:
			r = r.expand(v)
	return r


## Gives symbols without a place one, and pulls those back that stand outside.
func _place() -> void:
	var taken: Array[Rect2i] = []
	var loose: Array = []
	for p: Dictionary in design["parts"]:
		if p.has("x") and p.has("y") and Rect2i(2, 2, WIDE - 4, TALL - 4).encloses(hull(p)):
			taken.append(hull(p).grow(1))
		else:
			loose.append(p)
	var wide: float = 0.0 # a new drawing gets rows, not one long line
	for p: Dictionary in loose:
		p.merge({"x": 0, "y": 0}, true)
		wide += Vector2(hull(p).size + Vector2i(4, 4)).x * (hull(p).size.y + 6.0)
	var edge: int = mini(maxi(int(sqrt(wide) * 1.5), 24), WIDE - 2) if taken.is_empty() else WIDE - 2
	for p: Dictionary in _in_order(loose):
		p.erase("q") if p.get("q", 0) != 0 else false
		var found: bool = false
		for way: Array in [[2, edge], [2, WIDE - 2], [1, WIDE - 2], [0, WIDE - 2]]:
			for y in range(6, TALL - 8, 2):
				for x in range(6, WIDE - 14, 2):
					p["x"] = x
					p["y"] = y
					var r: Rect2i = hull(p).grow(way[0])
					if r.position.y >= 2 and r.end.x < way[1] and r.end.y < TALL - 2 and taken.all(func(o: Rect2i) -> bool: return not o.intersects(r)):
						found = true
						break
				if found:
					break
			if found:
				break
		taken.append(hull(p).grow(1))


## Beginning where the signals come in, along the wires.
func _in_order(loose: Array) -> Array:
	var all: Array = design["parts"]
	var on: Dictionary = {}
	for i in all.size():
		for n: int in nets["pins"][i]:
			if n != nets["strip"][0] and n != nets["strip"][1]:
				on.get_or_add(n, []).append(i)
	var out: Array = []
	var seen: Dictionary = {}
	var starts: Array = Array(nets["strip"]).slice(2) + range(all.size()).map(func(i: int) -> int: return nets["pins"][i][0])
	for first: int in starts:
		var line: Array = on.get(first, []).duplicate()
		while not line.is_empty():
			var i: int = line.pop_front()
			if seen.has(i):
				continue
			seen[i] = true
			if loose.has(all[i]):
				out.append(all[i])
			for n: int in nets["pins"][i]:
				line.append_array((on.get(n, []) as Array).filter(func(k: int) -> bool: return not seen.has(k)))
	for p: Dictionary in loose:
		if not out.any(func(x: Dictionary) -> bool: return is_same(x, p)):
			out.append(p)
	return out


# ---------------------------------------------------------------- lines

## The copper router of the boards draws the lines: symbols are walls, crossing lines lie on two layers.
func _route() -> void:
	_runs = []
	_dots = {}
	missing = 0
	var pads: Dictionary = {}
	var name_of: Dictionary = {}
	var net_node: Array = []
	for i in (design["parts"] as Array).size():
		var at: Array = spots(design["parts"][i])
		for k in at.size():
			var n: int = nets["pins"][i][k]
			if at[k] == NOWHERE:
				continue
			if n == nets["strip"][0] or n == nets["strip"][1]:
				pads[at[k]] = -1
			else:
				if not name_of.has(n):
					name_of[n] = net_node.size()
					net_node.append(n)
				pads[at[k]] = name_of[n]
	if net_node.is_empty():
		return
	for p: Dictionary in design["parts"]:
		var r: Rect2i = room(p)
		for x in range(r.position.x, r.end.x + 1):
			for y in range(r.position.y, r.end.y + 1):
				if (x in [r.position.x, r.end.x] or y in [r.position.y, r.end.y]) and pads.size() < 2000 and not pads.has(Vector2i(x, y)):
					pads[Vector2i(x, y)] = -1
	var a: PackedFloat64Array = [WIDE, TALL, 2, mini(net_node.size(), 500), pads.size(), 0]
	for v: Vector2i in pads:
		a.append_array([clampi(v.x, 0, WIDE - 1), clampi(v.y, 0, TALL - 1), pads[v] if pads[v] < 500 else -1])
	var r: PackedFloat64Array = SimBridge.plant_step(10, a, PackedFloat64Array([3]))
	if r.is_empty():
		missing = net_node.size()
		return
	missing = int(r[0])
	var ends: Dictionary = {} # [node, place] -> how many lines meet there
	for i in int(r[2]):
		var at: int = 3 + 6 * i
		var n: int = net_node[int(r[at + 5])]
		if r[at] < 0:
			_dots[[n, Vector2i(int(r[at + 1]), int(r[at + 2]))]] = false
			continue
		var x: Vector2i = Vector2i(int(r[at + 1]), int(r[at + 2]))
		var y: Vector2i = Vector2i(int(r[at + 3]), int(r[at + 4]))
		_runs.append([n, x, y])
	for run: Array in _runs: # a dot where three or more ways of one line meet
		for v: Vector2i in [run[1], run[2]]:
			ends[[run[0], v]] = int(ends.get([run[0], v], 0)) + 1
	for key: Array in ends:
		var ways: int = ends[key]
		for run: Array in _runs:
			if run[0] == key[0] and key[1] != run[1] and key[1] != run[2] and _on(run, key[1]):
				ways += 2
		if ways >= 3:
			_dots[key] = true


static func _on(run: Array, v: Vector2i) -> bool:
	var r: Rect2i = Rect2i((run[1] as Vector2i).min(run[2]), ((run[2] as Vector2i) - (run[1] as Vector2i)).abs() + Vector2i.ONE)
	return r.has_point(v)


# ---------------------------------------------------------------- pointer

func screen(v: Vector2) -> Vector2:
	return origin + v * unit


func cell(p: Vector2) -> Vector2i:
	return Vector2i(((p - origin) / unit).round())


func fit() -> void:
	var r: Rect2 = Rect2(4, 4, 30, 16)
	var first: bool = true
	for p: Dictionary in design.get("parts", []):
		if p.has("x"):
			r = Rect2(hull(p)) if first else r.merge(Rect2(hull(p)))
			first = false
	r = r.grow(5.0)
	unit = clampf(minf(size.x / r.size.x, size.y / r.size.y), 4.0, 15.0)
	origin = size * 0.5 - r.get_center() * unit
	queue_redraw()


func zoom(at: Vector2, by: float) -> void:
	var was: float = unit
	unit = clampf(unit * by, 3.0, 26.0)
	origin = at - (at - origin) * unit / was
	queue_redraw()


func move(by: Vector2) -> void:
	origin += by
	queue_redraw()


func point(p: Vector2) -> void:
	part = -1
	pin = []
	node = -1
	var v: Vector2 = (p - origin) / unit
	for i in range((design["parts"] as Array).size() - 1, -1, -1):
		var at: Array = spots(design["parts"][i])
		for k in at.size():
			if at[k] != NOWHERE and Vector2(at[k]).distance_to(v) < 0.8:
				pin = [i, k]
				node = nets["pins"][i][k]
				queue_redraw()
				return
		if part < 0 and Rect2(room(design["parts"][i])).grow(0.3).has_point(v):
			part = i
	if part < 0:
		for run: Array in _runs:
			if Geometry2D.get_closest_point_to_segment(v, run[1], run[2]).distance_to(v) < 0.5:
				node = run[0]
	queue_redraw()


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("1a2023"))
	if design.is_empty():
		return
	var step: float = unit * 2.0
	if step > 9.0:
		for x in range(maxi(int(-origin.x / step), 0), mini(int((size.x - origin.x) / step) + 1, WIDE / 2 + 1)):
			for y in range(maxi(int(-origin.y / step), 0), mini(int((size.y - origin.y) / step) + 1, TALL / 2 + 1)):
				draw_rect(Rect2(origin + Vector2(x, y) * step, Vector2.ONE), Color(1, 1, 1, 0.13))
	for run: Array in _runs:
		var on: bool = run[0] == node
		draw_line(screen(run[1]), screen(run[2]), _hue(run[0]) if not on else Color.WHITE, 3.0 if on else 1.6, true)
	for key: Array in _dots:
		if _dots[key]:
			draw_circle(screen(key[1]), maxf(unit * 0.24, 2.0), _hue(key[0]) if key[0] != node else Color.WHITE)
	var named: Dictionary = {}
	for i in (design["parts"] as Array).size():
		_symbol(design["parts"][i], i, named)
	if not from.is_empty() and from[0] < (design["parts"] as Array).size():
		draw_line(screen(spots(design["parts"][from[0]])[from[1]]), get_local_mouse_position(), UiKit.ACCENT, 2.0, true)
	if not ghost.is_empty():
		_symbol(ghost, -1, {})
	if missing > 0:
		draw_string(get_theme_default_font(), Vector2(10, size.y - 10), "%d connections found no way: move symbols apart" % missing, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiKit.WARN)


func _hue(n: int) -> Color:
	for x: Array in probes:
		if x[0] == n:
			return x[1]
	return HUES[n % HUES.size()]


func _symbol(p: Dictionary, i: int, named: Dictionary) -> void:
	var e: Dictionary = ElParts.of(p["k"])
	var font: Font = get_theme_default_font()
	var q: int = int(p.get("q", 0))
	var at: Vector2 = Vector2(p["x"], p["y"])
	var c: Color = UiKit.ACCENT if i >= 0 and (i == chosen or i == part) else UiKit.BAD if ill.has(i) or p.get("burnt", false) else UiKit.TEXT
	var pins: Array = shape(p["k"])["pins"]
	var small: int = clampi(roundi(unit * 1.25), 7, 17)
	draw_set_transform(screen(at), q * PI * 0.5, Vector2.ONE * unit)
	var w: float = 1.5 / unit if unit < 9.0 else 0.17
	if pins.size() == 2:
		SchemeArt.two(self, e, p, c, w, circuit, i)
	elif pins.size() == 3 or e["as"] == "amp":
		SchemeArt.three(self, e, c, w)
	else:
		var r: Rect2 = Rect2(shape(p["k"])["body"])
		draw_rect(r, Color("232b2f"))
		draw_rect(r, c, false, w)
		for v: Vector2i in pins:
			if v != NOWHERE:
				draw_line(v, Vector2(v).clamp(r.position, r.end), c, w)
	draw_set_transform(Vector2.ZERO)
	var body: Rect2 = Rect2(room(p))
	var label: String = ElParts.label(p["k"], p.get("set", 0))
	if pins.size() <= 3:
		var up: Vector2 = screen(Vector2(body.position.x, body.position.y)) + Vector2(0, -4)
		if q % 2 == 1 and pins.size() == 2:
			up = screen(Vector2(body.end.x, body.get_center().y)) + Vector2(5, small * 0.4)
		if unit > 5.0:
			draw_string(font, up, "%s%d %s" % [_letter(e), i + 1, label] if i >= 0 else label, HORIZONTAL_ALIGNMENT_LEFT, -1, small, UiKit.DIM)
	elif unit > 4.5:
		draw_string(font, screen(Vector2(body.position.x + 0.5, body.position.y)) + Vector2(0, -3), "%s%d %s %s" % [_letter(e), i + 1, e["name"], label], HORIZONTAL_ALIGNMENT_LEFT, -1, small, UiKit.DIM)
	var where: Array = spots(p)
	for k in where.size():
		if where[k] == NOWHERE:
			continue
		var s: Vector2 = screen(where[k])
		if pins.size() > 3 and unit > 5.0 and e["as"] != "amp":
			var inward: Vector2 = (Vector2(body.get_center()) - Vector2(where[k]))
			var n: String = String(e["pins"][k])
			var wide: float = font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, small - 1).x
			var side: bool = where[k].x < body.position.x or where[k].x > body.end.x
			var t: Vector2 = s + (Vector2(signf(inward.x) * unit * 1.35 - (wide if inward.x < 0.0 else 0.0), small * 0.36) if side else Vector2(-wide * 0.5, signf(inward.y) * unit * 1.5 + small * 0.36))
			draw_string(font, t, n, HORIZONTAL_ALIGNMENT_LEFT, -1, small - 1, Color("9fd3cc"))
		if i >= 0:
			_end(i, k, where[k], s, named, font, small)
		if pin == [i, k] or from == [i, k]:
			draw_arc(s, maxf(unit * 0.55, 5.0), 0.0, TAU, 16, UiKit.ACCENT, 2.0, true)
			var n: String = String(e["pins"][k])
			draw_string_outline(font, s + Vector2(8, -8), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color(0, 0, 0, 0.9))
			draw_string(font, s + Vector2(8, -8), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiKit.TEXT)


## What a pin leads to when that is no line: the supply, or a screw with its name.
func _end(i: int, k: int, cell_: Vector2i, s: Vector2, named: Dictionary, font: Font, small: int) -> void:
	var n: int = nets["pins"][i][k]
	if n == nets["strip"][0]:
		draw_line(s, s - Vector2(0, unit * 1.2), Color("ff8a78"), 1.6, true)
		draw_line(s - Vector2(unit * 0.7, unit * 1.2), s - Vector2(-unit * 0.7, unit * 1.2), Color("ff8a78"), 2.0, true)
	elif n == nets["strip"][1]:
		for x: Array in [[0.0, 0.0, 1.0], [0.8, 1.0, 1.0], [0.4, 1.45, 1.45]]:
			if x[0] == 0.0:
				draw_line(s, s + Vector2(0, unit), Color("9cc0ff"), 1.6, true)
			else:
				draw_line(s + Vector2(-x[0], x[1]) * unit, s + Vector2(x[0], x[2]) * unit, Color("9cc0ff"), 1.8, true)
	else:
		var screw: int = (nets["strip"] as PackedInt32Array).find(n, 2)
		if screw >= 0 and not named.has(n):
			named[n] = true
			var text: String = ElExamples.SCREWS[screw]
			var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, small).x + 8.0
			var r: Rect2 = Rect2(s + Vector2(-w * 0.5, -small - 8.0), Vector2(w, small + 5.0))
			draw_rect(r, Color("3a3320"))
			draw_rect(r, UiKit.ACCENT, false, 1.0)
			draw_string(font, r.position + Vector2(4, small), text, HORIZONTAL_ALIGNMENT_LEFT, -1, small, UiKit.ACCENT)
		elif screw < 0 and not _runs.any(func(run: Array) -> bool: return run[0] == n):
			draw_arc(s, maxf(unit * 0.3, 2.5), 0.0, TAU, 12, UiKit.WARN, 1.5, true) # leads nowhere


static func _letter(e: Dictionary) -> String:
	return {"r": "R", "pot": "R", "ntc": "R", "ldr": "R", "c": "C", "l": "L", "trafo": "T", "d": "D", "led": "D", "pd": "D", "npn": "Q", "pnp": "Q", "nmos": "Q", "pmos": "Q", "dip": "S"}.get(e["as"], "U")
