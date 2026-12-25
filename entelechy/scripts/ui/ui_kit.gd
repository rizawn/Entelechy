class_name UiKit
extends RefCounted
## Dark industrial theme and small control factories. If Prism supplies res://visuals/theme.tres
## it is used instead of the built-in theme (layout code does not depend on either).

const THEME_PATH: String = "res://visuals/theme.tres"

## Palette: identical to the colours baked into res://visuals/theme.tres, so labels that
## override their colour in code stay consistent with themed controls (checked by visual_check).
const BG: Color = Color("171411")
const PANEL: Color = Color("2a2521")
const PANEL_HI: Color = Color("3a332d")
const PANEL_LO: Color = Color("1d1916")
const EDGE: Color = Color("5d4d40")
const TEXT: Color = Color("efe6d8")
const DIM: Color = Color("bfb19e")
const TEXT_OFF: Color = Color("938677")
const ACCENT: Color = Color("e2893a") # rust and glowing iron
const ACCENT_HI: Color = Color("f6b25e")
const TECH: Color = Color("7fd0c8") # the glass of an instrument
const ON_ACCENT: Color = Color("17110b")
const GOOD: Color = Color("7cc47f")
const WARN: Color = Color("e6b04a")
const BAD: Color = Color("f07a6a")
const SHADE: Color = Color(0.06, 0.07, 0.08, 0.78)

static var _theme: Theme = null
static var theme_source: String = ""


## "Entelechy 0.1.0  |  Godot 4.x.y-stable" from the project settings and the running engine.
static func version_text() -> String:
	var v: String = String(ProjectSettings.get_setting("application/config/version", ""))
	var app: String = String(ProjectSettings.get_setting("application/config/name", "Entelechy"))
	var e: Dictionary = Engine.get_version_info()
	var engine: String = "Godot %d.%d.%d-%s" % [int(e["major"]), int(e["minor"]), int(e["patch"]), String(e["status"])]
	return "%s %s  |  %s" % [app, v if v != "" else "dev", engine]


## WCAG relative-luminance contrast ratio between two opaque colours.
static func contrast(a: Color, b: Color) -> float:
	var la: float = _luminance(a)
	var lb: float = _luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


static func _luminance(c: Color) -> float:
	return 0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b)


static func _lin(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)


static func theme() -> Theme:
	if _theme != null:
		return _theme
	if ResourceLoader.exists(THEME_PATH):
		var res: Resource = load(THEME_PATH)
		if res is Theme:
			_theme = res
			theme_source = THEME_PATH
			return _theme
		AppLog.warn("ui", "%s is not a Theme, using the built-in theme" % THEME_PATH)
	_theme = _build()
	theme_source = "built-in"
	return _theme


static func box(color: Color, border: Color = EDGE, radius: int = 3, margin: int = 8) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin * 0.6
	s.content_margin_bottom = margin * 0.6
	return s


static func _build() -> Theme:
	var t: Theme = Theme.new()
	t.default_font_size = 16
	for ctrl in ["Label", "CheckBox", "Button", "LineEdit", "OptionButton", "ItemList"]:
		t.set_color("font_color", ctrl, TEXT)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", Color.WHITE)
	t.set_color("font_disabled_color", "Button", TEXT_OFF)
	t.set_stylebox("normal", "Button", box(PANEL_HI, EDGE, 3, 12))
	t.set_stylebox("hover", "Button", box(PANEL_HI.lightened(0.08), ACCENT, 3, 12))
	t.set_stylebox("pressed", "Button", box(Color(0.32, 0.24, 0.12), ACCENT, 3, 12))
	t.set_stylebox("disabled", "Button", box(PANEL_LO, EDGE.darkened(0.3), 3, 12))
	t.set_stylebox("focus", "Button", box(Color(0, 0, 0, 0), ACCENT, 3, 12))
	t.set_stylebox("panel", "PanelContainer", box(PANEL, EDGE, 4, 12))
	t.set_stylebox("panel", "Panel", box(PANEL, EDGE, 4, 12))
	t.set_stylebox("normal", "LineEdit", box(PANEL_LO, EDGE, 3, 8))
	for state: String in ["normal", "read_only"]: # a text of a program is read against nothing but its ground
		t.set_stylebox(state, "CodeEdit", box(Color(PANEL_LO, 0.97), EDGE, 3, 8))
	t.set_stylebox("focus", "CodeEdit", box(Color(PANEL_LO, 0.0), ACCENT, 3, 8))
	t.set_color("font_readonly_color", "CodeEdit", TEXT)
	t.set_stylebox("focus", "LineEdit", box(PANEL_LO, ACCENT, 3, 8))
	t.set_stylebox("normal", "OptionButton", box(PANEL_HI, EDGE, 3, 10))
	t.set_stylebox("hover", "OptionButton", box(PANEL_HI.lightened(0.08), ACCENT, 3, 10))
	t.set_stylebox("pressed", "OptionButton", box(PANEL_HI.lightened(0.08), ACCENT, 3, 10))
	return t


static func label(text: String, size: int = 16, color: Color = TEXT) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## A line in the narrow letters of the theme, see bake_theme.gd: HeaderLabel, TechLabel, ...
static func styled(text: String, variation: StringName, size: int = 0) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.theme_type_variation = variation
	if size > 0:
		l.add_theme_font_size_override("font_size", size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Title of a menu: the words, and below them the stripes of a danger zone.
static func title(text: String) -> VBoxContainer:
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	vb.add_child(styled(text.to_upper(), &"HeaderLabel", 30))
	vb.add_child(MenuArt.make(MenuArt.Kind.STRIPES, Vector2(0, 8)))
	return vb


## A large key of a menu.
static func key(text: String, min_width: float = 300.0) -> Button:
	var b: Button = button(text, min_width)
	b.theme_type_variation = &"MenuKey"
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 46.0
	return b


## Which card draws the game, and what to do when it is the slower one of the PC.
static func card_text() -> String:
	return "%s, %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_current_rendering_driver_name().capitalize()] if DisplayServer.get_name() != "headless" else "no picture"


static func card_hint() -> String:
	if RenderingServer.get_video_adapter_type() != RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU:
		return ""
	return "This is the graphics unit inside the processor. If the PC also has a graphics card, the game did not get it: install the driver of the card again, or choose the card for Entelechy in the graphics settings of Windows."


static func button(text: String, min_width: float = 220.0) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_width, 40)
	b.focus_mode = Control.FOCUS_ALL
	return b


static func centered_panel(width: float) -> Array:
	## Returns [root Control (full rect), VBoxContainer inside a centred PanelContainer].
	var root: Control = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = theme()
	var cc: CenterContainer = CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(cc)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(width, 0)
	cc.add_child(panel)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	panel.add_child(vb)
	return [root, vb]


static func dim_background(root: Control, alpha: float = 0.55) -> void:
	var r: ColorRect = ColorRect.new()
	r.color = Color(0.03, 0.04, 0.05, alpha)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(r)
	root.move_child(r, 0)
