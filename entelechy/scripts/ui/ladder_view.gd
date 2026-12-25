class_name LadderView
extends Control
## The rungs of a PlcText drawn as electricians draw them: contacts from the left rail, coil at the right one. The same
## trees the controller works by; what is on now is lit. A click on a rung tells its line; with `edits` a click chooses a
## place in it (see RungEdit) and names can be drawn onto it.

signal picked(line: int)
signal chosen(place: Array)
signal dropped(place: Array, name: String)

const CELL: Vector2 = Vector2(124.0, 46.0)
const EDGE: float = 14.0
const ON: Color = Color("7fd08a")
const OFF: Color = Color("8d9490")

var prog: PlcText = null
var core: PlcCore = null # null when nobody runs it
var edits: bool = false
var place: Array = [] # the chosen one

var _rows: Array = [] # [top, height, rung]
var _hits: Array = [] # [rect, place, name to draw from here]
var _font: Font = null


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func show_program(p: PlcText, c: PlcCore = null) -> void:
	prog = p
	core = c
	_rows.clear()
	var y: float = 8.0
	var wide: float = 0.0
	for r: Dictionary in prog.rungs:
		var s: Vector2 = Vector2.ZERO
		for e: Dictionary in _parts(r):
			s = Vector2(maxf(s.x, _size(e).x), s.y + _size(e).y)
		var h: float = maxf(s.y, 1.0) * CELL.y + 26.0
		_rows.append([y, h, r])
		y += h
		wide = maxf(wide, s.x)
	custom_minimum_size = Vector2((wide + 1.7) * CELL.x + EDGE * 2.0, y + 10.0)
	queue_redraw()


## What decides over a rung: its condition, and the one that sets it back.
static func _parts(r: Dictionary) -> Array:
	return _keys(r).map(func(k: String) -> Dictionary: return r[k])


static func _keys(r: Dictionary) -> Array:
	return ["if", "of", "reset"].filter(func(k: String) -> bool: return r.get(k) is Dictionary and not (r[k] as Dictionary).is_empty() and (k != "of" or r["k"] == "coil"))


## Cells it takes: side by side for "and", below each other for "or".
static func _size(e: Dictionary) -> Vector2:
	match int(e.get("op", -1)):
		PlcText.AND:
			return Vector2(_size(e["a"]).x + _size(e["b"]).x, maxf(_size(e["a"]).y, _size(e["b"]).y))
		PlcText.OR:
			return Vector2(maxf(_size(e["a"]).x, _size(e["b"]).x), _size(e["a"]).y + _size(e["b"]).y)
	return Vector2(1.0, 1.0)


## What a branch of the tree is worth now.
func worth(e: Dictionary) -> int:
	if core == null or e.is_empty():
		return 0
	var op: int = e.get("op", -1)
	if op == PlcText.LOAD:
		return core.vals[e["x"]] if int(e["x"]) < core.vals.size() else 0
	if op == PlcText.PUSH:
		return e["x"]
	var a: int = worth(e.get("a", {}))
	var b: int = worth(e.get("b", {}))
	match op:
		PlcText.AND:
			return int(a != 0 and b != 0)
		PlcText.OR:
			return int(a != 0 or b != 0)
		PlcText.NOT:
			return int(a == 0)
		PlcText.RISE, PlcText.FALL:
			return 0 # true for a single round: too short to see
		PlcText.LT:
			return int(a < b)
		PlcText.LE:
			return int(a <= b)
		PlcText.GT:
			return int(a > b)
		PlcText.GE:
			return int(a >= b)
		PlcText.EQ:
			return int(a == b)
		PlcText.NE:
			return int(a != b)
		PlcText.ADD:
			return a + b
		PlcText.SUB:
			return a - b
		PlcText.MUL:
			return a * b
		PlcText.DIV:
			return a / b if b != 0 else 0
		PlcText.MOD:
			return a % b if b != 0 else 0
		PlcText.MIN:
			return mini(a, b)
		PlcText.MAX:
			return maxi(a, b)
		PlcText.NEG:
			return -a
		PlcText.ABS:
			return absi(a)
	return 0


func _draw() -> void:
	_hits.clear()
	if prog == null:
		return
	_font = get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.055, 0.055, 0.86))
	var right: float = maxf(size.x, custom_minimum_size.x) - EDGE
	draw_line(Vector2(EDGE, 0.0), Vector2(EDGE, size.y), UiKit.DIM, 3.0)
	draw_line(Vector2(right, 0.0), Vector2(right, size.y), UiKit.DIM, 3.0)
	for row: Array in _rows:
		var r: Dictionary = row[2]
		_word(Vector2(EDGE + 6.0, float(row[0]) + 13.0), "%d  %s" % [r["line"], _what(r)], 220.0, UiKit.DIM, 11)
		var y: float = float(row[0]) + 18.0
		var coil: float = right - CELL.x * 1.35
		for k: String in _keys(r):
			var e: Dictionary = r[k]
			var s: Vector2 = _size(e) * CELL
			var mid: float = y + CELL.y * 0.5
			_branch(e, Vector2(EDGE, y), [r["line"], k, []])
			draw_line(Vector2(EDGE + s.x, mid), Vector2(coil, mid), ON if worth(e) != 0 else OFF, 2.0)
			y += s.y
		_coil(r, Vector2(coil, float(row[0]) + 18.0 + CELL.y * 0.5), right)


## Draws a branch with its left end at the rail or the branch before it.
func _branch(e: Dictionary, at: Vector2, here: Array) -> void:
	var op: int = e.get("op", -1)
	_mark(Rect2(at, _size(e) * CELL), here, op in [PlcText.AND, PlcText.OR])
	if op == PlcText.AND:
		_branch(e["a"], at, down(here, "a"))
		_branch(e["b"], at + Vector2(_size(e["a"]).x * CELL.x, 0.0), down(here, "b"))
		return
	var lit: Color = ON if worth(e) != 0 else OFF
	if op == PlcText.OR:
		var wide: float = _size(e).x * CELL.x
		var low: float = _size(e["a"]).y * CELL.y
		for x: Array in [[e["a"], 0.0, "a"], [e["b"], low, "b"]]:
			_branch(x[0], at + Vector2(0.0, x[1]), down(here, x[2]))
			var y: float = at.y + float(x[1]) + CELL.y * 0.5
			draw_line(Vector2(at.x + _size(x[0]).x * CELL.x, y), Vector2(at.x + wide, y), ON if worth(x[0]) != 0 else OFF, 2.0)
		for x: float in [at.x, at.x + wide]:
			draw_line(Vector2(x, at.y + CELL.y * 0.5), Vector2(x, at.y + low + CELL.y * 0.5), lit, 2.0)
		return
	var mid: Vector2 = at + CELL * Vector2(0.5, 0.5)
	var not_: bool = op == PlcText.NOT and int(e["a"].get("op", -1)) == PlcText.LOAD
	if op == PlcText.LOAD or not_:
		draw_line(Vector2(at.x, mid.y), Vector2(mid.x - 7.0, mid.y), lit, 2.0)
		draw_line(Vector2(mid.x + 7.0, mid.y), Vector2(at.x + CELL.x, mid.y), lit, 2.0)
		for x: float in [-7.0, 7.0]:
			draw_line(mid + Vector2(x, -10.0), mid + Vector2(x, 10.0), lit, 2.0)
		if not_:
			draw_line(mid + Vector2(-10.0, 10.0), mid + Vector2(10.0, -10.0), lit, 2.0)
		_word(Vector2(at.x + 4.0, mid.y - 13.0), PlcText.word(e["a"] if not_ else e), CELL.x - 8.0, UiKit.TEXT, 12)
		return
	draw_line(Vector2(at.x, mid.y), Vector2(at.x + 6.0, mid.y), lit, 2.0)
	draw_line(Vector2(at.x + CELL.x - 6.0, mid.y), Vector2(at.x + CELL.x, mid.y), lit, 2.0)
	draw_rect(Rect2(at + Vector2(6.0, 10.0), CELL - Vector2(12.0, 20.0)), lit, false, 1.5)
	_word(Vector2(at.x + 9.0, mid.y + 4.0), PlcText.word(e), CELL.x - 18.0, UiKit.TEXT, 11)


static func down(here: Array, side: String) -> Array:
	return [here[0], here[1], here[2] + [side]]


## Remembers where a place is drawn, and shows the chosen one.
func _mark(at: Rect2, here: Array, group: bool = false, name: String = "") -> void:
	if not edits:
		return
	if not group:
		_hits.append([at, here, name])
	if here == place:
		draw_rect(at.grow(-2.0), Color(UiKit.ACCENT, 0.16))
		draw_rect(at.grow(-2.0), UiKit.ACCENT, false, 1.5)


func _coil(r: Dictionary, at: Vector2, right: float) -> void:
	var name: String = r["name"]
	_mark(Rect2(at.x, at.y - CELL.y * 0.5, right - at.x, CELL.y), [r["line"], "", []], false, name)
	var v: int = core.get_(name) if core != null and prog.tags.has(name) else 0
	var lit: Color = ON if v != 0 else OFF
	var mid: Vector2 = Vector2((at.x + right) * 0.5, at.y)
	draw_line(at, Vector2(mid.x - 12.0, at.y), lit, 2.0)
	draw_line(Vector2(mid.x + 12.0, at.y), Vector2(right, at.y), lit, 2.0)
	if r["k"] in ["coil", "set", "reset"]:
		draw_arc(mid, 12.0, 0.0, TAU, 24, lit, 2.0)
		if r["k"] != "coil":
			_word(mid + Vector2(-4.0, 5.0), "S" if r["k"] == "set" else "R", 14.0, UiKit.TEXT, 13)
	else:
		draw_rect(Rect2(mid - Vector2(12.0, 12.0), Vector2(24.0, 24.0)), lit, false, 2.0)
	_word(Vector2(at.x + 2.0, at.y - 16.0), name, right - at.x - 4.0, UiKit.ACCENT, 12)
	if core != null and prog.tags.has(name) and (prog.tags[name]["t"] == "n" or prog.tags.has(name + ".time")):
		_word(Vector2(at.x + 2.0, at.y + 26.0), str(core.get_(name + ".time") if prog.tags.has(name + ".time") else v), right - at.x - 4.0, UiKit.TEXT, 12)


static func _what(r: Dictionary) -> String:
	match String(r["k"]):
		"move":
			return "%s = %s" % [r["name"], PlcText.word(r["of"])]
		"on", "off", "pulse":
			return "%s %s %.1f s" % [{"on": "late on", "off": "late off", "pulse": "pulse"}[r["k"]], r["name"], (worth_of(r.get("long", {})) if r.get("long") is Dictionary else int(r.get("long", 0))) / 10.0]
		"put":
			return "%s[%s] = %s" % [r["name"], PlcText.word(r["at"]), PlcText.word(r["of"])]
		"add", "shift":
			return "%s %s %s" % [r["k"], r["name"], PlcText.word(r["of"])]
		"drop", "clear":
			return "%s %s%s" % [r["k"], r["name"], " " + PlcText.word(r["at"]) if r.get("at") is Dictionary and not (r["at"] as Dictionary).is_empty() else ""]
		"up", "down":
			return "counts %s" % r["k"]
		"alarm":
			return "alarm"
		"sequence":
			return "sequence of steps"
	return ""


static func worth_of(e: Dictionary) -> int:
	return int(e.get("x", 0)) if int(e.get("op", -1)) == PlcText.PUSH else 0


func _word(at: Vector2, text: String, wide: float, color: Color, px: int) -> void:
	draw_string(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, wide, px, color, TextServer.JUSTIFICATION_NONE)


func _hit(at: Vector2) -> Array:
	for i in range(_hits.size() - 1, -1, -1):
		if (_hits[i][0] as Rect2).has_point(at):
			return _hits[i]
	return []


func _get_drag_data(at: Vector2) -> Variant:
	var h: Array = _hit(at)
	if h.is_empty() or h[2] == "":
		return null
	set_drag_preview(UiKit.label(h[2], 14, UiKit.ACCENT))
	return {"name": h[2]}


func _can_drop_data(at: Vector2, data: Variant) -> bool:
	var h: Array = _hit(at)
	return data is Dictionary and data.has("name") and not h.is_empty() and h[1][1] != ""


func _drop_data(at: Vector2, data: Variant) -> void:
	dropped.emit(_hit(at)[1], data["name"])


func _gui_input(e: InputEvent) -> void:
	if edits and e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			var h: Array = _hit(e.position)
			place = h[1] if not h.is_empty() else []
			chosen.emit(place)
			queue_redraw()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for row: Array in _rows:
			if e.position.y >= float(row[0]) and e.position.y < float(row[0]) + float(row[1]):
				picked.emit(int(row[2]["line"]))
