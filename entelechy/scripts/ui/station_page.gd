class_name StationPage
extends HBoxContainer
## The screen of a monitoring station: what came over the data cable, its history, and orders to controllers. Names
## and scales are the player's; a line nobody sends stays empty.

signal worked(sound: String)

const HUES: Array = Instruments.HUES

var session: GameSession = null
var plant: PlantSim = null
var cell: Vector2i
var chosen: String = ""

var _rows: VBoxContainer = VBoxContainer.new()
var _plot: Control = Control.new()
var _side: VBoxContainer = VBoxContainer.new()
var _state: Label = UiKit.label("", 14)
var _shown: Dictionary = {} # line -> [name label, value label]
var _to: SpinBox = SpinBox.new()
var _order: SpinBox = SpinBox.new()
var _name: LineEdit = LineEdit.new()


func _init(p: PlantSim, s: GameSession) -> void:
	plant = p
	session = s
	add_theme_constant_override("separation", 6)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left: PanelContainer = PanelContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(left)
	var a: VBoxContainer = VBoxContainer.new()
	left.add_child(a)
	a.add_child(_state)
	a.add_child(_rows)
	_plot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_plot.draw.connect(_draw_plot)
	a.add_child(_plot)
	var right: PanelContainer = PanelContainer.new()
	right.custom_minimum_size.x = 300.0
	add_child(right)
	right.add_child(_side)
	_to.max_value = DataNet.ADDRESSES
	_to.prefix = "to"
	_order.max_value = 255
	_order.prefix = "order"
	_name.text_submitted.connect(func(t: String) -> void:
		watch()["name"] = Designs.clean(t) if t.strip_edges() != "" else ""
		_name.release_focus()
		refresh())


func st() -> ElStation:
	return plant.boards.runs.get(cell) as ElStation


## What the player has written down about a line.
func watch() -> Dictionary:
	var all: Dictionary = st().b.get_or_add("watch", {})
	return all.get_or_add(chosen, {"name": "", "what": "", "end": 1.0})


func open(at: Vector2i) -> void:
	cell = at
	chosen = ""
	refresh()


func typing() -> bool:
	return _name.has_focus() or _to.get_line_edit().has_focus() or _order.get_line_edit().has_focus()


func lines() -> Array:
	var out: Dictionary = {}
	for all: Dictionary in [st().now, st().b.get("log", {}), st().b.get("watch", {})]:
		for l: String in all:
			out[l] = true
	var ids: Array = out.keys()
	ids.sort_custom(func(a: String, b: String) -> bool: return a.naturalnocasecmp_to(b) < 0)
	return ids


func title(line: String) -> String:
	var name: String = st().b.get("watch", {}).get(line, {}).get("name", "")
	return name if name != "" else "Address %s, number %s" % [line.get_slice(".", 0), line.get_slice(".", 1)]


func refresh() -> void:
	if st() == null:
		return
	InventoryPanel.clear(_rows)
	_shown.clear()
	for l: String in lines():
		var row: HBoxContainer = HBoxContainer.new()
		var b: Button = InventoryPanel.small_button(title(l), func() -> void:
			chosen = l
			refresh())
		b.toggle_mode = true
		b.button_pressed = l == chosen
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.x = 260.0
		b.add_theme_color_override("font_color", HUES[lines().find(l) % HUES.size()])
		row.add_child(b)
		var v: Label = UiKit.label("", 16)
		row.add_child(v)
		_shown[l] = v
		_rows.add_child(row)
	for keep: Node in [_to, _order, _name]:
		if keep.get_parent() != null:
			keep.get_parent().remove_child(keep)
	InventoryPanel.clear(_side)
	if chosen != "":
		_line_settings()
	_side.add_child(UiKit.label("Writes down", 15, UiKit.ACCENT))
	var row: HFlowContainer = HFlowContainer.new()
	for k in ElStation.EVERY.size():
		var b: Button = InventoryPanel.small_button("every %d s" % int(ElStation.EVERY[k]), func() -> void:
			st().b["set"] = k
			session.dirty = true
			refresh())
		b.toggle_mode = true
		b.button_pressed = int(st().b.get("set", 0)) == k
		row.add_child(b)
	_side.add_child(row)
	_side.add_child(BenchView._wrapped(UiKit.label("It keeps the last %d of each line: %s." % [ElStation.KEEP, _span()], 13, UiKit.DIM)))
	_side.add_child(UiKit.label("Orders", 15, UiKit.ACCENT))
	_side.add_child(BenchView._wrapped(UiKit.label("A controller finds the number at its port 12. What it means is up to its program: 1 releases and 0 stops in the programs of the book.", 13, UiKit.DIM)))
	var send: HFlowContainer = HFlowContainer.new()
	send.add_child(_to)
	send.add_child(_order)
	for x: Array in [["Send", -1], ["Release: 1", 1], ["Stop: 0", 0]]:
		send.add_child(InventoryPanel.small_button(x[0], func() -> void:
			st().send(int(_to.value), int(_order.value) if x[1] < 0 else x[1])
			session.count_stat("orders_sent", 1)
			worked.emit("switch")))
	_side.add_child(send)
	_side.add_child(UiKit.label("On the cable", 15, UiKit.ACCENT))
	var all: PackedStringArray = []
	for c: Vector2i in plant.boards.data.reach(cell):
		var b: Dictionary = session.buildings[c]
		if b["kind"] != "data_hub":
			all.append("%d  %s" % [int(b.get("node", 0)), b.get("tag", BuildingDB.display_name(b["kind"]))])
	all.sort()
	_side.add_child(BenchView._wrapped(UiKit.label("Nobody. Lead a data cable to a controller." if all.is_empty() else "\n".join(all), 13)))
	show_now()


func _span() -> String:
	var s: float = float(ElStation.EVERY[int(st().b.get("set", 0)) % ElStation.EVERY.size()]) * ElStation.KEEP
	return "%.0f minutes" % (s / 60.0) if s < 7200.0 else "%.0f hours" % (s / 3600.0)


func _line_settings() -> void:
	_side.add_child(UiKit.label(title(chosen), 15, UiKit.ACCENT))
	_name.placeholder_text = "Name"
	_name.text = watch()["name"]
	_side.add_child(_name)
	var what: OptionButton = OptionButton.new()
	what.focus_mode = Control.FOCUS_NONE
	var kinds: Array = [""] + ElSensors.SCALES.keys()
	for k: String in kinds:
		what.add_item("a bare number, 0 to 254" if k == "" else String(ElSensors.SCALES[k][0]))
	what.selected = maxi(kinds.find(watch()["what"]), 0)
	what.item_selected.connect(func(n: int) -> void:
		watch()["what"] = kinds[n]
		watch()["end"] = float(ElSensors.SCALES[kinds[n]][1][0]) if n > 0 else 1.0
		session.dirty = true
		refresh())
	_side.add_child(what)
	if watch()["what"] != "" and (ElSensors.SCALES[watch()["what"]][1] as Array).size() > 1:
		var row: HFlowContainer = HFlowContainer.new()
		for end: float in ElSensors.SCALES[watch()["what"]][1]:
			var b: Button = InventoryPanel.small_button("up to %.0f %s" % [end, ElSensors.SCALES[watch()["what"]][2]], func() -> void:
				watch()["end"] = end
				session.dirty = true
				refresh())
			b.toggle_mode = true
			b.button_pressed = is_equal_approx(end, float(watch()["end"]))
			row.add_child(b)
		_side.add_child(row)
	_side.add_child(InventoryPanel.small_button("Forget this line", func() -> void:
		for k: String in ["watch", "log"]:
			(st().b.get(k, {}) as Dictionary).erase(chosen)
		st().now.erase(chosen)
		st().age.erase(chosen)
		chosen = ""
		refresh()))


func show_now() -> void:
	if st() == null:
		return
	_state.text = "" if st().on else "WAITING FOR POWER: it wants 230 V at L and N"
	_state.add_theme_color_override("font_color", UiKit.WARN)
	if st().on and st().now.is_empty() and _shown.is_empty():
		_state.text = "Nothing came yet. A controller sends with OUT 12; the program \"Tell the readings\" does that."
	if lines().size() != _shown.size() and not typing():
		refresh()
		return
	for l: String in _shown:
		_shown[l].text = st().read(l) if st().on else "-"
	_plot.queue_redraw()


func _draw_plot() -> void:
	var s: Vector2 = _plot.size
	_plot.draw_rect(Rect2(Vector2.ZERO, s), Color("0d1716"))
	for i in range(1, 10):
		_plot.draw_line(Vector2(s.x * i / 10.0, 0), Vector2(s.x * i / 10.0, s.y), Color(0.3, 0.45, 0.4, 0.3))
	for i in range(1, 4):
		_plot.draw_line(Vector2(0, s.y * i / 4.0), Vector2(s.x, s.y * i / 4.0), Color(0.3, 0.45, 0.4, 0.3))
	if st() == null:
		return
	var all: Array = lines()
	for n in all.size():
		var log: Array = st().b.get("log", {}).get(all[n], [])
		var run: PackedVector2Array = []
		for i in log.size() + 1:
			if i < log.size() and log[i] >= 0:
				run.append(Vector2(s.x * (ElStation.KEEP - log.size() + i) / ElStation.KEEP, s.y * (1.0 - float(log[i]) / 255.0)))
			else:
				if run.size() > 1:
					_plot.draw_polyline(run, Color(HUES[n % HUES.size()], 1.0 if chosen in ["", all[n]] else 0.3), 3.0 if chosen == all[n] else 1.6, true)
				run = []
	_plot.draw_string(get_theme_default_font(), Vector2(8, 16), "each line over its own scale; a gap is silence", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiKit.DIM)
