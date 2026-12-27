class_name FactoryTab
extends VBoxContainer
## All machines at a glance: what holds the factory back, what flows, and every machine's state.

const SHOWN: int = 60 # machines in the list

var panel: InventoryPanel = null
var chosen: String = "" # the good whose curve is shown
var _clock: float = 0.0
var _top: VBoxContainer = VBoxContainer.new()
var _grid: GridContainer = GridContainer.new() # stays from second to second, only its words change
var _cells: Array = [] # machines the grid was made for


func _init(p: InventoryPanel) -> void:
	panel = p
	add_theme_constant_override("separation", 6)
	_top.add_theme_constant_override("separation", 6)
	add_child(_top)
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 12)
	add_child(_grid)


func _process(delta: float) -> void:
	_clock -= delta
	if is_visible_in_tree() and _clock <= 0.0:
		_draw_all()


func refresh() -> String:
	_draw_all()
	return "Measured over the last minute of play."


func _draw_all() -> void:
	_clock = 1.0
	InventoryPanel.clear(_top)
	var s: GameSession = panel.session
	_grid.visible = not s.crushers.is_empty()
	if s.crushers.is_empty() and panel.sim.stats.history.is_empty():
		_text("No processing machines yet. A crusher or a sawmill on a turning shaft is a start.", UiKit.DIM)
		return
	_text("What holds it back", UiKit.ACCENT, 15)
	var why: PackedStringArray = panel.sim.stats.bottlenecks()
	for line: String in why.slice(0, 6):
		_text(line, UiKit.WARN)
	if why.is_empty():
		_text("Nothing: every machine has material, room and speed.", UiKit.GOOD)
	_text("Flow per minute", UiKit.ACCENT, 15)
	var flows: Dictionary = panel.sim.stats.flows()
	var row: HFlowContainer = HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 14)
	_top.add_child(row)
	for id: String in flows:
		var made: float = flows[id][0]
		var used: float = flows[id][1]
		if made + used <= 0.0:
			continue
		var cell: HBoxContainer = HBoxContainer.new()
		cell.tooltip_text = "%s: click for its curve" % ItemDB.item_name(id)
		cell.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				chosen = id
				_draw_all())
		cell.add_child(Icons.rect(id, 30))
		(cell.get_child(0) as Control).mouse_filter = Control.MOUSE_FILTER_PASS
		cell.add_child(UiKit.label("%s%s" % ["+%.1f " % made if made > 0.0 else "", "-%.1f" % used if used > 0.0 else ""], 13, UiKit.TEXT if made >= used else UiKit.WARN))
		row.add_child(cell)
	_curve()
	_energy()
	var cells: Array = s.crushers.keys()
	cells.sort()
	_text("Machines" if cells.size() <= SHOWN else "Machines, the first %d of %d" % [SHOWN, cells.size()], UiKit.ACCENT, 15)
	cells = cells.slice(0, SHOWN)
	if cells != _cells:
		_cells = cells
		InventoryPanel.clear(_grid)
		for c: Vector2i in cells:
			_grid.add_child(Icons.rect(s.buildings[c]["kind"], 30))
			_grid.add_child(UiKit.label("", 13))
			_grid.add_child(UiKit.label("", 13, UiKit.DIM))
			var l: Label = UiKit.label("", 13)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_grid.add_child(l)
	for i in cells.size():
		var c: Vector2i = cells[i]
		(_grid.get_child(i * 4) as TextureRect).texture = Icons.of(s.buildings[c]["kind"]) # a machine can be upgraded in place
		(_grid.get_child(i * 4) as TextureRect).tooltip_text = ItemDB.item_name(s.buildings[c]["kind"])
		(_grid.get_child(i * 4 + 1) as Label).text = "%s, %s" % [BuildingDB.display_name(s.buildings[c]["kind"]), RecipeDB.title(s.crushers[c]["recipe"]).to_lower()]
		var got: float = panel.sim.stats.measured(c)
		var most: float = panel.sim.stats.possible(c)
		(_grid.get_child(i * 4 + 2) as Label).text = "%.1f / %.1f  %d%%" % [got, most, roundi(100.0 * minf(got / maxf(most, 0.001), 1.0))]
		var state: String = panel.sim.diagnose(c)
		(_grid.get_child(i * 4 + 3) as Label).text = state
		(_grid.get_child(i * 4 + 3) as Label).add_theme_color_override("font_color", UiKit.GOOD if state in ["RUNNING", "PROCESSING"] else UiKit.WARN)


## What was made and used of one good: now, on the mean, and every ten seconds since ten minutes.
func _curve() -> void:
	var st: FactoryStats = panel.sim.stats
	if chosen == "" or not (st.made.has(chosen) or st.used.has(chosen)):
		return
	_text("%s, last ten minutes" % ItemDB.item_name(chosen), UiKit.ACCENT, 15)
	for x: Array in [["Made", st.made, UiKit.GOOD], ["Used", st.used, UiKit.WARN]]:
		if (x[1] as Dictionary).has(chosen):
			var n: Array = FactoryStats.now_and_mean(x[1][chosen])
			_bars(x[1][chosen], x[2], "%s: %.1f a minute in the last ten seconds, %.1f on the mean" % [x[0], n[0], n[1]])


## Mean power of the last ten minutes, one bar for every ten seconds.
func _energy() -> void:
	var h: Dictionary = panel.sim.stats.history
	var shown: Array = h.keys().filter(func(k: String) -> bool: return Array(h[k]).any(func(v: float) -> bool: return v > 1.0))
	if shown.is_empty():
		return
	_text("Energy, last ten minutes", UiKit.ACCENT, 15)
	for k: String in shown:
		var row: PackedFloat32Array = h[k]
		_bars(row, UiKit.GOOD if k.ends_with("made") else UiKit.WARN, "%s: %.0f W now, %.0f W at most" % [k.capitalize(), row[-1], maxf(Array(row).max(), 1.0)])


func _bars(row: PackedFloat32Array, color: Color, words: String) -> void:
	var top: float = maxf(Array(row).max(), 1.0)
	var line: HBoxContainer = HBoxContainer.new()
	_top.add_child(line)
	var bars: Control = Control.new()
	bars.custom_minimum_size = Vector2(FactoryStats.SAMPLES * 4.0, 26.0)
	bars.draw.connect(func() -> void:
		for i in row.size():
			var tall: float = 26.0 * row[i] / top
			bars.draw_rect(Rect2(i * 4.0, 26.0 - tall, 3.0, tall), color))
	line.add_child(bars)
	line.add_child(UiKit.label(words, 13))


func _text(text: String, color: Color, size_: int = 13) -> void:
	var l: Label = UiKit.label(text, size_, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.custom_minimum_size = Vector2(panel.text_width(), 0)
	_top.add_child(l)
