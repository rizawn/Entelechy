class_name SheetPage
extends HBoxContainer
## Drawing a circuit. On the left everything that can stand on a sheet, on the right what is chosen and what the rules
## say. A drawing costs nothing: parts are used up when something is built of it.

signal worked(sound: String)
signal opened(kind: String) # a module that is to be looked at

var session: GameSession = null
var edit: SheetEdit = SheetEdit.new()
var canvas: SheetCanvas = SheetCanvas.new()
var id: String = ""
var note: String = ""

var _find: LineEdit = LineEdit.new()
var _palette: VBoxContainer = VBoxContainer.new()
var _side: VBoxContainer = VBoxContainer.new()
var _word: LineEdit = LineEdit.new() # name of a net or port
var _title: LineEdit = LineEdit.new()
var _pan: bool = false
var _drag: Vector2i = Vector2i.MAX # where the chosen ones were taken
var _moved: bool = false
var _box: bool = false
var _port_dir: String = "" # in the hand


func _init(s: GameSession) -> void:
	session = s
	add_theme_constant_override("separation", 6)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left: PanelContainer = PanelContainer.new()
	left.custom_minimum_size.x = 214.0
	add_child(left)
	var a: VBoxContainer = VBoxContainer.new()
	left.add_child(a)
	_find.placeholder_text = "Find a part"
	_find.text_changed.connect(func(_t: String) -> void: fill())
	_find.text_submitted.connect(func(_t: String) -> void: _find.release_focus())
	a.add_child(_find)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	a.add_child(scroll)
	_palette.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_palette)
	a.add_child(BenchView._wrapped(UiKit.label("Click a pin, then another: a line. R turns, X takes off, + and - hang a pin on the supply, N shows names, F fits. Ctrl with C, V, D, Z, Y.", 11, UiKit.DIM)))
	canvas.gui_input.connect(_on_canvas)
	add_child(canvas)
	var right: PanelContainer = PanelContainer.new()
	right.custom_minimum_size.x = 286.0
	add_child(right)
	var sc: ScrollContainer = ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(sc)
	_side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_side)
	_title.max_length = 32
	_title.text_submitted.connect(func(t: String) -> void:
		Designs.rename(session, id, t)
		_title.release_focus()
		refresh())
	_word.max_length = Sheet.NAME_MAX
	_word.text_submitted.connect(_named)


func d() -> Dictionary:
	return session.designs.get(id, {})


func has_sheet() -> bool:
	return d().get("kind", "") == "sheet"


## What a part is set to, in a word.
static func value_text(p: Dictionary) -> String:
	var kind: String = p["k"]
	if Sheet.is_module(kind):
		return (", ".join((p.get("v", {}) as Dictionary).keys().map(func(k: String) -> String: return "%s %s" % [k, BlueprintBook.setting(kind.substr(2), k, p["v"][k])])) if Modules.official(kind.substr(2)) else "revision %d" % int(p.get("rev", 0)))
	if Sheet.GATES.has(kind):
		return ""
	if kind == "dip_switch":
		return "".join(range(4).map(func(k: int) -> String: return str(int(p.get("bits", 0)) >> k & 1)))
	return ElParts.label(kind, int(p.get("set", 0)))


func open(design: String) -> void:
	id = design
	if not has_sheet():
		var own: Array = session.designs.keys().filter(func(x: String) -> bool: return session.designs[x]["kind"] == "sheet")
		id = own[-1] if not own.is_empty() else ""
	drop()
	if has_sheet():
		edit.open(d())
		canvas.chosen = []
		canvas.show_sheet(edit.s(), true)
	fill()
	refresh()


# ---------------------------------------------------------------- palette

func fill() -> void:
	InventoryPanel.clear(_palette)
	if not has_sheet():
		return
	var words: String = _find.text.to_lower().strip_edges()
	var groups: Array = [["Inputs and outputs", ["in", "out", "io"]], ["Gates", Sheet.GATES.keys()], ["Your modules", session.designs.keys().filter(func(x: String) -> bool: return x != id and not (session.designs[x].get("revs", []) as Array).is_empty()).map(func(x: String) -> String: return "m:" + x)],
		["Blueprints", BlueprintBook.all().keys().filter(func(x: String) -> bool: return BlueprintBook.unlocked(session, x)).map(func(x: String) -> String: return "m:" + x)], ["Components", ElParts.all().keys()],
		["Your chips", session.designs.keys().filter(func(x: String) -> bool: return session.designs[x]["kind"] == "chip" and not ElParts.all().has("chip_" + x)).map(func(x: String) -> String: return "chip_" + x)]]
	for g: Array in groups:
		var shown: Array = g[1].filter(func(k: String) -> bool: return words == "" or title_of(k).to_lower().contains(words))
		if shown.is_empty():
			continue
		_palette.add_child(UiKit.label(g[0], 14, UiKit.ACCENT))
		var box: HFlowContainer = HFlowContainer.new()
		_palette.add_child(box)
		for k: String in shown:
			var b: Button = InventoryPanel.small_button(title_of(k), take.bind(k))
			b.add_theme_font_size_override("font_size", 12)
			b.tooltip_text = k
			box.add_child(b)


static func title_of(kind: String) -> String:
	return {"in": "Input", "out": "Output", "io": "Contact"}.get(kind, "") if Sheet.DIRS.has(kind) else Sheet.name_of({"k": kind})


## Takes a part out of the palette into the hand.
func take(kind: String) -> void:
	drop()
	_port_dir = kind if Sheet.DIRS.has(kind) else ""
	if _port_dir == "":
		canvas.ghost = SheetEdit.fresh(kind)
	note = "Click where it shall stand. Right click: enough."
	refresh()


func drop() -> void:
	canvas.ghost = {}
	canvas.from = []
	canvas.frame = Rect2()
	_port_dir = ""
	_box = false
	_drag = Vector2i.MAX
	canvas.queue_redraw()


# ---------------------------------------------------------------- input

func typing() -> bool:
	return _find.has_focus() or _word.has_focus() or _title.has_focus()


func key(event: InputEventKey) -> bool:
	if not event.pressed or not has_sheet():
		return false
	if event.is_command_or_control_pressed():
		match event.physical_keycode:
			KEY_Z:
				_changed(edit.undo())
			KEY_Y:
				_changed(edit.redo())
			KEY_C:
				edit.copy(canvas.chosen)
			KEY_V, KEY_D:
				if event.physical_keycode == KEY_D:
					edit.copy(canvas.chosen)
				canvas.chosen = edit.paste(Vector2i(4, 4))
				_changed(not canvas.chosen.is_empty())
			KEY_A:
				canvas.chosen = range((edit.s()["parts"] as Array).size()) + range((edit.s()["ports"] as Array).size()).map(func(i: int) -> int: return -1 - i)
				refresh()
			_:
				return false
		return true
	match event.physical_keycode:
		KEY_ESCAPE:
			if canvas.ghost.is_empty() and canvas.from.is_empty() and _port_dir == "" and canvas.chosen.is_empty():
				return false
			canvas.chosen = []
			drop()
			refresh()
		KEY_R:
			if not canvas.ghost.is_empty():
				canvas.ghost["r"] = (int(canvas.ghost["r"]) + 1) % 4
			elif not _those().is_empty():
				edit.turn(_those())
				_changed(true)
		KEY_X, KEY_DELETE:
			if not canvas.pin.is_empty() and canvas.pin[0] >= 0 and canvas.chosen.is_empty():
				edit.hang(canvas.pin, "")
			elif not _those().is_empty():
				edit.remove(_those())
				canvas.chosen = []
			_changed(true)
		KEY_EQUAL, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT:
			if not canvas.pin.is_empty():
				note = edit.hang(canvas.pin, "+" if event.physical_keycode in [KEY_EQUAL, KEY_KP_ADD] else "-")
				_changed(note == "")
		KEY_BRACKETLEFT, KEY_BRACKETRIGHT:
			step_value(-1 if event.physical_keycode == KEY_BRACKETLEFT else 1)
		KEY_N:
			canvas.names = not canvas.names
			canvas._stale = true
		KEY_F:
			canvas.fit()
		_:
			return false
	canvas.queue_redraw()
	return true


## What a key works on: what is chosen, else what is under the pointer.
func _those() -> Array:
	return canvas.chosen if not canvas.chosen.is_empty() else [canvas.part] if canvas.part > -9000 else []


func step_value(by: int) -> void:
	for i: int in _those().filter(func(k: int) -> bool: return k >= 0):
		var p: Dictionary = edit.s()["parts"][i]
		if p["k"] == "dip_switch":
			edit.set_value(i, "bits", posmod(int(p.get("bits", 0)) + by, 16))
		elif ElParts.of(p["k"]).has("sets"):
			edit.set_value(i, "set", posmod(int(p.get("set", 0)) + by, (ElParts.of(p["k"])["sets"] as Array).size()))
	_changed(true)


func _on_canvas(event: InputEvent) -> void:
	if not has_sheet():
		return
	if event is InputEventMouseMotion:
		if _pan:
			canvas.move(event.relative)
		canvas.point(event.position)
		var at: Vector2i = canvas.grid(event.position)
		if not canvas.ghost.is_empty():
			canvas.ghost["x"] = at.x - int(SheetShape.of(canvas.ghost)["w"]) / 2
			canvas.ghost["y"] = at.y - int(SheetShape.of(canvas.ghost)["h"]) / 2
		elif _box:
			canvas.frame.size = event.position - canvas.frame.position
		elif _drag != Vector2i.MAX and at != _drag:
			if not _moved:
				edit.mark()
				_moved = true
			edit.shift(canvas.chosen, at - _drag)
			canvas._stale = true
			_drag = at
		canvas.queue_redraw()
	elif event is InputEventMouseButton:
		get_viewport().gui_release_focus()
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					canvas.zoom(event.position, 1.12 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12)
			MOUSE_BUTTON_MIDDLE:
				_pan = event.pressed
			MOUSE_BUTTON_RIGHT:
				_pan = event.pressed and canvas.ghost.is_empty() and canvas.from.is_empty() and _port_dir == ""
				if event.pressed and not _pan:
					drop()
			MOUSE_BUTTON_LEFT:
				canvas.point(event.position)
				if event.pressed:
					press(event.position, event.shift_pressed, event.double_click)
				else:
					release()


func press(at: Vector2, more: bool = false, twice: bool = false) -> void:
	var g: Vector2i = canvas.grid(at)
	if not canvas.ghost.is_empty():
		var i: int = edit.add(canvas.ghost)
		note = "" if i >= 0 else "%d parts are the most for one sheet: make modules of it" % Sheet.PARTS_MAX
		canvas.chosen = [i] if i >= 0 else []
		_changed(i >= 0)
	elif _port_dir != "":
		var i: int = edit.add_port(_port_dir, g.x, g.y)
		canvas.chosen = [-1 - i] if i >= 0 else []
		_changed(i >= 0)
	elif not canvas.pin.is_empty() and not twice:
		if canvas.from.is_empty():
			canvas.from = canvas.pin
		else:
			note = edit.join(canvas.from, canvas.pin)
			canvas.from = []
			_changed(note == "")
	elif not canvas.from.is_empty():
		canvas.from = [] # into nowhere: let go
	elif canvas.part > -9000:
		if twice and canvas.part >= 0 and Sheet.is_module(edit.s()["parts"][canvas.part]["k"]):
			opened.emit((edit.s()["parts"][canvas.part]["k"] as String).substr(2))
			return
		if more:
			if canvas.chosen.has(canvas.part):
				canvas.chosen.erase(canvas.part)
			else:
				canvas.chosen.append(canvas.part)
		elif not canvas.chosen.has(canvas.part):
			canvas.chosen = [canvas.part]
		_drag = g
		_moved = false
		refresh()
	else:
		_box = true
		canvas.frame = Rect2(at, Vector2.ZERO)
		if not more:
			canvas.chosen = []
	canvas.queue_redraw()


func release() -> void:
	if _box:
		_box = false
		var r: Rect2 = canvas.frame.abs()
		canvas.frame = Rect2()
		if r.size.length() > 4.0:
			var v: Rect2 = Rect2((r.position - canvas.origin) / canvas.unit, r.size / canvas.unit)
			for i in (edit.s()["parts"] as Array).size():
				if v.encloses(Rect2(SheetShape.box(edit.s()["parts"][i]))) and not canvas.chosen.has(i):
					canvas.chosen.append(i)
			for i in (edit.s()["ports"] as Array).size():
				if v.encloses(SheetCanvas._port_box(edit.s()["ports"][i])) and not canvas.chosen.has(-1 - i):
					canvas.chosen.append(-1 - i)
		refresh()
	elif _drag != Vector2i.MAX and _moved:
		_changed(true)
	_drag = Vector2i.MAX
	canvas.queue_redraw()


func _changed(really: bool) -> void:
	if really:
		session.dirty = true
		canvas.faults = []
		canvas.show_sheet(edit.s())
		worked.emit("operate")
	refresh()


func _named(t: String) -> void:
	_word.release_focus()
	if canvas.chosen.size() == 1 and canvas.chosen[0] < 0:
		note = edit.rename(edit.s()["ports"][-1 - canvas.chosen[0]]["n"], t)
	elif not _word.get_meta("net", "") == "":
		note = edit.rename(_word.get_meta("net"), t)
	_changed(note == "")


# ---------------------------------------------------------------- the side

func check() -> void:
	canvas.faults = SheetRules.of(edit.s(), id)
	refresh()


func refresh() -> void:
	for w: LineEdit in [_word, _title]:
		if w.get_parent() != null:
			w.get_parent().remove_child(w)
	InventoryPanel.clear(_side)
	canvas.visible = has_sheet()
	if not has_sheet():
		_side.add_child(BenchView._wrapped(UiKit.label("No drawing is open. Begin one in the library, or take a copy of a blueprint there.", 14)))
		return
	_title.text = d()["name"]
	_side.add_child(_title)
	var last: Dictionary = SheetDesigns.last(d())
	_side.add_child(UiKit.label("%d parts, %d nets. %s" % [(edit.s()["parts"] as Array).size(), canvas._net_ends.size(), "Draft" if last.is_empty() else "Revision %d%s" % [last["n"], ", changed since" if SheetDesigns.changed(d()) else ""]], 13, UiKit.DIM))
	if note != "":
		_side.add_child(BenchView._wrapped(UiKit.label(note, 13, UiKit.WARN)))
	note = ""
	if canvas.chosen.size() == 1:
		_about(canvas.chosen[0])
	elif canvas.chosen.size() > 1:
		_side.add_child(UiKit.label("%d chosen" % canvas.chosen.size(), 15, UiKit.ACCENT))
	_row([["Undo", func() -> void: _changed(edit.undo())], ["Redo", func() -> void: _changed(edit.redo())], ["Arrange", func() -> void:
		edit.arrange()
		canvas.fit()
		_changed(true)]])
	_row([["Only NAND gates", func() -> void:
		var n: int = edit.to_nand()
		note = "%d gates became NAND gates" % n if n > 0 else "No gate here that is drawn singly"
		_changed(n > 0)]])
	_side.add_child(UiKit.label("Rules", 15, UiKit.ACCENT))
	_row([["Check the drawing", check]])
	for f: Dictionary in canvas.faults:
		var b: Button = InventoryPanel.small_button(f["say"], func() -> void: _look_at(f))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.x = 250.0
		b.add_theme_font_size_override("font_size", 12)
		b.add_theme_color_override("font_color", UiKit.BAD if f["hard"] else UiKit.WARN)
		_side.add_child(b)


func _look_at(f: Dictionary) -> void:
	if f["part"] >= 0:
		canvas.chosen = [f["part"]]
		canvas.origin = canvas.size * 0.5 - Rect2(SheetShape.box(edit.s()["parts"][f["part"]])).get_center() * canvas.unit
	canvas._hot = f["net"]
	refresh()


func _about(i: int) -> void:
	if i < 0:
		var q: Dictionary = edit.s()["ports"][-1 - i]
		_side.add_child(UiKit.label(title_of(q["d"]), 15, UiKit.ACCENT))
		_word.text = q["n"]
		_word.set_meta("net", "")
		_side.add_child(_word)
		_row([["Kind: %s" % title_of(q["d"]), func() -> void:
			edit.set_port(-1 - i, "d", Sheet.DIRS[(Sheet.DIRS.find(q["d"]) + 1) % 3])
			_changed(true)], ["Screw: %s" % (str(q["s"]) if q["s"] > 0 else "none"), func() -> void:
			edit.set_port(-1 - i, "s", (int(q["s"]) + 1) % 13)
			_changed(true)]])
		_row([["Take off", _gone]])
		return
	var p: Dictionary = edit.s()["parts"][i]
	var kind: String = p["k"]
	_side.add_child(BenchView._wrapped(UiKit.label("%d  %s" % [i + 1, Sheet.name_of(p)], 15, UiKit.ACCENT)))
	if Sheet.is_module(kind):
		_about_module(p, i)
	elif not Sheet.GATES.has(kind):
		var e: Dictionary = ElParts.of(kind)
		_side.add_child(BenchView._wrapped(UiKit.label(ItemDB.ITEMS.get(kind, {}).get("desc", e.get("desc", "")), 12, UiKit.DIM)))
		_side.add_child(UiKit.label("In your bag: %d" % session.inventory.count(kind), 12, UiKit.DIM))
		if e.has("sets") or kind == "dip_switch":
			_row([["<", step_value.bind(-1)], [value_text(p), step_value.bind(1)], [">", step_value.bind(1)]])
	else:
		_side.add_child(BenchView._wrapped(UiKit.label("One of the gates in %s. Whoever builds the board gets whole chips; gates of one kind share them." % ElParts.of(Sheet.GATES[kind]["chip"])["name"], 12, UiKit.DIM)))
	for pin: String in Sheet.pins(p):
		_side.add_child(UiKit.label("%s   %s" % [pin, p["n"].get(pin, "free")], 12, UiKit.TEXT if p["n"].has(pin) else UiKit.DIM))
	_row([["Turn", func() -> void:
		edit.turn([i])
		_changed(true)], ["Take off", _gone]])


func _gone() -> void:
	edit.remove(canvas.chosen)
	canvas.chosen = []
	_changed(true)


func _about_module(p: Dictionary, i: int) -> void:
	var own: String = (p["k"] as String).substr(2)
	var e: Dictionary = BlueprintBook.of(own)
	_side.add_child(BenchView._wrapped(UiKit.label(e["purpose"] if not e.is_empty() else Designs.sheet_design(own).get("note", ""), 12, UiKit.DIM)))
	for name: String in e.get("params", {}):
		var x: Array = e["params"][name]
		var to: Callable = func(by: int) -> void:
			var v: Dictionary = (p["v"] as Dictionary).duplicate()
			v[name] = wrapi(int(v[name]) + by, x[1], int(x[2]) + 1)
			edit.set_value(i, "v", BlueprintBook.values(own, v))
			_changed(true)
		_side.add_child(BenchView._wrapped(UiKit.label(x[3], 12)))
		_row([["<", to.bind(-1)], [BlueprintBook.setting(own, name, p["v"][name]), to.bind(1)], [">", to.bind(1)]])
	var revs: Array = Designs.sheet_design(own).get("revs", [])
	if revs.size() > 1:
		_row([["Revision %d of %d" % [p["rev"], revs[-1]["n"]], func() -> void:
			var at: int = revs.find_custom(func(r: Dictionary) -> bool: return r["n"] == p["rev"])
			edit.set_value(i, "rev", revs[(at + 1) % revs.size()]["n"])
			_changed(true)]])
	_row([["Look inside", func() -> void: opened.emit(own)], ["Open it here", func() -> void:
		note = edit.unfold(i)
		canvas.chosen = []
		_changed(note == "")]])


func _row(all: Array) -> void:
	var row: HFlowContainer = HFlowContainer.new()
	for x: Array in all:
		row.add_child(InventoryPanel.small_button(x[0], x[1]))
	_side.add_child(row)
