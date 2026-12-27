class_name SettingsMenu
extends Control
## Settings: the pages on the left, their rows on the right, below them what the row under the mouse does.
## Every control edits Settings live; closing saves them.

signal closed

const LEVELS: PackedStringArray = ["Low", "Medium", "High", "Ultra"]
const PAGES: PackedStringArray = ["Graphics", "Display", "Camera", "Sound", "Help on screen", "Controls"]
const ABOUT: String = "Point at a setting to read what it does. Changes show at once and are kept when you close this page."
const NOTES: Dictionary = {
	"preset": "Sets everything on this page together. Laptop is for graphics inside the processor and starts with a limit of %d frames a second." % Settings.LAPTOP_FPS,
	"render_distance": "How many chunks of land of 32 m are built in full around you. Costs processor, memory and graphics.",
	"render_scale": "Below 1 the world is drawn smaller and enlarged (FSR 1): the strongest help for a slow graphics card on a large screen. The interface stays sharp.",
	"antialiasing": "Smooths edges. TAA also calms grass and wires, MSAA costs the most.",
	"shadow_quality": "Sharpness of shadows. From High on their edges grow softer with distance, which costs a slow graphics card a lot.",
	"shadow_distance": "How far from you things still throw shadows.",
	"terrain_detail": "Up to what distance land and machines keep their fine shape.",
	"vegetation_density": "How much grass and small plants grow. Trees stay, they are wood.",
	"vegetation_distance": "How far away grass is still drawn.",
	"texture_quality": "Sharpness of surfaces. Costs graphics memory.",
	"ambient_occlusion": "Soft dark in corners and under machines.",
	"global_illumination": "Light thrown back by lit surfaces. SDFGI is heavy even for a fast card.",
	"reflections": "Mirrored surroundings on water and metal. Off also makes water much cheaper.",
	"atmosphere": "Haze and light in the air. Volumetric shows beams of light.",
	"glow": "Light spreads a little around bright things. Costs about as much as smoothing edges.",
	"resolution": "Size of the window when it does not fill the screen.",
	"fullscreen": "Fills the whole screen.",
	"vsync": "Waits for the screen, so no picture is torn, and the card does not run faster than it has to.",
	"fps_limit": "Upper bound of frames a second. 60 keeps a PC cool and quiet.",
	"brightness": "Brightness of the world, not of the interface.",
	"ui_scale": "Size of all text and panels.",
	"show_fps": "Frames a second in a corner of the screen. F3 shows the full measurement: frame times, processor, graphics, simulation.",
	"show_goals": "The goals of the present stage at the edge of the screen.",
	"electrical_help": "On: advice on cables and short readings. Off: engineering figures.",
	"mouse_sensitivity": "How far the view turns when the mouse moves.",
	"fov": "Angle of view in degrees. A wide one shows more and bends the edges.",
	"camera_motion": "The head moves while you walk and land. Turn it off if that makes you dizzy.",
	"volume_master": "Everything together.",
	"volume_ambience": "Wind, birds and water.",
	"volume_machines": "Gears, belts, steam and motors.",
	"volume_effects": "Your steps and tools.",
	"volume_interface": "Clicks of buttons and messages.",
}

var _pages: Dictionary = {} # name -> ScrollContainer
var _keys: Dictionary = {} # name -> Button
var _note: Label = null
## Preset-controlled widgets: key -> Callable that shows the current Settings value.
var _refresh: Dictionary = {}


func _init() -> void:
	var parts: Array = UiKit.centered_panel(1020)
	var root: Control = parts[0]
	var vb: VBoxContainer = parts[1]
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UiKit.theme()
	add_child(root)
	UiKit.dim_background(self, 0.7)
	vb.add_child(UiKit.title("Settings"))
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	vb.add_child(row)
	var nav: VBoxContainer = VBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	row.add_child(nav)
	var inset: PanelContainer = PanelContainer.new()
	inset.theme_type_variation = &"InsetPanel"
	inset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inset.custom_minimum_size = Vector2(0, 430)
	row.add_child(inset)
	for page: String in PAGES:
		var b: Button = UiKit.key(page, 210)
		b.toggle_mode = true
		b.pressed.connect(show_page.bind(page))
		nav.add_child(b)
		_keys[page] = b
		var scroll: ScrollContainer = ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		inset.add_child(scroll)
		_pages[page] = scroll
		var box: VBoxContainer = VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_theme_constant_override("separation", 4)
		scroll.add_child(box)
		_fill(page, box)
	_note = UiKit.label(ABOUT, 14, UiKit.DIM)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	_note.custom_minimum_size = Vector2(0, 40)
	_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	vb.add_child(_note)
	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	bar.alignment = BoxContainer.ALIGNMENT_END
	vb.add_child(bar)
	var reset: Button = UiKit.button("Reset to defaults", 190)
	reset.pressed.connect(_reset)
	bar.add_child(reset)
	var done: Button = UiKit.button("Done", 160)
	done.theme_type_variation = &"AccentButton"
	done.pressed.connect(close)
	bar.add_child(done)
	show_page(PAGES[0])


func show_page(page: String) -> void:
	for p: String in PAGES:
		(_pages[p] as Control).visible = p == page
		(_keys[p] as Button).set_pressed_no_signal(p == page)
	_note.text = ABOUT


func _fill(page: String, t: VBoxContainer) -> void:
	match page:
		"Graphics":
			_choice(t, "Quality preset", "preset", Settings.PRESET_NAMES)
			_number(t, "Render scale", "render_scale", 0.05, "%.2f")
			_number(t, "Render distance", "render_distance", 1.0, "%d")
			_choice(t, "Terrain and model detail", "terrain_detail", LEVELS)
			_choice(t, "Texture quality", "texture_quality", ["Low", "Medium", "High"])
			_choice(t, "Anti-aliasing", "antialiasing", ["Off", "FXAA", "TAA", "TAA + MSAA 2x"])
			_head(t, "Light and shadow")
			_choice(t, "Shadow quality", "shadow_quality", LEVELS)
			_number(t, "Shadow distance (m)", "shadow_distance", 5.0, "%d")
			_choice(t, "Ambient occlusion", "ambient_occlusion", ["Off", "Medium", "High"])
			_choice(t, "Indirect light", "global_illumination", ["Off", "Screen space", "SDFGI (heavy)"])
			_choice(t, "Reflections", "reflections", ["Off", "Medium", "High"])
			_choice(t, "Atmosphere", "atmosphere", ["Simple haze", "Aerial perspective", "Volumetric"])
			_toggle(t, "Glow", "glow")
			_head(t, "Plants")
			_number(t, "Vegetation density", "vegetation_density", 0.05, "%.2f")
			_number(t, "Vegetation distance (m)", "vegetation_distance", 5.0, "%d")
		"Display":
			var sizes: PackedStringArray = ["Current window"]
			for r: Vector2i in Settings.RESOLUTIONS.slice(1):
				sizes.append("%d x %d" % [r.x, r.y])
			_choice(t, "Window size", "resolution", sizes)
			_toggle(t, "Fullscreen", "fullscreen")
			_toggle(t, "Vertical sync", "vsync")
			_choice(t, "Frame rate limit", "fps_limit", Array(Settings.FPS_STEPS).map(func(n: int) -> String: return "%d" % n if n > 0 else "None"), Settings.FPS_STEPS)
			_number(t, "Brightness", "brightness", 0.05, "%.2f")
			_number(t, "Interface scale", "ui_scale", 0.05, "%.2f")
			var quiet: Button = UiKit.button("Quiet: low graphics at 45 frames a second", 360)
			quiet.pressed.connect(func() -> void:
				Settings.fps_limit = 45
				_changed("preset", 0))
			t.add_child(quiet)
			_head(t, "Graphics card in use")
			t.add_child(UiKit.styled(UiKit.card_text(), &"TechLabel", 15))
			if UiKit.card_hint() != "":
				var hint: Label = UiKit.label(UiKit.card_hint(), 14, UiKit.WARN)
				hint.autowrap_mode = TextServer.AUTOWRAP_WORD
				t.add_child(hint)
		"Camera":
			_number(t, "Mouse sensitivity", "mouse_sensitivity", 0.05, "%.2f")
			_number(t, "Field of view", "fov", 1.0, "%d")
			_toggle(t, "Camera motion while walking", "camera_motion")
		"Sound":
			_number(t, "Volume", "volume_master", 0.05, "%.2f")
			_number(t, "Wind, birds and water", "volume_ambience", 0.05, "%.2f")
			_number(t, "Machines", "volume_machines", 0.05, "%.2f")
			_number(t, "Steps and tools", "volume_effects", 0.05, "%.2f")
			_number(t, "Interface", "volume_interface", 0.05, "%.2f")
		"Help on screen":
			_toggle(t, "Show current goals", "show_goals")
			_toggle(t, "Electrical help", "electrical_help")
			_toggle(t, "Show FPS counter", "show_fps")
		"Controls":
			for r: Array in InputSetup.controls_list():
				var keys: Label = UiKit.styled(String(r[1]), &"TechLabel", 15)
				keys.autowrap_mode = TextServer.AUTOWRAP_WORD
				keys.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_row(t, String(r[0]), "").add_child(keys)


func _head(parent: Control, text: String) -> void:
	parent.add_child(UiKit.styled(text.to_upper(), &"HeaderLabel", 18))


## A line of a page: its name on the left, room for the control on the right.
func _row(parent: Control, text: String, key: String) -> HBoxContainer:
	var strip: PanelContainer = PanelContainer.new()
	strip.add_theme_stylebox_override("panel", UiKit.box(Color(UiKit.PANEL_HI, 0.35), Color(0, 0, 0, 0), 0, 10))
	parent.add_child(strip)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	strip.add_child(row)
	var name_label: Label = UiKit.label(text, 16)
	name_label.custom_minimum_size = Vector2(290, 30)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_label)
	if NOTES.has(key):
		strip.mouse_entered.connect(func() -> void: _note.text = NOTES[key])
	return row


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


func _put(row: HBoxContainer, c: Control, key: String) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	c.focus_entered.connect(func() -> void: _note.text = NOTES.get(key, ABOUT))
	row.add_child(c)


func _number(parent: Control, text: String, key: String, step: float, fmt: String) -> void:
	var whole: bool = Settings.value(key) is int
	var row: HBoxContainer = _row(parent, text, key)
	var slider: HSlider = HSlider.new()
	slider.min_value = Settings.SCHEMA[key][1]
	slider.max_value = Settings.SCHEMA[key][2]
	slider.step = step
	slider.value = Settings.value(key)
	slider.custom_minimum_size = Vector2(230, 26)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_put(row, slider, key)
	var val: Label = UiKit.styled(fmt % Settings.value(key), &"ReadoutLabel", 17)
	val.custom_minimum_size = Vector2(58, 0)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(val)
	slider.value_changed.connect(func(v: float) -> void:
		val.text = fmt % v
		_changed(key, int(v) if whole else v))
	_refresh[key] = func() -> void:
		slider.set_value_no_signal(Settings.value(key))
		val.text = fmt % Settings.value(key)


func _choice(parent: Control, text: String, key: String, options: PackedStringArray, values: PackedInt32Array = []) -> void:
	var pick: OptionButton = OptionButton.new()
	pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for o: String in options:
		pick.add_item(o)
	var show: Callable = func() -> void: pick.selected = Settings.value(key) if values.is_empty() else values.find(Settings.value(key))
	show.call()
	pick.item_selected.connect(func(i: int) -> void: _changed(key, i if values.is_empty() else values[i]))
	_put(_row(parent, text, key), pick, key)
	_refresh[key] = show


func _toggle(parent: Control, text: String, key: String) -> void:
	var cb: CheckBox = CheckBox.new()
	cb.button_pressed = Settings.value(key)
	cb.toggled.connect(func(on: bool) -> void: _changed(key, on))
	_put(_row(parent, text, key), cb, key)
	_refresh[key] = func() -> void: cb.set_pressed_no_signal(Settings.value(key))


func _reset() -> void:
	Settings.reset_defaults()
	Settings.fit_card()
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
