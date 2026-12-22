class_name ControlsPanel
extends Control
## Read-only controls reference, built from InputSetup so it can never drift from the real
## bindings. Opened from the main menu and the pause menu; Esc or Close hides it and the
## Esc press is consumed so it never also resumes or pauses the game.

signal closed

var _close: Button = null
var _rows: GridContainer = null


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UiKit.theme()
	visible = false
	var parts: Array = UiKit.centered_panel(560)
	var root: Control = parts[0]
	var vb: VBoxContainer = parts[1]
	add_child(root)
	UiKit.dim_background(self, 0.7)
	vb.add_child(UiKit.label("Controls", 26, UiKit.ACCENT))
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(520, 300)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	_rows = GridContainer.new()
	_rows.columns = 2
	_rows.add_theme_constant_override("h_separation", 18)
	_rows.add_theme_constant_override("v_separation", 4)
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_rows)
	for row: Array in InputSetup.controls_list():
		var keys: Label = UiKit.label(String(row[1]), 15, UiKit.ACCENT)
		keys.custom_minimum_size = Vector2(170, 0)
		keys.autowrap_mode = TextServer.AUTOWRAP_WORD
		_rows.add_child(keys)
		var what: Label = UiKit.label(String(row[0]), 15)
		what.autowrap_mode = TextServer.AUTOWRAP_WORD
		what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		what.custom_minimum_size = Vector2(300, 0)
		_rows.add_child(what)
	vb.add_child(UiKit.label("Esc closes any open panel before it pauses the game.", 13, UiKit.DIM))
	_close = UiKit.button("Close")
	_close.pressed.connect(close)
	vb.add_child(_close)


func row_count() -> int:
	return _rows.get_child_count() / 2


func open() -> void:
	visible = true
	if _close.is_inside_tree():
		_close.grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var esc: bool = false
	if InputMap.has_action(&"pause"):
		esc = event.is_action_pressed(&"pause")
	elif event is InputEventKey:
		var k: InputEventKey = event
		esc = k.pressed and not k.echo and k.physical_keycode == KEY_ESCAPE
	if esc:
		close()
		get_viewport().set_input_as_handled()
