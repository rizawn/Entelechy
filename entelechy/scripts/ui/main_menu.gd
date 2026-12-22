class_name MainMenu
extends Control
## Title screen: Continue, New Game (seed + mode), Settings, Exit.

signal continue_pressed
signal new_game_pressed(world_seed: int, mode: String)
signal settings_pressed
signal exit_pressed

var _continue: Button = null
var _info: Label = null
var _main_box: VBoxContainer = null
var _new_box: VBoxContainer = null
var _seed_edit: LineEdit = null
var _mode: OptionButton = null
var _overwrite_note: Label = null
var _has_save_file: bool = false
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
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(UiKit.BG.darkened(0.25), 0.88)
	shade.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	shade.offset_right = 500.0
	add_child(shade)
	var strip: ColorRect = ColorRect.new()
	strip.color = Color(UiKit.ACCENT, 0.9)
	strip.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	strip.custom_minimum_size = Vector2(6, 0)
	strip.offset_right = 6.0
	add_child(strip)
	var cc: CenterContainer = CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	cc.offset_right = 500.0
	add_child(cc)
	var outer: VBoxContainer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", 14)
	cc.add_child(outer)
	outer.add_child(UiKit.label("ENTELECHY", 56, UiKit.ACCENT))
	outer.add_child(UiKit.label("Build machines. Turn the crank. Crush the ore.", 16, UiKit.DIM))
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(0, 18)
	outer.add_child(gap)
	_main_box = VBoxContainer.new()
	_main_box.add_theme_constant_override("separation", 10)
	outer.add_child(_main_box)
	_continue = UiKit.button("Continue")
	_continue.pressed.connect(func() -> void: continue_pressed.emit())
	_main_box.add_child(_continue)
	_info = UiKit.label("", 14, UiKit.DIM)
	_main_box.add_child(_info)
	var ng: Button = UiKit.button("New Game")
	ng.pressed.connect(_show_new)
	_main_box.add_child(ng)
	var st: Button = UiKit.button("Settings")
	st.pressed.connect(func() -> void: settings_pressed.emit())
	_main_box.add_child(st)
	var ctl: Button = UiKit.button("Controls")
	ctl.pressed.connect(open_controls)
	_main_box.add_child(ctl)
	var ex: Button = UiKit.button("Exit")
	ex.pressed.connect(func() -> void: exit_pressed.emit())
	_main_box.add_child(ex)
	_build_new_box(outer)
	version_label = UiKit.label(UiKit.version_text(), 13)
	version_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	version_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	version_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	version_label.offset_right = -14.0
	version_label.offset_bottom = -10.0
	add_child(version_label)
	controls = ControlsPanel.new()
	add_child(controls)
	controls.closed.connect(func() -> void: ctl.grab_focus())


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
	_new_box.add_child(UiKit.label("New game", 22))
	_new_box.add_child(UiKit.label("World seed (number or any text, empty = random)", 14, UiKit.DIM))
	_seed_edit = LineEdit.new()
	_seed_edit.custom_minimum_size = Vector2(320, 36)
	_seed_edit.max_length = 24
	_seed_edit.placeholder_text = "random"
	_new_box.add_child(_seed_edit)
	_new_box.add_child(UiKit.label("Mode", 14, UiKit.DIM))
	_mode = OptionButton.new()
	_mode.add_item("Survival: gather and craft everything", 0)
	_mode.add_item("Creative: machines cost nothing", 1)
	_new_box.add_child(_mode)
	_overwrite_note = UiKit.label("A saved game exists. It is only replaced when you save the new world.", 13, UiKit.ACCENT)
	_overwrite_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	_overwrite_note.custom_minimum_size = Vector2(320, 0)
	_new_box.add_child(_overwrite_note)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_new_box.add_child(row)
	var go: Button = UiKit.button("Start", 150)
	go.pressed.connect(_start_new)
	row.add_child(go)
	var back: Button = UiKit.button("Back", 150)
	back.pressed.connect(show_main)
	row.add_child(back)


## info: {state: "none"|"ok"|"damaged", seed, mode, minutes, backup: bool, error}
func set_save_info(info: Dictionary) -> void:
	var state: String = String(info.get("state", "none"))
	_has_save_file = state != "none"
	_continue.disabled = state != "ok"
	match state:
		"ok":
			var bits: String = "Seed %d, %s mode, %d min played" % [
				int(info["seed"]), String(info["mode"]), int(info["minutes"])]
			if bool(info.get("backup", false)):
				bits += ". Recovered from the backup file"
			_info.text = bits
			_info.add_theme_color_override("font_color", UiKit.DIM)
		"damaged":
			_info.text = "The saved game is damaged and cannot be loaded. Start a new game."
			_info.add_theme_color_override("font_color", UiKit.BAD)
		_:
			_info.text = "No saved game yet"
			_info.add_theme_color_override("font_color", UiKit.DIM)
	_overwrite_note.visible = _has_save_file


func show_main() -> void:
	_new_box.visible = false
	_main_box.visible = true
	if not _continue.disabled:
		_continue.grab_focus()


func _show_new() -> void:
	_main_box.visible = false
	_new_box.visible = true
	_seed_edit.grab_focus()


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
	var mode: String = GameSession.MODE_CREATIVE if _mode.selected == 1 else GameSession.MODE_SURVIVAL
	new_game_pressed.emit(parse_seed(_seed_edit.text, rng), mode)
