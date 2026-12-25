class_name RungPanel
extends VBoxContainer
## Building a program with the mouse, as a ladder or as blocks. Everything it does changes the text of the program by
## RungEdit; the text is what is loaded, kept and tried.

signal changed(text: String)

const KINDS: Array = [["coil", "Coil"], ["set", "Set"], ["reset", "Reset"], ["on", "Timer: late on"], ["off", "Timer: late off"], ["pulse", "Timer: pulse"], ["up", "Counter up"], ["down", "Counter down"], ["move", "Number"], ["alarm", "Alarm"]]
const NEW_KINDS: Array = [["bit", "Mark (yes or no)"], ["num", "Number"], ["in", "Input"], ["out", "Output"], ["in analog", "Input, analog"], ["out analog", "Output, analog"], ["key", "Key on the panel"], ["switch", "Switch on the panel"], ["set", "Set point"], ["node", "Device on the data cable"]]

var view: LadderView = null

var _text: String = ""
var _core: PlcCore = null
var _was: Array = [] # texts before, for "Back"
var _make: HFlowContainer = HFlowContainer.new()
var _tools: HFlowContainer = HFlowContainer.new()
var _names: HFlowContainer = HFlowContainer.new()
var _scroll: ScrollContainer = ScrollContainer.new()
var _said: Label = UiKit.label("", 13, UiKit.WARN)
var _kind: String = "coil"
var _new: String = "bit"


func _init() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	for c: Control in [_make, _names, _scroll, _tools, _said]:
		add_child(c)
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.custom_minimum_size.y = 160.0
	_said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_said.custom_minimum_size.y = 20.0


func show_text(text: String, core: PlcCore, blocks: bool) -> void:
	_text = text
	_core = core
	if view == null or (view is BlocksView) != blocks:
		if view != null:
			_scroll.remove_child(view)
			view.queue_free()
		view = BlocksView.new() if blocks else LadderView.new()
		view.edits = true
		view.chosen.connect(func(_p: Array) -> void: _choose())
		view.dropped.connect(_drop)
		_scroll.add_child(view)
	_draw_all()


func _prog() -> PlcText:
	return PlcText.read(_text)


func _draw_all() -> void:
	var p: PlcText = _prog()
	var drawn: bool = not StText.is_it(_text)
	view.edits = drawn
	view.show_program(p, _core)
	_said.text = "" if p.good() else "Line %d: %s" % p.faults[0]
	InventoryPanel.clear(_names)
	InventoryPanel.clear(_make)
	if not drawn:
		InventoryPanel.clear(_tools)
		_tools.add_child(UiKit.label("Structured text: this picture shows what it does, it is changed in the text.", 13, UiKit.DIM))
		return
	_fill_make(p)
	for n: String in p.tags:
		if p.tags[n]["k"] in ["node", "own", "list"] or n.contains(".") and not p.tags[n]["k"] in ["far", "part"]:
			continue
		var b: Button = InventoryPanel.small_button(n, func() -> void: _drop(view.place, n))
		b.tooltip_text = "Draw it onto a place, or choose a place and click"
		b.set_drag_forwarding(func(_at: Vector2) -> Variant:
			b.set_drag_preview(UiKit.label(n, 14, UiKit.ACCENT))
			return {"name": n}, Callable(), Callable())
		b.add_theme_font_size_override("font_size", 11)
		_names.add_child(b)
	_choose()


func apply(text: String) -> void:
	if text == _text:
		return
	_was.append(_text)
	if _was.size() > 50:
		_was.pop_front()
	_text = text
	_core = null
	_draw_all()
	changed.emit(_text)


func back() -> void:
	if not _was.is_empty():
		var t: String = _was.pop_back()
		_text = t
		_draw_all()
		changed.emit(_text)


# ---------------------------------------------------------------- new things

func _fill_make(p: PlcText) -> void:
	_make.add_child(UiKit.label("New rung", 13, UiKit.ACCENT))
	_pick(_make, KINDS, _kind, func(k: String) -> void:
		_kind = k
		_draw_all())
	var name: Callable
	if _kind in ["on", "off", "pulse", "up", "down", "alarm"]:
		var e: LineEdit = _line("NAME", 90.0)
		name = func() -> String: return e.text.strip_edges()
		_make.add_child(e)
	else:
		var o: OptionButton = _pick(_make, Array(RungEdit.free_ends(p, _kind)).map(func(n: String) -> Array: return [n, n]), "", func(_k: String) -> void: pass )
		name = func() -> String: return "" if o.item_count == 0 else o.get_item_text(maxi(o.selected, 0))
	_make.add_child(InventoryPanel.small_button("Put it in", func() -> void: new_rung(_kind, name.call())))
	_make.add_child(VSeparator.new())
	_make.add_child(UiKit.label("New name", 13, UiKit.ACCENT))
	_pick(_make, NEW_KINDS, _new, func(k: String) -> void:
		_new = k
		_draw_all())
	var called: LineEdit = _line("NAME", 90.0)
	_make.add_child(called)
	var place: LineEdit = _line({"in": "1.1", "out": "2.1", "in analog": "1.1", "out analog": "2.1", "set": "0..1000", "node": "5"}.get(_new, ""), 70.0)
	place.visible = place.placeholder_text != ""
	place.tooltip_text = "Place of the module in the row and its channel" if _new.begins_with("in") or _new.begins_with("out") else "From and to" if _new == "set" else "Its address"
	_make.add_child(place)
	_make.add_child(InventoryPanel.small_button("Make it known", func() -> void: new_name(_new, called.text.strip_edges(), place.text.strip_edges() if place.text != "" else place.placeholder_text)))
	if not _was.is_empty():
		_make.add_child(InventoryPanel.small_button("Back", back))


func new_rung(kind: String, name: String) -> void:
	if name == "":
		_said.text = "Every name of this kind has its rung already: make a new name first" if not kind in ["on", "off", "pulse", "up", "down", "alarm"] else "It needs a name"
		return
	var f: Array = RungEdit.fresh(_text, kind, name)
	var bad: Array = PlcText.read(f[0]).faults.filter(func(x: Array) -> bool: return x[0] == f[1] and not String(x[1]).contains("still open"))
	if not bad.is_empty():
		_said.text = bad[0][1]
		return
	view.place = [f[1], "of" if kind in ["coil", "move"] else "if", []]
	apply(f[0])


func new_name(kind: String, name: String, place: String) -> void:
	var words: PackedStringArray = kind.split(" ")
	var row: String = "%s %s%s%s" % [words[0], name, " " + place if place != "" else "", " " + words[1] if words.size() > 1 else ""]
	if kind in ["key", "switch", "set"]:
		row += " \"%s\"" % name.capitalize()
	var d: Array = RungEdit.declare(_text, row)
	if d[1] != "":
		_said.text = d[1]
		return
	view.place = []
	apply(d[0])


# ---------------------------------------------------------------- the chosen place

func _choose() -> void:
	InventoryPanel.clear(_tools)
	var at: Array = view.place
	var p: PlcText = _prog()
	var r: Dictionary = {} if at.is_empty() else RungEdit.rung_at(p, at[0])
	if r.is_empty():
		_tools.add_child(UiKit.label("Click a contact, a block or the end of a rung to change it." if at.is_empty() else "Lines like this one are changed in the text.", 13, UiKit.DIM))
		return
	if at[1] == "":
		_end(p, r)
		return
	var e: Dictionary = RungEdit.at(r, at[1], at[2])
	if e.is_empty():
		view.place = []
		return
	var typed: LineEdit = _line("", 150.0)
	typed.text = "" if e.get("w", "") == "?" else RungEdit.words(e)
	typed.placeholder_text = "a name or a condition"
	typed.text_submitted.connect(type_in)
	_tools.add_child(typed)
	_tools.add_child(InventoryPanel.small_button("Take it", func() -> void: type_in(typed.text)))
	var yes: bool = e["t"] != "n"
	if yes:
		_button("In line", func() -> void: grow(false))
		_button("Branch", func() -> void: grow(true))
		_button("Not", func() -> void: apply(RungEdit.turn(_text, at)))
		_button("Rises", func() -> void: _wrap({"op": PlcText.RISE, "t": "b"}))
	if int(e["op"]) in RungEdit.COMPARES or int(e["op"]) in [PlcText.ADD, PlcText.SUB, PlcText.MUL, PlcText.DIV, PlcText.MOD]:
		var list: Array = RungEdit.COMPARES if yes else [PlcText.ADD, PlcText.SUB, PlcText.MUL, PlcText.DIV, PlcText.MOD]
		_pick(_tools, list.map(func(op: int) -> Array: return [str(op), RungEdit.SIGN[op]]), str(e["op"]), func(op: String) -> void:
			var x: Dictionary = e.duplicate()
			x["op"] = op.to_int()
			apply(RungEdit.swap(_text, at, x)))
	elif not yes:
		for op: int in [PlcText.ADD, PlcText.SUB, PlcText.MUL, PlcText.DIV]:
			_button(RungEdit.SIGN[op], func() -> void: apply(RungEdit.swap(_text, at, RungEdit.join(op, e, RungEdit.leaf("1")))))
	if not (at[2] as Array).is_empty():
		_button("What it is part of", func() -> void:
			view.place = [at[0], at[1], (at[2] as Array).slice(0, -1)]
			view.queue_redraw()
			_choose())
	_button("Take out", func() -> void:
		view.place = []
		apply(RungEdit.swap(_text, at, {})))


func _end(p: PlcText, r: Dictionary) -> void:
	var line: int = r["line"]
	_pick(_tools, KINDS.filter(func(k: Array) -> bool: return k[0] == r["k"] or k[0] in ["coil", "set", "reset"] and r["k"] in ["coil", "set", "reset"] or k[0] in ["on", "off", "pulse"] and r["k"] in ["on", "off", "pulse"] or k[0] in ["up", "down"] and r["k"] in ["up", "down"]), r["k"],
		func(k: String) -> void: apply(RungEdit.change(_text, line, k, r["name"])))
	if r["k"] in ["coil", "set", "reset", "move"]:
		var list: Array = Array(RungEdit.free_ends(p, r["k"]))
		if not list.has(r["name"]):
			list.push_front(r["name"])
		_pick(_tools, list.map(func(n: String) -> Array: return [n, n]), r["name"], func(n: String) -> void: apply(RungEdit.change(_text, line, r["k"], n)))
	for k: Array in [["long", "Time"], ["most", "Up to"]]:
		if r["k"] in (["on", "off", "pulse"] if k[0] == "long" else ["up", "down"]):
			_tools.add_child(UiKit.label(k[1], 13, UiKit.DIM))
			var e: LineEdit = _line("", 70.0)
			e.text = RungEdit.words(r[k[0]])
			e.text_submitted.connect(func(t: String) -> void:
				view.place = [line, k[0], []]
				type_in(t))
			_tools.add_child(e)
	if r["k"] in ["up", "down"] and (r["reset"] as Dictionary).is_empty():
		_button("Give it a reset", func() -> void:
			view.place = [line, "reset", []]
			apply(RungEdit.swap(_text, [line, "reset", []], RungEdit.HOLE)))
	for x: Array in [["Up", -1], ["Down", 1]]:
		_button(x[0], func() -> void:
			var m: Array = RungEdit.move(_text, line, x[1])
			view.place = [m[1], "", []]
			apply(m[0]))
	_button("Take the rung out", func() -> void:
		view.place = []
		apply(RungEdit.remove(_text, line)))


func type_in(typed: String) -> void:
	var t: Array = RungEdit.type_in(_text, view.place, typed)
	if t[1] != "":
		_said.text = t[1]
		return
	apply(t[0])


func grow(branch: bool) -> void:
	var at: Array = view.place
	view.place = [at[0], at[1], at[2] + ["b"]]
	apply(RungEdit.add(_text, at, branch))


func _wrap(round_: Dictionary) -> void:
	var e: Dictionary = RungEdit.at(RungEdit.rung_at(_prog(), view.place[0]), view.place[1], view.place[2])
	apply(RungEdit.swap(_text, view.place, round_.merged({"a": e})))


## A name put onto a place. A number where a yes or no belongs becomes a comparison.
func _drop(at: Array, name: String) -> void:
	if at.is_empty() or at[1] == "":
		_said.text = "Choose the place first, or draw the name onto it"
		return
	view.place = at
	var e: Dictionary = RungEdit.at(RungEdit.rung_at(_prog(), at[0]), at[1], at[2])
	var number: bool = _prog().tags.get(name, {}).get("t", "b") == "n"
	var wants: String = _wants(at)
	if wants == "b" and number:
		apply(RungEdit.swap(_text, at, RungEdit.join(PlcText.GT, RungEdit.leaf(name), RungEdit.leaf("0"))))
	elif not e.is_empty():
		type_in(name)


## What belongs at a place: "b" or "n".
func _wants(at: Array) -> String:
	var r: Dictionary = RungEdit.rung_at(_prog(), at[0])
	if (at[2] as Array).is_empty():
		return "n" if at[1] in ["long", "most"] or at[1] == "of" and r["k"] == "move" else "b"
	var up: int = RungEdit.at(r, at[1], (at[2] as Array).slice(0, -1)).get("op", -1)
	return "b" if up in [PlcText.AND, PlcText.OR, PlcText.NOT, PlcText.RISE, PlcText.FALL] else "n"


# ---------------------------------------------------------------- pieces

func _button(text: String, does: Callable) -> void:
	_tools.add_child(InventoryPanel.small_button(text, does))


static func _line(hint: String, wide: float) -> LineEdit:
	var e: LineEdit = LineEdit.new()
	e.placeholder_text = hint
	e.custom_minimum_size = Vector2(wide, 0.0)
	return e


static func _pick(into: Control, list: Array, now: String, does: Callable) -> OptionButton:
	var o: OptionButton = OptionButton.new()
	o.focus_mode = Control.FOCUS_NONE
	for x: Array in list:
		o.add_item(x[1])
		o.set_item_metadata(o.item_count - 1, x[0])
		if x[0] == now:
			o.select(o.item_count - 1)
	o.item_selected.connect(func(i: int) -> void: does.call(o.get_item_metadata(i)))
	into.add_child(o)
	return o
