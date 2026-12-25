class_name PcbCanvas
extends Control
## A circuit board seen from the side of its parts: outline, edge connector, copper of both sides, parts. One cell is
## half the distance of two pins, as in Pcb. It draws and says what is under the pointer; PcbPage changes things.

const FRONT: Color = Color("d98b4a")
const BACK: Color = Color("4f86c6")
const GREEN: Color = Color("1f5a41")

var design: Dictionary = {}
var live: Array = [] # parts of a running board, else those of the design
var circuit: ElCircuit = null
var unit: float = 9.0
var origin: Vector2 = Vector2.ZERO
var part: int = -1
var chosen: int = -1
var pad: Vector2i = Vector2i(-1, -1) # under the pointer
var cell_at: Vector2i = Vector2i.ZERO
var layer: int = 0 # copper that is being laid
var line: Array = [] # places of the track in the hand
var net: int = -1 # its net
var ghost: Array = [] # [part, [x, y, r]]
var bad: bool = false
var spots: Array = [] # where a rule is broken
var open_nets: Array = [] # [place, place] of what is not joined yet
var editing: bool = false

var _pads: Dictionary = {}


func _init() -> void:
	clip_contents = true
	resized.connect(fit)


func show_design(d: Dictionary, parts: Array = [], c: ElCircuit = null) -> void:
	var fresh: bool = not is_same(d, design)
	design = d
	live = parts if not parts.is_empty() else d.get("parts", [])
	circuit = c
	_pads = Pcb.pad_nets(d) if not d.is_empty() else {}
	if fresh:
		fit()
	queue_redraw()


func fit() -> void:
	if design.is_empty() or size.x < 10.0:
		return
	unit = clampf(minf(size.x / (float(design["w"]) + 4.0), size.y / (float(design["h"]) + 5.0)), 2.0, 20.0)
	origin = (size - Vector2(design["w"], design["h"]) * unit) * 0.5
	queue_redraw()


func zoom(at: Vector2, by: float) -> void:
	var was: float = unit
	unit = clampf(unit * by, 2.0, 30.0)
	origin = at - (at - origin) * unit / was
	queue_redraw()


func move(by: Vector2) -> void:
	origin += by
	queue_redraw()


func screen(v: Vector2) -> Vector2:
	return origin + v * unit


func point(p: Vector2) -> void:
	if design.is_empty():
		return
	var v: Vector2 = (p - origin) / unit
	cell_at = Vector2i(v.round())
	pad = cell_at if _pads.has(cell_at) else Vector2i(-1, -1)
	part = -1
	for i in (design["parts"] as Array).size():
		if not (design["place"][i] as Array).is_empty() and Rect2(Pcb.body(design["parts"][i]["k"], design["place"][i])).grow(-0.4).has_point(v):
			part = i
	queue_redraw()


func net_at(at: Vector2i) -> int:
	return _pads.get(at, -1)


## The track under the pointer on the layer in the hand first; -1 when there is none.
func track_at(at: Vector2i) -> int:
	for l: int in [layer, 1 - layer]:
		for i in (design["tracks"] as Array).size():
			var t: Array = design["tracks"][i]
			if t[0] == l and Rect2i(mini(t[1], t[3]), mini(t[2], t[4]), absi(t[3] - t[1]) + 1, absi(t[4] - t[2]) + 1).has_point(at):
				return i
	return -1


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("181c1f"))
	if design.is_empty():
		return
	var r: Rect2 = Rect2(origin, Vector2(design["w"], design["h"]) * unit)
	draw_rect(Rect2(r.position + Vector2(4, 5), r.size), Color(0, 0, 0, 0.35))
	draw_rect(r, GREEN)
	draw_rect(r, GREEN.lightened(0.25), false, 1.5)
	for v: Vector2 in [Vector2(1.6, design["h"] - 1.6), Vector2(design["w"] - 1.6, design["h"] - 1.6), Vector2(design["w"] - 1.6, 1.6)]:
		draw_circle(screen(v), unit * 0.8, Color("181c1f")) # holes for screws
	if editing and unit > 6.0:
		for x in range(2, int(design["w"]) - 1, 2):
			for y in range(2, int(design["h"]) - 1, 2):
				draw_rect(Rect2(screen(Vector2(x, y)), Vector2.ONE), Color(1, 1, 1, 0.16))
	for l: int in [1, 0]:
		for t: Array in design["tracks"]:
			if t[0] == l:
				var c: Color = Color(FRONT if l == 0 else BACK, 0.95 if not editing or l == layer else 0.6)
				draw_line(screen(Vector2(t[1], t[2])), screen(Vector2(t[3], t[4])), c, maxf(unit * 0.42, 1.0), true)
				draw_circle(screen(Vector2(t[1], t[2])), maxf(unit * 0.21, 0.5), c)
				draw_circle(screen(Vector2(t[3], t[4])), maxf(unit * 0.21, 0.5), c)
	for v: Array in design["vias"]:
		draw_circle(screen(Vector2(v[0], v[1])), unit * 0.46, Color("c9ccd0"))
		draw_circle(screen(Vector2(v[0], v[1])), unit * 0.2, Color("181c1f"))
	var hot: int = net if not line.is_empty() else net_at(pad)
	for at: Vector2i in _pads:
		var on: bool = hot >= 0 and _pads[at] == hot
		draw_circle(screen(Vector2(at)), unit * 0.62, UiKit.ACCENT if on else Color("d9b26a"))
		draw_circle(screen(Vector2(at)), unit * 0.24, Color("20241f"))
	var a: PartArt = PartArt.new(self, origin, unit * 2.0)
	for i in Pcb.EDGE:
		var at: Vector2 = Vector2(Pcb.edge_pad(i))
		a.text(at * 0.5 - Vector2(0, 0.66), ElExamples.SCREWS[i], 0.62, UiKit.TEXT)
	for i in (design["parts"] as Array).size():
		if (design["place"][i] as Array).is_empty() or (not ghost.is_empty() and ghost[0] == i):
			continue
		if i == chosen or i == part:
			var b: Rect2i = Pcb.body(design["parts"][i]["k"], design["place"][i])
			draw_rect(Rect2(screen(Vector2(b.position) - Vector2(0.1, 0.1)), (Vector2(b.size) - Vector2(0.8, 0.8)) * unit), UiKit.ACCENT, false, 2.0)
		if editing and not line.is_empty():
			var b: Rect2i = Pcb.body(design["parts"][i]["k"], design["place"][i])
			draw_rect(Rect2(screen(Vector2(b.position)), (Vector2(b.size) - Vector2.ONE) * unit), Color(1, 1, 1, 0.25), false, 1.0) # see the copper under it
		else:
			a.part(live[i] if i < live.size() else design["parts"][i], legs_of(i, design["place"][i]), circuit, i)
	if not ghost.is_empty():
		a.part(design["parts"][ghost[0]], legs_of(ghost[0], ghost[1]))
		var b: Rect2i = Pcb.body(design["parts"][ghost[0]]["k"], ghost[1])
		draw_rect(Rect2(screen(Vector2(b.position)), (Vector2(b.size) - Vector2.ONE) * unit), UiKit.BAD if bad else UiKit.GOOD, false, 2.0)
	for x: Array in open_nets:
		draw_line(screen(Vector2(x[0])), screen(Vector2(x[1])), Color(1, 1, 0.7, 0.5), 1.0, true)
	if not line.is_empty():
		var c: Color = FRONT if layer == 0 else BACK
		var last: Vector2i = line[-1]
		var to: Vector2i = straight(last, cell_at)
		for k in line.size() - 1:
			draw_line(screen(Vector2(line[k])), screen(Vector2(line[k + 1])), c.lightened(0.3), maxf(unit * 0.42, 2.0), true)
		draw_line(screen(Vector2(last)), screen(Vector2(to)), c.lightened(0.5), maxf(unit * 0.42, 2.0), true)
	for v: Variant in spots:
		draw_arc(screen(Vector2(v)), unit * 1.8, 0.0, TAU, 24, UiKit.BAD, 2.5, true)
	if part >= 0 and unit > 5.0:
		var names: Array = ElParts.pins(design["parts"][part]["k"])
		var legs: PackedVector2Array = legs_of(part, design["place"][part])
		for k in legs.size():
			var s: Vector2 = a.at(legs[k]) + Vector2(-5, -7)
			draw_string_outline(get_theme_default_font(), s, str(names[k]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 5, Color(0, 0, 0, 0.9))
			draw_string(get_theme_default_font(), s, str(names[k]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiKit.TEXT)


func legs_of(i: int, place: Array) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for v: Vector2i in Pcb.pads(design["parts"][i]["k"], place):
		out.append(Vector2(v) * 0.5)
	return out


## Copper runs along the grid only.
static func straight(from: Vector2i, to: Vector2i) -> Vector2i:
	return Vector2i(to.x, from.y) if absi(to.x - from.x) >= absi(to.y - from.y) else Vector2i(from.x, to.y)
