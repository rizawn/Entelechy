class_name MainMenu
extends Control
## Title screen: Continue, New world (name, seed, mode), Worlds, Settings, Exit.

signal continue_pressed
signal new_game_pressed(world_seed: int, mode: String, world_name: String, setup: Dictionary)
signal settings_pressed
signal exit_pressed

var _continue: Button = null
var _info: Label = null
var _main_box: VBoxContainer = null
var _new_box: VBoxContainer = null
var _seed_edit: LineEdit = null
var _mode: OptionButton = null
var _about: Label = null # what the mode is
var _setup: VBoxContainer = null # what it lets one choose
var _name_edit: LineEdit = null
var worlds: WorldsList = WorldsList.new()
var version_label: Label = null
var controls: ControlsPanel = null


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UiKit.theme()
	var bg: TextureRect = TextureRect.new()
	bg.texture = load("res://visuals/textures/menu_backdrop.jpg") # captured in the game itself
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	add_child(_shade())
	var strip: MenuArt = MenuArt.make(MenuArt.Kind.STRIPES, Vector2(0, 14))
	strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	strip.offset_bottom = 14.0
	add_child(strip)
	var gear: MenuArt = MenuArt.make(MenuArt.Kind.GEAR, Vector2(330, 330))
	gear.speed = 0.12
	gear.modulate.a = 0.55
	gear.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	gear.offset_left = -150.0
	gear.offset_top = -190.0
	add_child(gear)
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	column.offset_left = 48.0
	column.offset_top = 44.0
	column.offset_right = 548.0
	column.offset_bottom = -30.0
	column.add_theme_constant_override("separation", 8)
	add_child(column)
	column.add_child(MenuArt.make(MenuArt.Kind.NAME, Vector2(MenuArt.name_width("ENTELECHY", 72.0), 72), "ENTELECHY"))
	column.add_child(UiKit.styled("YOU DON'T UNLOCK TECHNOLOGY. YOU ENGINEER IT.", &"TechLabel", 15))
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(0, 10)
	column.add_child(gap)
	var plate: PanelContainer = PanelContainer.new()
	plate.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(plate)
	var outer: VBoxContainer = VBoxContainer.new()
	outer.custom_minimum_size = Vector2(400, 0)
	plate.add_child(outer)
	_main_box = VBoxContainer.new()
	_main_box.add_theme_constant_override("separation", 8)
	outer.add_child(_main_box)
	_continue = _entry("Continue", func() -> void: continue_pressed.emit())
	_info = UiKit.label("", 14, UiKit.DIM)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD
	_main_box.add_child(_info)
	_entry("New game", _show_new)
	_entry("Worlds", show_worlds)
	_entry("Settings", func() -> void: settings_pressed.emit())
	var ctl: Button = _entry("Controls", open_controls)
	_entry("Exit", func() -> void: exit_pressed.emit())
	_build_new_box(outer)
	worlds.visible = false
	worlds.back_pressed.connect(show_main)
	outer.add_child(worlds)
	add_child(_instruments())
	controls = ControlsPanel.new()
	add_child(controls)
	controls.closed.connect(func() -> void: ctl.grab_focus())


func _entry(text: String, act: Callable) -> Button:
	var b: Button = UiKit.key(text, 400)
	b.pressed.connect(act)
	_main_box.add_child(b)
	return b


## Smoke over the picture, thick on the left where the menu stands.
func _shade() -> TextureRect:
	var g: Gradient = Gradient.new()
	g.colors = [Color(UiKit.BG, 0.97), Color(UiKit.BG, 0.72), Color(Color("3a1d0c"), 0.12), Color(UiKit.BG, 0.45)]
	g.offsets = [0.0, 0.36, 0.68, 1.0]
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = g
	tex.fill_to = Vector2(1.0, 0.12)
	var r: TextureRect = TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	return r


## The plate at the lower right: true frames a second on the dial, the version and the card that draws.
func _instruments() -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	p.offset_right = -24.0
	p.offset_bottom = -22.0
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	p.add_child(row)
	var dial: MenuArt = MenuArt.make(MenuArt.Kind.GAUGE, Vector2(92, 92), "FPS")
	row.add_child(dial)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(vb)
	version_label = UiKit.label(UiKit.version_text(), 14)
	vb.add_child(version_label)
	vb.add_child(UiKit.styled(UiKit.card_text(), &"TechLabel"))
	if UiKit.card_hint() != "":
		var hint: Label = UiKit.label(UiKit.card_hint(), 12, UiKit.WARN)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD
		hint.custom_minimum_size = Vector2(330, 0)
		vb.add_child(hint)
	var beat: Timer = Timer.new()
	beat.wait_time = 0.25
	beat.autostart = true
	beat.timeout.connect(func() -> void: dial.show_value(lerpf(dial.value, Engine.get_frames_per_second() / 120.0, 0.5)))
	p.add_child(beat)
	return p


func open_controls() -> void:
	controls.open()


func info_text() -> String:
	return _info.text


## The real Continue button (tests press it so the disabled state is honoured).
func continue_button() -> Button:
	return _continue


func _build_new_box(parent: Control) -> void:
	_new_box = VBoxContainer.new()
	_new_box.add_theme_constant_override("separation", 10)
	_new_box.visible = false
	parent.add_child(_new_box)
	_new_box.add_child(UiKit.title("New game"))
	var two: GridContainer = GridContainer.new() # side by side, so that the longest page fits a small window
	two.columns = 2
	two.add_theme_constant_override("h_separation", 12)
	_new_box.add_child(two)
	two.add_child(UiKit.label("Name", 14, UiKit.DIM))
	two.add_child(UiKit.label("World seed: number or any text", 14, UiKit.DIM))
	_name_edit = LineEdit.new()
	_name_edit.custom_minimum_size = Vector2(214, 36)
	_name_edit.max_length = GameSession.NAME_MAX
	_name_edit.placeholder_text = "World"
	two.add_child(_name_edit)
	_seed_edit = LineEdit.new()
	_seed_edit.custom_minimum_size = Vector2(214, 36)
	_seed_edit.max_length = 24
	_seed_edit.placeholder_text = "random"
	two.add_child(_seed_edit)
	_new_box.add_child(UiKit.label("Mode", 14, UiKit.DIM))
	_mode = OptionButton.new()
	for m: String in WorldRules.NAMES:
		_mode.add_item(WorldRules.NAMES[m])
	_mode.item_selected.connect(func(_n: int) -> void: _show_mode())
	_new_box.add_child(_mode)
	_about = UiKit.label("", 13, UiKit.DIM)
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_about.custom_minimum_size = Vector2(440, 0)
	_new_box.add_child(_about)
	_setup = VBoxContainer.new()
	_new_box.add_child(_setup)
	_show_mode()
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_new_box.add_child(row)
	var go: Button = UiKit.button("Start", 150)
	go.theme_type_variation = &"AccentButton"
	go.pressed.connect(_start_new)
	row.add_child(go)
	var back: Button = UiKit.button("Back", 150)
	back.pressed.connect(show_main)
	row.add_child(back)


## info: {state: "none"|"ok"|"damaged", seed, mode, minutes, backup: bool, error}
func set_save_info(info: Dictionary) -> void:
	var state: String = String(info.get("state", "none"))
	_continue.disabled = state != "ok"
	match state:
		"ok":
			var bits: String = "%s: seed %d, %s, %d min played" % [String(info["name"]), int(info["seed"]), WorldRules.title(info["mode"]).to_lower(), int(info["minutes"])]
			if bool(info.get("backup", false)):
				bits += ". Recovered from the backup file"
			_info.text = bits
			_info.add_theme_color_override("font_color", UiKit.DIM)
		"damaged":
			_info.text = "The last world is damaged and cannot be loaded. Look under Worlds or start a new game."
			_info.add_theme_color_override("font_color", UiKit.BAD)
		_:
			_info.text = "No saved game yet"
			_info.add_theme_color_override("font_color", UiKit.DIM)


func show_worlds() -> void:
	_main_box.visible = false
	worlds.refresh()
	worlds.visible = true


func show_main() -> void:
	_new_box.visible = false
	worlds.visible = false
	_main_box.visible = true
	if not _continue.disabled:
		_continue.grab_focus()


func _show_new() -> void:
	_main_box.visible = false
	_new_box.visible = true
	_name_edit.grab_focus()


func mode_now() -> String:
	return WorldRules.NAMES.keys()[_mode.selected]


## The list of challenges, or one line for every rule.
func _show_mode() -> void:
	_about.text = WorldRules.TEXTS[mode_now()]
	InventoryPanel.clear(_setup)
	if mode_now() == GameSession.MODE_CHALLENGE:
		_choice("Challenge", "id", Challenges.LIST.values().map(func(c: Dictionary) -> String: return c["name"]), Challenges.LIST.keys(), 0).item_selected.connect(func(n: int) -> void: _about.text = Challenges.LIST.values()[n]["text"])
		_about.text = Challenges.LIST.values()[0]["text"]
	if mode_now() == GameSession.MODE_CUSTOM:
		for k: String in WorldRules.OPTIONS:
			var o: Array = WorldRules.OPTIONS[k]
			_choice(o[0], k, (o[1] as Dictionary).values(), (o[1] as Dictionary).keys(), (o[1] as Dictionary).keys().find(o[2]))


func _choice(text: String, key: String, words: Array, values: Array, now: int) -> OptionButton:
	var row: HBoxContainer = HBoxContainer.new()
	_setup.add_child(row)
	var l: Label = UiKit.label(text, 14, UiKit.DIM)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var o: OptionButton = OptionButton.new()
	for w: String in words:
		o.add_item(w)
	o.select(now)
	o.set_meta("key", key)
	o.set_meta("values", values)
	row.add_child(o)
	return o


func setup_now() -> Dictionary:
	var out: Dictionary = {}
	for row: Node in _setup.get_children():
		var o: OptionButton = row.get_child(1)
		out[o.get_meta("key")] = o.get_meta("values")[o.selected]
	return out


## Digits become the seed itself; any other text is hashed so the same words give the same world.
static func parse_seed(text: String, rng: RandomNumberGenerator) -> int:
	var t: String = text.strip_edges()
	if t == "":
		return int(rng.randi() % 1_000_000_000)
	if t.is_valid_int() and t.length() <= 12:
		return clampi(absi(t.to_int()), 0, GameSession.SEED_MAX)
	return absi(t.hash()) % 1_000_000_000


func _start_new() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	var called: String = _name_edit.text.strip_edges()
	new_game_pressed.emit(parse_seed(_seed_edit.text, rng), mode_now(), called if called != "" else "World", setup_now())
