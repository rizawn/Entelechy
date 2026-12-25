class_name PanelPage
extends DeskPage
## Standing at an operator screen: lines, lamps, alarms, keys and set points that the program of its controller has.

const GLASS: Color = Color("10181a")

var world: WorldView = null
var plant: PlantSim = null
var cell: Vector2i = Vector2i.ZERO

var _glass: VBoxContainer = VBoxContainer.new()
var _live: Label = UiKit.label("", 13)
var _seen: Dictionary = {} # place in _shown -> Label
var _art: Dictionary = {} # place in _shown -> ScreenArt
var _trend: Control = Control.new()
var _shown: Array = [] # what stands on the page that is open
var _of: Array = [] # the screen of the program it was made from
var _page: int = 0


func _init(w: WorldView, s: GameSession) -> void:
	super(s, 250.0, 250.0)
	world = w
	plant = w.sim.plant
	var p: PanelContainer = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UiKit.box(GLASS, UiKit.DIM, 6, 16))
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_child(p)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(scroll)
	_glass.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_glass.add_theme_constant_override("separation", 8)
	scroll.add_child(_glass)
	_trend.custom_minimum_size.y = 150.0
	_trend.draw.connect(_draw_trend)


func b() -> Dictionary:
	return session.buildings.get(cell, {})


func unit() -> PanelUnit:
	var r: Object = plant.boards.runs.get(cell)
	return r.panel if r is StationUnit else r as PanelUnit


func open(at: Vector2i) -> void:
	cell = at
	_page = 0
	refresh()


func refresh() -> void:
	DeskPage.empty(left)
	DeskPage.empty(side, [_live])
	DeskPage.empty(_glass, [_trend])
	_seen.clear()
	_art.clear()
	_shown = []
	_of = []
	DeskPage.head(side, "This screen")
	side.add_child(BenchView._wrapped(_live))
	DeskPage.say(left, ItemDB.desc(b().get("kind", "hmi_panel")), 13, UiKit.DIM)
	var own: bool = plant.boards.runs.get(cell) is StationUnit
	if not own:
		DeskPage.head(left, "Whose screen it is")
		DeskPage.entry(left, "The first it finds", int(b().get("peer", 0)) == 0, _peer.bind(0))
	if not own and plant.boards.data.has(cell):
		for n: Vector2i in plant.boards.data.reach(cell):
			var r: PlcUnit = plant.boards.runs.get(n) as PlcUnit
			if r != null:
				DeskPage.entry(left, "%d  %s" % [int(r.b["node"]), r.b.get("tag", "Controller")], int(b().get("peer", 0)) == int(r.b["node"]), _peer.bind(int(r.b["node"])))
	var u: PlcUnit = unit().unit() if unit() != null and unit().on() else null
	if u == null:
		DeskPage.say(_glass, "NO CONNECTION" if unit() != null and unit().on() else "", 20, UiKit.WARN)
		show_now()
		return
	_of = u.core.prog.screen
	var pages: Array = PanelUnit.pages(u.core.prog)
	_page = clampi(_page, 0, maxi(pages.size() - 1, 0))
	_shown = pages[_page][1] if not pages.is_empty() else []
	if pages.size() > 1:
		DeskPage.row(_glass, range(pages.size()).map(func(k: int) -> Array: return [pages[k][0] if pages[k][0] != "" else "Page %d" % (k + 1), func() -> void:
			_page = k
			refresh(), k == _page]))
	if _shown.is_empty():
		DeskPage.say(_glass, "The program of the controller shows nothing. Write lines like: show TANK \"Water\", key START \"Start\", lamp RUN \"Works\".", 14, UiKit.DIM)
	for k in _shown.size():
		var w: Array = _shown[k]
		var name: String = w[1]
		var words: String = w[2] if w[2] != "" else name
		var t: Dictionary = u.core.prog.tags.get(name, {})
		match String(w[0]):
			"key":
				DeskPage.row(_glass, [[words, _say.bind(name, 1)]])
			"switch":
				var r: HFlowContainer = DeskPage.row(_glass, [[words, func() -> void: _say(name, int(_now(name) == 0))]])
				_seen[k] = UiKit.label("", 15, UiKit.ACCENT)
				r.add_child(_seen[k])
			"set":
				var step_: int = maxi((int(t.get("hi", 1000)) - int(t.get("lo", 0))) / 100, 1)
				var r: HFlowContainer = DeskPage.row(_glass, [["--", _by.bind(name, -step_ * 10, t)], ["-", _by.bind(name, -step_, t)]])
				_seen[k] = UiKit.label("", 15, UiKit.ACCENT)
				r.add_child(_seen[k])
				for x: Array in [["+", step_], ["++", step_ * 10]]:
					r.add_child(InventoryPanel.small_button(x[0], _by.bind(name, x[1], t)))
				r.add_child(UiKit.label(words, 15))
			_:
				_seen[k] = DeskPage.say(_glass, "", 16)
				if w[0] in ["bar", "trend", "plot"]:
					_art[k] = ScreenArt.new(w[0])
					_glass.add_child(_art[k])
	if not _shown.any(func(w: Array) -> bool: return w[0] in ["bar", "trend", "plot"]):
		_glass.add_child(_trend)
	if u.core.prog.tags.has("ACK") and _shown.any(func(w: Array) -> bool: return w[0] == "alarm"):
		DeskPage.row(_glass, [["Seen: all alarms", _say.bind("ACK", 1)]])
	show_now()


func _peer(a: int) -> void:
	if a == 0:
		b().erase("peer")
	else:
		b()["peer"] = a
	session.dirty = true
	worked.emit("switch")
	refresh()


func _now(name: String) -> int:
	var u: PlcUnit = unit().unit() if unit() != null and unit().on() else null
	var v: Variant = unit().value(u, name) if u != null else null
	return 0 if v == null else v


func _say(name: String, v: int) -> void:
	unit().say(name, v)
	worked.emit("switch")


func _by(name: String, by: int, t: Dictionary) -> void:
	_say(name, clampi(_now(name) + by, t.get("lo", -PlcText.BIG), t.get("hi", PlcText.BIG)))


func show_now() -> void:
	if unit() == null:
		return
	_live.text = unit().state()
	var u: PlcUnit = unit().unit() if unit().on() else null
	if u == null or not is_same(_of, u.core.prog.screen) and not _seen.is_empty():
		if not _seen.is_empty():
			refresh.call_deferred()
		return
	for k in _shown.size():
		var w: Array = _shown[k]
		if not _seen.has(k):
			continue
		var v: Variant = unit().value(u, w[1])
		var l: Label = _seen[k]
		var words: String = w[2] if w[2] != "" else w[1]
		match String(w[0]):
			"set":
				l.text = " %s " % ("?" if v == null else str(v))
			"switch":
				l.text = "?" if v == null else "ON" if v != 0 else "OFF"
			"lamp":
				l.text = "%s  %s" % ["?" if v == null else "[ON]" if v != 0 else "[  ]", words]
				l.add_theme_color_override("font_color", UiKit.GOOD if v != null and v != 0 else UiKit.DIM)
			"alarm":
				var new_: bool = v != null and unit().value(u, w[1] + ".new") == 1
				l.text = "ALARM  %s%s" % [words, "  (new)" if new_ else ""]
				l.visible = v == null or v != 0 or new_
				l.add_theme_color_override("font_color", UiKit.BAD if v != 0 else UiKit.WARN)
			"bar":
				l.text = "%s: %s" % [words, PanelUnit.show(u.core.prog, w, v)]
				(_art[k] as ScreenArt).put([v] if v != null else [], w[3].get("lo", 0), w[3].get("hi", 1000))
			"trend":
				var names: Array = PanelUnit.names(u.core.prog, w)
				l.text = "%s: %s" % [words, ", ".join(names.map(func(n: String) -> String: return "%s %s" % [n, "?" if unit().value(u, n) == null else str(unit().value(u, n))]))]
				(_art[k] as ScreenArt).put(names.map(func(n: String) -> Array: return unit().trend.get(n, [])))
			"plot":
				var all: Array = PanelUnit.names(u.core.prog, w).map(func(n: String) -> Variant: return unit().value(u, n))
				l.text = words
				(_art[k] as ScreenArt).put(all.map(func(x: Variant) -> int: return x if x != null else 0) if not all.has(null) else [])
			_:
				l.text = "%s: %s" % [words, PanelUnit.show(u.core.prog, w, v)]
	_trend.queue_redraw()


## The last two minutes of everything that is shown, each on its own scale.
func _draw_trend() -> void:
	if unit() == null:
		return
	var at: Rect2 = Rect2(Vector2.ZERO, _trend.size)
	_trend.draw_rect(at, UiKit.DIM, false, 1.0)
	var colors: Array = [Color("7fd08a"), Color("e6c26e"), Color("8fb8e8"), Color("ef9f86")]
	var n: int = 0
	for name: String in unit().trend:
		var t: Array = unit().trend[name]
		if n >= colors.size() or t.size() < 2:
			continue
		var lo: float = float(t.min())
		var hi: float = maxf(float(t.max()), lo + 1.0)
		var line: PackedVector2Array = []
		for i in t.size():
			line.append(Vector2(at.size.x * i / 119.0, at.size.y * (0.95 - 0.8 * (float(t[i]) - lo) / (hi - lo))))
		_trend.draw_polyline(line, colors[n], 1.5)
		_trend.draw_string(get_theme_default_font(), Vector2(8.0 + n * 150.0, 14.0), "%s %d to %d" % [name, int(lo), int(hi)], HORIZONTAL_ALIGNMENT_LEFT, 145.0, 11, colors[n])
		n += 1
