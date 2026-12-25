class_name SettingsMenu
extends Control
## Settings dialog. Every control edits Settings live; closing saves them.

signal closed


const LEVELS: PackedStringArray = ["Low", "Medium", "High", "Ultra"]

var _tabs: TabContainer = null
## Preset-controlled widgets: key -> Callable that shows the current Settings value.
var _refresh: Dictionary = {}


func _init() -> void:
	var parts: Array = UiKit.centered_panel(620)
	var root: Control = parts[0]
	var vb: VBoxContainer = parts[1]
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UiKit.theme()
	add_child(root)
	UiKit.dim_background(self, 0.7)
	vb.add_child(UiKit.label("Settings", 26, UiKit.ACCENT))
	_tabs = TabContainer.new()
	_tabs.custom_minimum_size = Vector2(0, 430)
	vb.add_child(_tabs)
	_graphics_tab()
	_display_tab()
	_game_tab()
	_controls_tab()
	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	vb.add_child(bar)
	var reset: Button = UiKit.button("Reset to defaults", 180)
	reset.pressed.connect(_reset)
	bar.add_child(reset)
	var done: Button = UiKit.button("Done", 140)
	done.pressed.connect(close)
	bar.add_child(done)


func _tab(title: String) -> VBoxContainer:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 7)
	scroll.add_child(box)
	return box


func _graphics_tab() -> void:
	var t: VBoxContainer = _tab("Graphics")
	_choice(t, "Quality preset", "preset", Settings.PRESET_NAMES)
	_number(t, "Render distance (32 m chunks)", "render_distance", 1.0, "%d")
	_number(t, "Render scale", "render_scale", 0.05, "%.2f")
	_choice(t, "Anti-aliasing", "antialiasing", ["Off", "FXAA", "TAA", "TAA + MSAA 2x"])
	_choice(t, "Shadow quality", "shadow_quality", LEVELS)
	_number(t, "Shadow distance (m)", "shadow_distance", 5.0, "%d")
	_choice(t, "Terrain and model detail", "terrain_detail", LEVELS)
	_number(t, "Vegetation density", "vegetation_density", 0.05, "%.2f")
	_number(t, "Vegetation distance (m)", "vegetation_distance", 5.0, "%d")
	_choice(t, "Texture quality", "texture_quality", ["Low", "Medium", "High"])
	_choice(t, "Ambient occlusion", "ambient_occlusion", ["Off", "Medium", "High"])
	_choice(t, "Indirect light", "global_illumination", ["Off", "Screen space", "SDFGI (heavy)"])
	_choice(t, "Reflections", "reflections", ["Off", "Medium", "High"])
	_choice(t, "Atmosphere", "atmosphere", ["Simple haze", "Aerial perspective", "Volumetric"])


func _display_tab() -> void:
	var t: VBoxContainer = _tab("Display")
	var sizes: PackedStringArray = ["Current window"]
	for r: Vector2i in Settings.RESOLUTIONS.slice(1):
		sizes.append("%d x %d" % [r.x, r.y])
	_choice(t, "Window size", "resolution", sizes)
	_toggle(t, "Fullscreen", "fullscreen")
	_toggle(t, "Vertical sync", "vsync")
	_choice(t, "Frame rate limit", "fps_limit", Array(Settings.FPS_STEPS).map(func(n: int) -> String: return "%d" % n if n > 0 else "None"), Settings.FPS_STEPS)
	var quiet: Button = InventoryPanel.small_button("Quiet: low graphics at 45 frames a second", func() -> void:
		Settings.fps_limit = 45
		_changed("preset", 0))
	t.add_child(quiet)
	_number(t, "Brightness", "brightness", 0.05, "%.2f")
	_number(t, "Interface scale", "ui_scale", 0.05, "%.2f")
	_toggle(t, "Show FPS counter", "show_fps")
	_toggle(t, "Show current goals", "show_goals")
	_toggle(t, "Electrical help: advice on cables, short readings (off: engineering figures)", "electrical_help")


func _game_tab() -> void:
	var t: VBoxContainer = _tab("Camera and sound")
	_number(t, "Mouse sensitivity", "mouse_sensitivity", 0.05, "%.2f")
	_number(t, "Field of view", "fov", 1.0, "%d")
	_toggle(t, "Camera motion while walking (turn off for reduced motion)", "camera_motion")
	_number(t, "Volume", "volume_master", 0.05, "%.2f")
	_number(t, "Wind, birds and water", "volume_ambience", 0.05, "%.2f")
	_number(t, "Machines", "volume_machines", 0.05, "%.2f")
	_number(t, "Steps and tools", "volume_effects", 0.05, "%.2f")
	_number(t, "Interface", "volume_interface", 0.05, "%.2f")


func _controls_tab() -> void:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	_tab("Controls").add_child(grid)
	for row: Array in InputSetup.controls_list():
		grid.add_child(UiKit.label(String(row[0]), 14, UiKit.DIM))
		grid.add_child(UiKit.label(String(row[1]), 14))


func _changed(key: String, v: Variant) -> void:
	if key == "preset":
		Settings.apply_preset(v)
		for other: String in _refresh:
			(_refresh[other] as Callable).call()
	else:
		Settings.assign(key, v)
		if Settings.PRESETS.has(key) and Settings.preset != Settings.CUSTOM:
			Settings.preset = Settings.CUSTOM
			(_refresh["preset"] as Callable).call()
	Settings.apply(get_window())


func _number(parent: Control, text: String, key: String, step: float, fmt: String) -> void:
	var whole: bool = Settings.value(key) is int
	var slider: HSlider = _add_slider(parent, text, Settings.SCHEMA[key][1], Settings.SCHEMA[key][2], step,
		Settings.value(key), func(v: float) -> void: _changed(key, int(v) if whole else v), fmt)
	_refresh[key] = func() -> void:
		slider.set_value_no_signal(Settings.value(key))
		(slider.get_meta("label") as Label).text = fmt % Settings.value(key)


func _choice(parent: Control, text: String, key: String, options: PackedStringArray, values: PackedInt32Array = []) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	var name_label: Label = UiKit.label(text, 15)
	name_label.custom_minimum_size = Vector2(250, 0)
	row.add_child(name_label)
	var pick: OptionButton = OptionButton.new()
	pick.custom_minimum_size = Vector2(200, 26)
	for o: String in options:
		pick.add_item(o)
	var show: Callable = func() -> void: pick.selected = Settings.value(key) if values.is_empty() else values.find(Settings.value(key))
	show.call()
	pick.item_selected.connect(func(i: int) -> void: _changed(key, i if values.is_empty() else values[i]))
	row.add_child(pick)
	_refresh[key] = show


func _toggle(parent: Control, text: String, key: String) -> void:
	_add_check(parent, text, Settings.value(key), func(on: bool) -> void: _changed(key, on))


func _add_slider(parent: Control, text: String, lo: float, hi: float, step: float, value: float,
		on_change: Callable, fmt: String) -> HSlider:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	var name_label: Label = UiKit.label(text, 15)
	name_label.custom_minimum_size = Vector2(250, 0)
	row.add_child(name_label)
	var slider: HSlider = HSlider.new()
	slider.min_value = lo
	slider.max_value = hi
	slider.step = step
	slider.value = value
	slider.custom_minimum_size = Vector2(180, 24)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(slider)
	var val: Label = UiKit.label(fmt % value, 15, UiKit.ACCENT)
	val.custom_minimum_size = Vector2(50, 0)
	row.add_child(val)
	slider.set_meta("label", val)
	slider.value_changed.connect(func(v: float) -> void:
		val.text = fmt % v
		on_change.call(v))
	return slider


func _add_check(parent: Control, text: String, value: bool, on_toggle: Callable) -> void:
	var cb: CheckBox = CheckBox.new()
	cb.text = text
	cb.button_pressed = value
	cb.toggled.connect(func(on: bool) -> void: on_toggle.call(on))
	parent.add_child(cb)


func _reset() -> void:
	Settings.reset_defaults()
	Settings.apply(get_window())
	var parent: Node = get_parent()
	var again: SettingsMenu = SettingsMenu.new()
	again.closed.connect(func() -> void: closed.emit())
	parent.add_child(again)
	queue_free()


func close() -> void:
	Settings.save_to()
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and visible:
		close()
		get_viewport().set_input_as_handled()
