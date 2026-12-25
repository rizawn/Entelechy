class_name ScreenBoard
extends Control
## The glass of an operator screen: what stands on it stands at its place, 12 columns wide and 10 rows high. While it is
## arranged, things are drawn about and their lower right corner is pulled.

signal moved(line: int, at: Rect2i)
signal chosen(line: int)

const ROW: float = 46.0

var editing: bool = false
var line: int = -1 # the chosen one

var _all: Array = [] # [Control, Rect2i, line]
var _drag: Array = [] # [place in _all, pull the corner?, from, Rect2i]


func _init() -> void:
	custom_minimum_size = Vector2(420.0, ScreenEdit.HIGH * ROW)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resized.connect(_lay)


func clear() -> void:
	_all.clear()
	_drag = []
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()


func put(c: Control, at: Rect2i, of_line: int) -> void:
	add_child(c)
	c.clip_contents = true
	if editing:
		_deaf(c)
	_all.append([c, at, of_line])
	_lay()


static func _deaf(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for n: Node in c.get_children():
		if n is Control:
			_deaf(n)


func _box(at: Rect2i) -> Rect2:
	var one: Vector2 = Vector2(size.x / ScreenEdit.WIDE, ROW)
	return Rect2(Vector2(at.position - Vector2i.ONE) * one, Vector2(at.size) * one).grow(-3.0)


func _lay() -> void:
	for x: Array in _all:
		var r: Rect2 = _box(x[1])
		(x[0] as Control).position = r.position
		(x[0] as Control).size = r.size
	queue_redraw()


func _draw() -> void:
	if not editing:
		return
	for i in ScreenEdit.WIDE + 1:
		draw_line(Vector2(size.x * i / ScreenEdit.WIDE, 0.0), Vector2(size.x * i / ScreenEdit.WIDE, ScreenEdit.HIGH * ROW), Color(UiKit.DIM, 0.18))
	for i in ScreenEdit.HIGH + 1:
		draw_line(Vector2(0.0, i * ROW), Vector2(size.x, i * ROW), Color(UiKit.DIM, 0.18))
	for i in _all.size():
		var r: Rect2 = _box(_all[i][1])
		draw_rect(r, UiKit.ACCENT if _all[i][2] == line else Color(UiKit.DIM, 0.6), false, 1.5)
		draw_rect(Rect2(r.end - Vector2(9.0, 9.0), Vector2(9.0, 9.0)), UiKit.ACCENT if _all[i][2] == line else UiKit.DIM)


func _gui_input(e: InputEvent) -> void:
	if not editing:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			line = -1
			for i in range(_all.size() - 1, -1, -1):
				var r: Rect2 = _box(_all[i][1])
				if r.has_point(e.position):
					line = _all[i][2]
					_drag = [i, Rect2(r.end - Vector2(14.0, 14.0), Vector2(16.0, 16.0)).has_point(e.position), e.position, _all[i][1]]
					break
			queue_redraw()
			chosen.emit(line)
		elif not _drag.is_empty():
			var d: Array = _drag
			_drag = []
			if _all[d[0]][1] != d[3]:
				moved.emit(_all[d[0]][2], _all[d[0]][1])
	elif e is InputEventMouseMotion and not _drag.is_empty():
		var by: Vector2i = Vector2i(((e.position - (_drag[2] as Vector2)) / Vector2(size.x / ScreenEdit.WIDE, ROW)).round())
		var was: Rect2i = _drag[3]
		_all[_drag[0]][1] = ScreenEdit.held(Rect2i(was.position, (was.size + by).max(Vector2i.ONE).min(Vector2i(ScreenEdit.WIDE + 1, ScreenEdit.HIGH + 1) - was.position)) if _drag[1] else Rect2i(was.position + by, was.size))
		_lay()
