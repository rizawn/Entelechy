class_name SheetCanvas
extends Control
## A drawn circuit: symbols, pins, lines or names of nets, and in a trial what stands on them. One step of the grid is
## half the distance of two pins of a gate. It draws and says what is under the pointer; SheetPage changes things.

const LINES_MOST: int = 7 # ends of a net that are joined by lines; more get its name instead
const FAR: int = 46
const MARKS: Dictionary = {-3: "", -2: "z", -1: "?", 0: "0", 1: "1"}

var sheet: Dictionary = {}
var unit: float = 9.0
var origin: Vector2 = Vector2(60, 60)
var chosen: Array = [] # numbers of parts;  -1 - i for port i
var part: int = -9999 # under the pointer, as in chosen
var pin: Array = [] # [part, pin] under the pointer, as Sheet wants it
var from: Array = [] # end of the line in the hand
var ghost: Dictionary = {} # part in the hand
var ghost_port: bool = false
var frame: Rect2 = Rect2()
var faults: Array = [] # of SheetRules
var bench: SheetBench = null # a trial that runs
var names: bool = false # names at every pin instead of lines
var pointer: Vector2 = Vector2.ZERO

var _net_ends: Dictionary = {}
var _flat_net: Dictionary = {} # net of the sheet -> node of the trial
var _hot: String = ""
var _lines: Array = [] # of SheetLines
var _tagged: Dictionary = {} # nets that show their name instead
var _stale: bool = true # something stands elsewhere than when the lines were found
var _corner: Vector2 = Vector2.ZERO # of the part that is being drawn


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL


func show_sheet(s: Dictionary, look: bool = false) -> void:
	sheet = s
	changed()
	if look:
		fit()


## After anything about the sheet is different.
func changed() -> void:
	_net_ends = Sheet.nets(sheet) if not sheet.is_empty() else {}
	_stale = true
	chosen = chosen.filter(func(i: int) -> bool: return i < (sheet["parts"] as Array).size() if i >= 0 else -1 - i < (sheet["ports"] as Array).size())
	queue_redraw()


func trial(b: SheetBench) -> void:
	bench = b
	_flat_net = {}
	if b != null:
		for i in (b.flat["nets"] as Array).size():
			_flat_net[b.flat["nets"][i]] = i
	queue_redraw()


func bounds() -> Rect2:
	var r: Rect2 = Rect2()
	for q: Dictionary in sheet.get("ports", []):
		r = _port_box(q) if r.size == Vector2.ZERO else r.merge(_port_box(q))
	for p: Dictionary in sheet.get("parts", []):
		r = Rect2(SheetShape.box(p)) if r.size == Vector2.ZERO else r.merge(Rect2(SheetShape.box(p)))
	return r if r.size != Vector2.ZERO else Rect2(0, 0, 44, 30)


func fit() -> void:
	var r: Rect2 = bounds().grow(3.0)
	if size.x < 10.0:
		return
	unit = clampf(minf(size.x / maxf(r.size.x, 1.0), size.y / maxf(r.size.y, 1.0)), 2.5, 13.0)
	origin = size * 0.5 - r.get_center() * unit
	queue_redraw()


func zoom(at: Vector2, by: float) -> void:
	var was: float = unit
	unit = clampf(unit * by, 2.0, 28.0)
	origin = at - (at - origin) * unit / was
	queue_redraw()


func move(by: Vector2) -> void:
	origin += by
	queue_redraw()


func screen(v: Vector2) -> Vector2:
	return origin + v * unit


func grid(at: Vector2) -> Vector2i:
	return Vector2i(((at - origin) / unit).round())


static func _port_box(q: Dictionary) -> Rect2:
	var w: float = 2.5 + 0.72 * String(q["n"]).length()
	return Rect2(q["x"] - (0.0 if q["d"] == "out" else w), q["y"] - 1.0, w, 2.0)


## Where the end of a net is.
func place(end: Array) -> Vector2:
	if end[0] < 0:
		return Vector2(sheet["ports"][end[1]]["x"], sheet["ports"][end[1]]["y"])
	return Vector2(SheetShape.at(sheet["parts"][end[0]], end[1]))


func point(at: Vector2) -> void:
	pointer = at
	var v: Vector2 = (at - origin) / unit
	part = -9999
	pin = []
	var near: float = maxf(0.8, 6.0 / unit)
	for i in (sheet["ports"] as Array).size():
		if _port_box(sheet["ports"][i]).grow(0.2).has_point(v):
			part = -1 - i
		if place([-1, i]).distance_to(v) < near:
			pin = [-1, i]
	for i in (sheet["parts"] as Array).size():
		var p: Dictionary = sheet["parts"][i]
		if Rect2(SheetShape.box(p)).grow(0.3).has_point(v):
			part = i
		if Rect2(SheetShape.box(p)).grow(near).has_point(v):
			for name: String in SheetShape.of(p)["pins"]:
				var d: float = Vector2(SheetShape.at(p, name)).distance_to(v)
				if d < near:
					near = d
					pin = [i, name]
	_hot = Sheet.net_at(sheet, pin) if not pin.is_empty() else ""
	queue_redraw()


# ---------------------------------------------------------------- what stands on it

## 1, 0, -1 neither, -2 nothing holds it, -3 no trial.
func level(net: String) -> int:
	if bench == null or not _flat_net.has(net):
		return -3
	return bench.level_of(_flat_net[net])


func _colour(net: String) -> Color:
	if net == "+":
		return Color("e0634f")
	if net == "-":
		return Color("7f9bb8")
	match level(net):
		1:
			return Color("7bd88f")
		0:
			return Color("5d7f93")
		-1:
			return Color("e6b84a")
		-2:
			return Color("8d8f92")
	return Color("9fb4b0")


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("171b1d"))
	if sheet.is_empty():
		return
	if unit > 5.0:
		var a: Vector2i = grid(Vector2.ZERO)
		var b: Vector2i = grid(size)
		for x in range(a.x - posmod(a.x, 2), b.x + 1, 2):
			for y in range(a.y - posmod(a.y, 2), b.y + 1, 2):
				draw_rect(Rect2(screen(Vector2(x, y)), Vector2.ONE), Color(1, 1, 1, 0.09))
	if _stale:
		_find_lines()
	for l: Array in _lines:
		var net: String = l[0]
		draw_polyline(Transform2D(0.0, Vector2(unit, unit), 0.0, origin) * (l[1] as PackedVector2Array), UiKit.ACCENT if net == _hot else _colour(net), clampf(unit * 0.16, 1.0, 2.5) * (1.5 if net == _hot else 1.0), true)
	var font: Font = get_theme_default_font()
	for i in (sheet["parts"] as Array).size():
		_part(sheet["parts"][i], i, _tagged, font)
	for i in (sheet["ports"] as Array).size():
		_port(sheet["ports"][i], i, font)
	if not ghost.is_empty():
		_part(ghost, -1, {}, font)
	if not from.is_empty():
		draw_line(screen(place(from)), pointer, UiKit.ACCENT, 1.5, true)
	if not pin.is_empty():
		draw_circle(screen(place(pin)), maxf(unit * 0.5, 4.0), Color(UiKit.ACCENT, 0.8), false, 1.5)
		_hint(font)
	if frame.size != Vector2.ZERO:
		draw_rect(frame.abs(), Color(UiKit.ACCENT, 0.15))
		draw_rect(frame.abs(), UiKit.ACCENT, false, 1.0)


## The end before number k that is nearest to it: lines join each end to the ones already joined.
static func _nearest(at: Array, k: int) -> Vector2:
	var best: Vector2 = at[0]
	for j in k:
		if (at[j] - at[k]).length_squared() < (best - at[k]).length_squared():
			best = at[j]
	return best


## Which nets are drawn as lines and which way they go; the others show their names.
func _find_lines() -> void:
	_stale = false
	_tagged = {}
	var ends: Dictionary = {}
	for net: String in _net_ends:
		if net in ["+", "-"]:
			continue
		var at: Array = (_net_ends[net] as Array).map(func(end: Array) -> Array: return [place(end), _way_out(end)])
		at.sort_custom(func(x: Array, y: Array) -> bool: return x[0].x < y[0].x if x[0].x != y[0].x else x[0].y < y[0].y)
		var spots: Array = at.map(func(x: Array) -> Vector2: return x[0])
		if names or at.size() > LINES_MOST or range(1, at.size()).any(func(k: int) -> bool: return (spots[k] - _nearest(spots, k)).length() > FAR):
			_tagged[net] = true
		else:
			ends[net] = at
	var all: Array[Rect2] = []
	for p: Dictionary in sheet["parts"]:
		all.append(Rect2(SheetShape.box(p)))
	for q: Dictionary in sheet["ports"]:
		all.append(_port_box(q))
	_lines = SheetLines.of(all, ends)


## The way a line leaves an end: away from its part.
func _way_out(end: Array) -> Vector2:
	if end[0] < 0:
		return Vector2.LEFT if sheet["ports"][end[1]]["d"] == "out" else Vector2.RIGHT
	var s: Dictionary = SheetShape.of(sheet["parts"][end[0]])
	var v: Vector2i = s["pins"].get(end[1], Vector2i.ZERO)
	return Vector2.LEFT if v.x <= 0 else Vector2.RIGHT if v.x >= int(s["w"]) else Vector2.UP if v.y <= 0 else Vector2.DOWN


func _part(p: Dictionary, i: int, tagged: Dictionary, font: Font) -> void:
	var shape: Dictionary = SheetShape.of(p)
	var kind: String = p["k"]
	var box: Rect2 = Rect2(screen(Vector2(p["x"], p["y"])), Vector2(shape["w"], shape["h"]) * unit)
	if not box.grow(60.0).intersects(Rect2(Vector2.ZERO, size)):
		return
	var picked: bool = i >= 0 and (chosen.has(i) or i == part)
	var bad: bool = i >= 0 and faults.any(func(f: Dictionary) -> bool: return f["part"] == i and f["hard"])
	var c: Color = UiKit.ACCENT if i < 0 or chosen.has(i) else Color("e0634f") if bad else Color("d8dfdc")
	var e: Dictionary = {} if Sheet.is_module(kind) or Sheet.GATES.has(kind) else ElParts.of(kind)
	if i >= 0 and bench != null and _burnt(i):
		c = Color("e0634f")
	var upright: Dictionary = SheetShape.of(p.merged({"r": 0}, true))
	var way: Transform2D = Transform2D(0.0, Vector2(unit, unit), 0.0, origin) * SheetShape.way(p)
	var w: float = 0.16
	var boxed: bool = true
	if Sheet.GATES.has(kind) and (upright["pins"] as Dictionary).size() <= 3 and not kind in ["g:sr", "g:latch"]:
		boxed = false
		draw_set_transform_matrix(way)
		SheetGate.draw(self, kind, c, w)
	elif e.get("as", "") in ["npn", "pnp", "nmos", "pmos", "pot", "reg", "amp"]:
		boxed = false
		var flip: bool = e["as"] in ["pnp", "pmos"]
		draw_set_transform_matrix(way * (Transform2D(Vector2(1, 0), Vector2(0, -1), Vector2(0, 4)) if flip else Transform2D(0.0, Vector2(0, {"pot": 1, "reg": 2, "amp": 3}.get(e["as"], 4)))))
		SchemeArt.three(self, e, c, w)
	elif e.get("as", "") in ["r", "ntc", "ldr", "c", "l", "d", "led", "pd", "three"] and upright["pins"].size() == 2:
		boxed = false
		draw_set_transform_matrix(way * Transform2D(0.0, Vector2(0, 1)))
		SchemeArt.two(self, e, p, c, w, null, -1)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if boxed:
		draw_rect(box, Color("222a2c") if not Sheet.is_module(kind) else Color("20303a"))
		draw_rect(box, c, false, clampf(unit * 0.16, 1.0, 2.5))
	elif picked:
		draw_rect(box, Color(UiKit.ACCENT, 0.35), false, 1.0)
	var small: int = clampi(int(unit * 1.15), 6, 17)
	_corner = Vector2(p["x"], p["y"])
	for name: String in shape["pins"]:
		var at: Vector2 = Vector2(p["x"], p["y"]) + Vector2(shape["pins"][name])
		var net: String = p["n"].get(name, "")
		draw_circle(screen(at), maxf(unit * 0.22, 1.5), _colour(net) if net != "" else Color("666a6c"))
		if boxed and unit > 5.0:
			_word(font, name, at, shape, small, Color("aeb8b5"), true)
		if net in ["+", "-"]:
			_supply(at, shape, net)
		elif net != "" and (tagged.has(net) or i >= 0 and (_net_ends.get(net, []) as Array).size() < 2) and unit > 4.0:
			_word(font, net, at, shape, small, UiKit.ACCENT if net == _hot else _colour(net), false)
	if i < 0 or unit < 4.5:
		return
	var title: String = Sheet.name_of(p) if boxed else ""
	var value: String = SheetPage.value_text(p)
	if boxed:
		draw_string(font, box.position + Vector2(0, -unit * 0.35), "%d  %s" % [i + 1, title], HORIZONTAL_ALIGNMENT_LEFT, -1, small, c)
		if value != "" and unit > 6.0:
			draw_string(font, box.position + Vector2(0, box.size.y + small), value, HORIZONTAL_ALIGNMENT_LEFT, -1, small, UiKit.DIM)
	else:
		draw_string(font, Vector2(box.position.x, box.position.y - unit * 0.3), "%d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, small, UiKit.DIM)
		if value != "":
			draw_string(font, Vector2(box.position.x + small * 1.3, box.position.y - unit * 0.3), value, HORIZONTAL_ALIGNMENT_LEFT, -1, small, UiKit.TEXT)


func _burnt(i: int) -> bool:
	for k in (bench.flat["at"] as PackedStringArray).size():
		if (bench.flat["at"][k] as String).get_slice("/", 0) == str(i + 1) and bench.c.parts[k].get("burnt", false):
			return true
	return false


## A word at a pin, inside of the box or outside of it, on the side where the pin is.
func _word(font: Font, word: String, at: Vector2, shape: Dictionary, small: int, c: Color, inside: bool) -> void:
	var rel: Vector2 = at - _corner
	var left: bool = rel.x <= 0.0
	var right: bool = rel.x >= float(shape["w"])
	var wide: float = font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, small).x
	var p: Vector2 = screen(at)
	if left or right:
		p.x += (unit * 0.5 if left == inside else -wide - unit * 0.5)
		p.y += small * (0.35 if inside else -0.25)
	else:
		p.x += unit * 0.3
		p.y += (small * 1.1 if (rel.y <= 0.0) == inside else -small * 0.4)
	draw_string(font, p, word, HORIZONTAL_ALIGNMENT_LEFT, -1, small, c)


func _supply(at: Vector2, shape: Dictionary, net: String) -> void:
	var rel: Vector2 = at - _corner
	var out: Vector2 = Vector2.LEFT if rel.x <= 0.0 else Vector2.RIGHT if rel.x >= float(shape["w"]) else Vector2.UP if rel.y <= 0.0 else Vector2.DOWN
	var tip: Vector2 = at + out * 1.2
	var c: Color = _colour(net)
	draw_line(screen(at), screen(tip), c, 1.5)
	draw_circle(screen(tip), unit * 0.55, Color("171b1d"))
	draw_circle(screen(tip), unit * 0.55, c, false, 1.2)
	draw_line(screen(tip - Vector2(0.3, 0)), screen(tip + Vector2(0.3, 0)), c, 1.4)
	if net == "+":
		draw_line(screen(tip - Vector2(0, 0.3)), screen(tip + Vector2(0, 0.3)), c, 1.4)


func _port(q: Dictionary, i: int, font: Font) -> void:
	var r: Rect2 = _port_box(q)
	var c: Color = UiKit.ACCENT if chosen.has(-1 - i) or part == -1 - i else _colour(q["n"]) if bench != null else Color("cfa95e")
	var a: Vector2 = screen(r.position)
	var b: Vector2 = a + r.size * unit
	var mid: float = (a.y + b.y) * 0.5
	var nose: float = unit * 0.9
	var points: PackedVector2Array = [a, Vector2(b.x - nose, a.y), Vector2(b.x, mid), Vector2(b.x - nose, b.y), Vector2(a.x, b.y), a] # inputs and outputs both point the way of the signal
	draw_colored_polygon(points.slice(0, 5), Color(c, 0.14))
	draw_polyline(points, c, 1.4)
	var small: int = clampi(int(unit * 1.2), 6, 18)
	var word: String = q["n"]
	if bench != null:
		word += " %s" % MARKS[clampi(level(q["n"]), -3, 1)]
	draw_string(font, Vector2(a.x + unit * 0.35, mid + small * 0.36), word, HORIZONTAL_ALIGNMENT_LEFT, -1, small, c)
	if int(q["s"]) > 0 and unit > 5.0:
		draw_string(font, Vector2(a.x, a.y - unit * 0.25), "screw %d" % q["s"], HORIZONTAL_ALIGNMENT_LEFT, -1, clampi(int(unit * 0.85), 5, 14), UiKit.DIM)


func _hint(font: Font) -> void:
	var words: String = "%s" % (sheet["ports"][pin[1]]["n"] if pin[0] < 0 else "%s, pin %s" % [SheetRules.title(sheet, pin[0]), pin[1]])
	if _hot != "":
		words += "   net %s" % _hot
		if bench != null and _flat_net.has(_hot):
			words += "   %.2f V" % bench.volts_of(_flat_net[_hot])
	var wide: float = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var at: Vector2 = (pointer + Vector2(16, -14)).clamp(Vector2(4, 20), Vector2(maxf(size.x - wide - 12.0, 4.0), size.y - 8.0))
	draw_rect(Rect2(at - Vector2(5, 15), Vector2(wide + 10, 21)), Color(0.05, 0.07, 0.08, 0.92))
	draw_string(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiKit.TEXT)
