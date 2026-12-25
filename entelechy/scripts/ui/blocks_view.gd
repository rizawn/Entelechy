class_name BlocksView
extends LadderView
## The same rungs drawn as blocks: names come in from the left, each sign is a block with a pin for each thing it takes,
## timers, counters and marks stand at the right end. A name can be drawn from the end of one rung to a pin of another:
## that is the wire between them.

const BOX: Vector2 = Vector2(92.0, 24.0) # a pin is so high
const GAP: float = 34.0
const NAMED: Dictionary = {PlcText.AND: "AND", PlcText.OR: "OR", PlcText.NOT: "NOT", PlcText.RISE: "RISES", PlcText.FALL: "FALLS", PlcText.LT: "<", PlcText.LE: "<=", PlcText.GT: ">", PlcText.GE: ">=", PlcText.EQ: "=", PlcText.NE: "is not",
	PlcText.ADD: "+", PlcText.SUB: "-", PlcText.MUL: "x", PlcText.DIV: "/", PlcText.MOD: "MOD", PlcText.MIN: "MIN", PlcText.MAX: "MAX", PlcText.ABS: "ABS", PlcText.NEG: "NEG"}
const LAST: Dictionary = {"coil": "", "move": "TAKES", "set": "SET", "reset": "RESET", "on": "LATE ON", "off": "LATE OFF", "pulse": "PULSE", "up": "COUNT UP", "down": "COUNT DOWN", "alarm": "ALARM"}
const PIN: Dictionary = {"if": "if", "of": "", "reset": "reset", "long": "time", "most": "to"}


func show_program(p: PlcText, c: PlcCore = null) -> void:
	prog = p
	core = c
	_rows.clear()
	var y: float = 8.0
	var wide: float = 0.0
	for r: Dictionary in prog.rungs:
		var pins: int = 0
		var deep: int = 0
		for k: String in RungEdit.parts(r):
			pins += _pins(r[k])
			deep = maxi(deep, _deep(r[k]))
		var h: float = maxf(pins, 1.0) * BOX.y + 34.0
		_rows.append([y, h, r])
		y += h
		wide = maxf(wide, (deep + 2) * (BOX.x + GAP))
	custom_minimum_size = Vector2(wide + EDGE * 2.0, y + 10.0)
	queue_redraw()


## A chain of the same sign is one block with many pins.
static func _into(e: Dictionary, here: Array) -> Array:
	if not NAMED.has(int(e.get("op", -1))):
		return []
	var out: Array = [[e["a"], down(here, "a")]]
	while int(e["op"]) in [PlcText.AND, PlcText.OR, PlcText.ADD, PlcText.MUL] and int((out[0][0] as Dictionary).get("op", -1)) == int(e["op"]):
		var first: Array = out.pop_front()
		out.push_front([first[0]["b"], down(first[1], "b")])
		out.push_front([first[0]["a"], down(first[1], "a")])
	if e.has("b"):
		out.append([e["b"], down(here, "b")])
	return out


static func _pins(e: Dictionary) -> int:
	var n: int = 0
	for x: Array in _into(e, [0, "", []]):
		n += _pins(x[0])
	return maxi(n, 1)


static func _deep(e: Dictionary) -> int:
	var n: int = 0
	for x: Array in _into(e, [0, "", []]):
		n = maxi(n, _deep(x[0]) + 1)
	return n


func _draw() -> void:
	_hits.clear()
	if prog == null:
		return
	_font = get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.055, 0.055, 0.86))
	var right: float = maxf(size.x, custom_minimum_size.x) - EDGE
	for row: Array in _rows:
		var r: Dictionary = row[2]
		var top: float = row[0]
		_word(Vector2(EDGE, top + 13.0), "%d  %s" % [r["line"], _what(r)], 260.0, UiKit.DIM, 11)
		draw_line(Vector2(EDGE, top + float(row[1]) - 4.0), Vector2(right, top + float(row[1]) - 4.0), Color(UiKit.DIM, 0.25), 1.0)
		var keys: Array = RungEdit.parts(r)
		var pins: int = 0
		for k: String in keys:
			pins += _pins(r[k])
		var last: Rect2 = Rect2(right - BOX.x - 20.0, top + 20.0, BOX.x + 20.0, maxf(pins, 1.0) * BOX.y)
		var name: String = r["name"]
		var lit: Color = ON if core != null and prog.tags.has(name) and core.get_(name) != 0 else OFF
		_block(last, "", lit)
		_mark(last, [r["line"], "", []], false, name)
		_word(last.position + Vector2(26.0 if keys.size() > 1 else 6.0, last.size.y * 0.5 + (-1.0 if LAST.get(r["k"], "") != "" else 4.0)), name, last.size.x - 30.0, UiKit.ACCENT, 12)
		if LAST.get(r["k"], "") != "":
			_word(last.position + Vector2(26.0 if keys.size() > 1 else 6.0, last.size.y * 0.5 + 11.0), LAST[r["k"]], last.size.x - 30.0, UiKit.DIM, 10)
		var y: float = last.position.y
		for k: String in keys:
			var high: float = _pins(r[k]) * BOX.y
			if keys.size() > 1:
				_word(Vector2(last.position.x + 3.0, y + high * 0.5 + 3.0), PIN[k], 24.0, UiKit.DIM, 9)
			_node(r[k], [r["line"], k, []], Vector2(last.position.x, y + high * 0.5), Rect2(0.0, y, 0.0, high))
			y += high


## A block with what leads into it, left of the pin it ends in.
func _node(e: Dictionary, here: Array, pin: Vector2, lane: Rect2) -> void:
	var into: Array = _into(e, here)
	var lit: Color = ON if e.get("t") == "b" and worth(e) != 0 else OFF
	var box: Rect2 = Rect2(pin.x - GAP - BOX.x, lane.position.y + 2.0, BOX.x, lane.size.y - 4.0)
	if into.is_empty():
		box = Rect2(box.position.x, pin.y - BOX.y * 0.5 + 2.0, BOX.x, BOX.y - 4.0)
	draw_line(Vector2(box.end.x, pin.y), pin, lit, 2.0)
	var gap: bool = e.get("w", "") == "?"
	_block(box, NAMED[int(e["op"])] if not into.is_empty() else "", UiKit.BAD if gap else lit)
	_mark(box, here, false, e["w"] if into.is_empty() and prog.tags.has(e.get("w", "")) else "")
	if into.is_empty():
		_word(box.position + Vector2(5.0, 14.0), "open" if gap else PlcText.word(e), box.size.x - 8.0, UiKit.BAD if gap else UiKit.TEXT, 11)
		return
	var y: float = lane.position.y
	for x: Array in into:
		var high: float = _pins(x[0]) * BOX.y
		_node(x[0], x[1], Vector2(box.position.x, y + high * 0.5), Rect2(0.0, y, 0.0, high))
		y += high


func _block(at: Rect2, says: String, edge: Color) -> void:
	draw_rect(at, Color(0.10, 0.11, 0.11, 0.85))
	draw_rect(at, edge, false, 1.5)
	if says != "":
		_word(at.position + Vector2(at.size.x * 0.5 - _font.get_string_size(says, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x * 0.5, at.size.y * 0.5 + 5.0), says, at.size.x, UiKit.TEXT, 13)
