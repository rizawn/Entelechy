class_name WaveView
extends Control
## The screen of a waveform analyzer: volts and amperes over 40 milliseconds, as the circuit has them now.

signal toggled(open: bool)

var world: WorldView = null
var cell: Vector2i = Vector2i.ZERO
var _text: Label = UiKit.label("", 15)
var _screen: Control = Control.new()


func _init(w: WorldView) -> void:
	world = w
	visible = false
	theme = UiKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var box: PanelContainer = PanelContainer.new()
	add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	var col: VBoxContainer = VBoxContainer.new()
	box.add_child(col)
	col.add_child(UiKit.label("Waveform analyzer", 17, UiKit.ACCENT))
	_screen.custom_minimum_size = Vector2(560, 260)
	_screen.draw.connect(_plot)
	col.add_child(_screen)
	col.add_child(_text)
	col.add_child(InventoryPanel.small_button("Leave", close))


func open(at: Vector2i) -> void:
	cell = at
	visible = true
	toggled.emit(true)


func close() -> void:
	if visible:
		visible = false
		toggled.emit(false)


func _input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and event.physical_keycode in [KEY_ESCAPE, KEY_E, KEY_TAB]:
		close()
		get_viewport().set_input_as_handled()


func _part() -> CircuitNet.Part:
	return world.sim.plant.current.by_cell.get(cell)


func _process(_delta: float) -> void:
	if not visible:
		return
	var p: CircuitNet.Part = _part()
	if not world.session.buildings.has(cell):
		close()
		return
	if p == null or p.zone == null or p.volts < 0.1:
		_text.text = "No voltage. Tie it into a line."
	elif not p.zone.ac:
		_text.text = "Direct current: %.1f V, %.2f A" % [p.volts, p.amps]
	else:
		var turn: float = rad_to_deg(p.lag)
		_text.text = "%.1f Hz   %.0f V   %.2f A   power factor %.2f%s" % [p.zone.hz, p.volts, p.amps, absf(cos(p.lag)) if p.amps > 0.001 else 1.0,
			"" if absf(turn) < 2.0 or p.amps < 0.001 else "   the current runs %.0f degrees %s" % [absf(turn), "behind" if turn < 0.0 else "ahead"]]
	_screen.queue_redraw()


## Height of a curve, -1..1, at a moment of the 40 ms.
static func sample(hz: float, lag: float, t: float) -> float:
	return sin(TAU * hz * t + lag) if hz > 0.0 else 0.7


func _plot() -> void:
	var s: Vector2 = _screen.size
	_screen.draw_rect(Rect2(Vector2.ZERO, s), Color(0.05, 0.09, 0.08))
	for i in range(1, 8):
		_screen.draw_line(Vector2(s.x * i / 8.0, 0), Vector2(s.x * i / 8.0, s.y), Color(0.3, 0.45, 0.4, 0.35))
	_screen.draw_line(Vector2(0, s.y * 0.5), Vector2(s.x, s.y * 0.5), Color(0.4, 0.6, 0.5, 0.7))
	var p: CircuitNet.Part = _part()
	if p == null or p.zone == null or p.volts < 0.1:
		return
	var hz: float = p.zone.hz if p.zone.ac else 0.0
	for curve: Array in [[0.0, 0.85, Color(1.0, 0.82, 0.3), "V"], [p.lag, 0.55 if p.amps > 0.001 else 0.0, Color(0.4, 0.85, 1.0), "A"]]:
		var line: PackedVector2Array = []
		for x in 281:
			line.append(Vector2(s.x * x / 280.0, s.y * 0.5 * (1.0 - float(curve[1]) * sample(hz, curve[0], x / 280.0 * 0.04))))
		_screen.draw_polyline(line, curve[2], 2.0, true)
		_screen.draw_string(get_theme_default_font(), Vector2(8 if curve[3] == "V" else 30, 20), curve[3], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, curve[2])
