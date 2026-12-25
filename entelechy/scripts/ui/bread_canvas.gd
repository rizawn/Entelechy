class_name BreadCanvas
extends Control
## A breadboard as it lies on the bench, with everything on it and the screws below. It shows a Bread design and tells
## what is under the pointer; changing the design is up to its owner. The same picture lies on the bench in the world.

const PLASTIC: Color = Color("e9e4d6")
const HOLE: Color = Color("39352d")
const COLOURS: Array = [Color("cf2e22"), Color("23262b"), Color("2f7fc4"), Color("e0a21f"), Color("3f9a49"), Color("c96a25"), Color("8a55b5"), Color("8b9097")]
const ROWS: Array = [0.95, 1.95, 3.6, 4.6, 5.6, 6.6, 7.6, 10.2, 11.2, 12.2, 13.2, 14.2, 15.85, 16.85]
const SCREW_Y: float = 20.2
const TALL: float = 22.2
const LETTERS: String = "abcdefghij"

var design: Dictionary = {}
var circuit: ElCircuit = null
var unit: float = 14.0
var origin: Vector2 = Vector2.ZERO
var screws: int = 17
var alone: bool = false # the picture on the bench: no zoom, no pointer

var hole: int = -1 # under the pointer
var part: int = -1
var cord: int = -1 # wire under the pointer
var chosen: int = -1 # part that is being looked at
var from: int = -1 # hole a wire or a leg starts at
var ghost: Dictionary = {} # part in the hand, where it would stand
var bad: bool = false
var probes: Array = [] # [hole, colour]
var _drag: bool = false
var _base: Control = Control.new()


func _init() -> void:
	clip_contents = true
	_base.show_behind_parent = true
	_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base.set_anchors_preset(Control.PRESET_FULL_RECT)
	_base.draw.connect(_draw_base)
	add_child(_base)
	resized.connect(fit)


func show_design(d: Dictionary, c: ElCircuit = null) -> void:
	var fresh: bool = design.get("board", "") != d.get("board", "")
	design = d
	circuit = c
	if fresh:
		fit()
	_base.queue_redraw()
	queue_redraw()


## Shows the whole board, or as much of a long one as stays readable.
func fit() -> void:
	if design.is_empty() or size.x < 10.0:
		return
	var wide: float = wide_of(design) + 1.0
	unit = clampf(minf(size.x / wide, size.y / (TALL + 0.6)), 1.0 if alone else 9.5, 40.0)
	origin = Vector2(maxf((size.x - wide * unit) * 0.5, 0.0) + unit * 0.5, (size.y - TALL * unit) * 0.5)
	_base.queue_redraw()
	queue_redraw()


static func wide_of(d: Dictionary) -> float:
	return maxf(Bread.columns(d) + 2.0, 24.0)


# ---------------------------------------------------------------- places

func spot(h: int) -> Vector2:
	var row: int = h / Bread.WIDE
	var col: int = h % Bread.WIDE
	if row == Bread.STRIP:
		var wide: float = wide_of(design)
		var step: float = minf(wide / screws, 3.0)
		return Vector2((wide - step * (screws - 1)) * 0.5 + step * col, SCREW_Y)
	return Vector2(col + 1.5 + (wide_of(design) - Bread.columns(design) - 2.0) * 0.5, ROWS[row])


func screen(h: int) -> Vector2:
	return origin + spot(h) * unit


## The hole at a place of the screen, -1 when there is none near.
func hole_at(p: Vector2) -> int:
	var v: Vector2 = (p - origin) / unit
	if absf(v.y - SCREW_Y) < 1.2:
		for i in screws:
			if absf(spot(Bread.hole(Bread.STRIP, i)).x - v.x) < 0.9:
				return Bread.hole(Bread.STRIP, i)
		return -1
	for row in ROWS.size():
		if absf(v.y - ROWS[row]) <= 0.5:
			var h: int = Bread.hole(row, roundi(v.x - spot(Bread.hole(row, 0)).x))
			return h if v.x > 0.5 and h / Bread.WIDE == row and Bread.exists(design, h, screws) else -1
	return -1


func legs_of(p: Dictionary) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for h: int in Bread.legs(p):
		out.append(spot(h))
	return out


func _part_at(p: Vector2) -> int:
	var v: Vector2 = (p - origin) / unit
	for i in range((design["parts"] as Array).size() - 1, -1, -1):
		var legs: PackedVector2Array = legs_of(design["parts"][i])
		if legs.size() == 2:
			var c: Vector2 = Geometry2D.get_closest_point_to_segment(v, legs[0].lerp(legs[1], 0.2), legs[0].lerp(legs[1], 0.8))
			if c.distance_to(v) < 0.55:
				return i
		elif not legs.is_empty():
			var r: Rect2 = Rect2(legs[0], Vector2.ZERO)
			for x: Vector2 in legs:
				r = r.expand(x)
			if r.grow_individual(0.5, 1.6 if legs.size() == 3 else -0.5, 0.5, -0.4 if legs.size() == 3 else -0.5).has_point(v):
				return i
	return -1


func _cord_at(p: Vector2) -> int:
	for i in range((design["wires"] as Array).size() - 1, -1, -1):
		var c: PackedVector2Array = _curve(design["wires"][i])
		for k in c.size() - 1:
			if Geometry2D.get_closest_point_to_segment(p, c[k], c[k + 1]).distance_to(p) < maxf(unit * 0.28, 3.0):
				return i
	return -1


## Looks what is under the pointer. A part and a wire hide the holes under them.
func point(p: Vector2) -> void:
	hole = hole_at(p)
	part = _part_at(p)
	cord = _cord_at(p) if part < 0 else -1
	queue_redraw()


func zoom(at: Vector2, by: float) -> void:
	var was: float = unit
	unit = clampf(unit * by, 5.0, 44.0)
	origin = at - (at - origin) * unit / was
	_inside()


func move(by: Vector2) -> void:
	origin += by
	_inside()


func _inside() -> void:
	var all: Vector2 = Vector2(wide_of(design) + 1.0, TALL) * unit
	for k in 2:
		origin[k] = clampf(origin[k], minf(size[k] - all[k], 0.0), maxf(size[k] - all[k], unit * 0.5)) if all[k] > size[k] else (size[k] - all[k]) * 0.5
	_base.queue_redraw()
	queue_redraw()


# ---------------------------------------------------------------- drawing

func _draw_base() -> void:
	if design.is_empty():
		return
	var a: PartArt = PartArt.new(_base, origin, unit)
	var n: int = Bread.columns(design)
	var left: float = spot(0).x - 1.5
	var rails: bool = Bread.BOARDS[design["board"]]["rails"]
	var from_y: float = 0.1 if rails else 2.6
	var to_y: float = 17.7 if rails else 15.2
	a.box(Vector2(left + (n + 2) * 0.5 + 0.15, (from_y + to_y) * 0.5 + 0.2), Vector2(n + 2, to_y - from_y), 0.0, Color(0, 0, 0, 0.35))
	a.box(Vector2(left + (n + 2) * 0.5, (from_y + to_y) * 0.5), Vector2(n + 2, to_y - from_y), 0.0, PLASTIC)
	a.box(Vector2(left + (n + 2) * 0.5, 8.9), Vector2(n + 2, 0.9), 0.0, PLASTIC.darkened(0.12))
	if rails:
		var cut: int = Bread.BOARDS[design["board"]].get("cut", n)
		for x: Array in [[0.4, 0], [2.5, 1], [15.3, 0], [17.4, 1]]:
			for half: Array in [[0, cut], [cut, n]]:
				if half[1] > half[0]:
					a.line(Vector2(left + 1.2 + half[0], x[0]), Vector2(left + 0.8 + half[1], x[0]), Color("c5281c") if x[1] == 0 else Color("2f4f9a"), 0.1)
	for row in ROWS.size():
		if not rails and row in [0, 1, 12, 13]:
			continue
		for col in n:
			var c: Vector2 = a.at(spot(Bread.hole(row, col)))
			if c.x > -unit and c.x < _base.size.x + unit:
				_base.draw_rect(Rect2(c - Vector2.ONE * unit * 0.21, Vector2.ONE * unit * 0.42), HOLE)
		if row >= 2 and row <= 11:
			a.text(Vector2(left + 0.55, ROWS[row]), LETTERS[row - 2], 0.75, Color("7a7466"))
			a.text(Vector2(left + n + 1.5, ROWS[row]), LETTERS[row - 2], 0.75, Color("7a7466"))
		else:
			a.text(Vector2(left + 0.55, ROWS[row]), "+" if row in [0, 12] else "-", 0.95, Color("c5281c") if row in [0, 12] else Color("2f4f9a"))
	for col in range(4, n, 5):
		a.text(Vector2(spot(Bread.hole(2, col)).x, 2.95), str(col + 1), 0.55, Color("7a7466"))
		a.text(Vector2(spot(Bread.hole(2, col)).x, 14.85), str(col + 1), 0.55, Color("7a7466"))
	var first: Vector2 = spot(Bread.hole(Bread.STRIP, 0))
	var last: Vector2 = spot(Bread.hole(Bread.STRIP, screws - 1))
	a.box((first + last) * 0.5 + Vector2(0, 0.25), Vector2(last.x - first.x + 2.2, 2.7), 0.0, Color("2d3034"))
	for i in screws:
		var c: Vector2 = spot(Bread.hole(Bread.STRIP, i))
		a.disc(c, 0.62, Color("8e6a2a"))
		a.disc(c, 0.5, Color("d1a552"))
		a.line(c - Vector2(0.34, 0.2), c + Vector2(0.34, 0.2), Color("6d4f1c"), 0.13)
		a.text(c + Vector2(0, 1.05), ElExamples.SCREWS[i], 0.72, Color("ff8a78") if i == 0 else Color("9cc0ff") if i == 1 else UiKit.TEXT)


func _curve(w: Array) -> PackedVector2Array:
	var a: Vector2 = screen(w[0])
	var b: Vector2 = screen(w[1])
	var side: Vector2 = (b - a).orthogonal().normalized() * minf(a.distance_to(b) * 0.12, unit * 1.4) * (1.0 if (int(w[0]) + int(w[1])) % 2 == 0 else -1.0)
	var out: PackedVector2Array = []
	for k in 13:
		var t: float = k / 12.0
		out.append(a.lerp(b, t) + side * sin(PI * t))
	return out


func _draw() -> void:
	if design.is_empty():
		return
	var a: PartArt = PartArt.new(self, origin, unit)
	if from >= 0 or hole >= 0:
		_metal(a, from if from >= 0 else hole)
	for i in (design["parts"] as Array).size():
		var legs: PackedVector2Array = legs_of(design["parts"][i])
		if i == chosen or i == part:
			for v: Vector2 in legs:
				a.disc(v, 0.42, Color(UiKit.ACCENT, 0.9))
		a.part(design["parts"][i], legs, circuit, i)
	for i in (design["wires"] as Array).size():
		var w: Array = design["wires"][i]
		var c: Color = COLOURS[clampi(int(w[2]), 0, 7)]
		var line: PackedVector2Array = _curve(w)
		if i == cord:
			draw_polyline(line, UiKit.ACCENT, unit * 0.55, true)
		draw_polyline(line, c.darkened(0.45), unit * 0.34, true)
		draw_polyline(line, c, unit * 0.22, true)
		for h: int in [w[0], w[1]]:
			a.disc(spot(h), 0.2, c.darkened(0.3))
	for x: Array in probes:
		var c: Vector2 = spot(x[0])
		a.disc(c, 0.36, x[1])
		a.line(c, c + Vector2(0.9, -1.6), x[1], 0.22)
	if from >= 0 and ghost.is_empty() and not alone:
		draw_line(screen(from), get_local_mouse_position(), UiKit.ACCENT, maxf(unit * 0.2, 2.0), true)
	if not ghost.is_empty():
		var legs: PackedVector2Array = legs_of(ghost)
		a.part(ghost, legs)
		for v: Vector2 in legs:
			draw_arc(a.at(v), unit * 0.45, 0.0, TAU, 16, UiKit.BAD if bad else UiKit.GOOD, 2.0, true)
	if not alone:
		_names(a)


## What hangs together under the plastic lights up, so that nobody has to know a breadboard by heart.
func _metal(a: PartArt, h: int) -> void:
	var n: Dictionary = Bread.nets(design, screws)
	var node: int = Bread.node_at(design, n, h)
	var own: int = Bread.metal(design, h)
	for row in ROWS.size():
		if not Bread.exists(design, Bread.hole(row, 0), screws):
			continue
		for col in Bread.columns(design):
			var x: int = Bread.hole(row, col)
			var m: int = Bread.metal(design, x)
			if m == own or (node >= 0 and n["at"].get(m, -1) == node):
				draw_rect(Rect2(a.at(spot(x)) - Vector2.ONE * unit * 0.42, Vector2.ONE * unit * 0.84), Color(UiKit.ACCENT, 0.75 if m == own else 0.4))
	for i in screws:
		var x: int = Bread.hole(Bread.STRIP, i)
		if x == own or (node >= 0 and n["at"].get(x, -1) == node):
			draw_arc(a.at(spot(x)), unit * 0.78, 0.0, TAU, 20, UiKit.ACCENT, 2.0, true)


func _names(a: PartArt) -> void:
	for h: int in design["names"]:
		tag(a.at(spot(h)) + Vector2(4, -unit * 0.6), design["names"][h], UiKit.TEXT)
	var i: int = part if part >= 0 else chosen
	if i < 0 or i >= (design["parts"] as Array).size():
		return
	var p: Dictionary = design["parts"][i]
	var legs: PackedVector2Array = legs_of(p)
	var names: Array = ElParts.pins(p["k"])
	for k in legs.size():
		if legs.size() > 2 or ElParts.of(p["k"]).get("polar", false):
			var up: bool = legs[k].y < legs_middle(legs).y or legs.size() < 4
			tag(a.at(legs[k]) + Vector2(-unit * 0.2, -unit * 0.7 if up else unit * 1.5), String(names[k]), UiKit.TEXT)


static func legs_middle(legs: PackedVector2Array) -> Vector2:
	var m: Vector2 = Vector2.ZERO
	for v: Vector2 in legs:
		m += v / legs.size()
	return m


func tag(at: Vector2, text: String, c: Color) -> void:
	var font: Font = get_theme_default_font()
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color(0, 0, 0, 0.9))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, c)
