extends SceneTree
## Makes the look of the interface: worn steel plates with rivets, rust along the edges, lamps for switches.
## Every picture is drawn here by arithmetic, nothing is taken from anywhere. Run it, then import:
##   Godot --headless --path entelechy -s res://visuals/source/bake_theme.gd

const OUT: String = "res://visuals/textures/ui/"
const RUST: Color = Color("8f4a20")
const RUST_DARK: Color = Color("4f2914")
const M: int = 24 # border of a plate that is not repeated
const P: int = 384 # what is repeated inside, wide enough that the eye does not see it

var _grain: Image = null
var _blot: Image = null


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	_grain = _noise(7, 0.09, 2)
	_blot = _noise(21, 0.017, 5)
	_plate("plate", M, UiKit.PANEL, 0.55, true, 7)
	_plate("plate_dark", M, UiKit.PANEL_LO, 0.4, false, 5)
	_plate("key", 12, UiKit.PANEL_HI, 0.35, false, 4)
	_plate("key_hover", 12, UiKit.PANEL_HI.lightened(0.09), 0.3, false, 4, UiKit.ACCENT)
	_plate("key_down", 12, Color("3d2614"), 0.3, false, 4, UiKit.ACCENT, true)
	_plate("key_off", 12, UiKit.PANEL_LO, 0.15, false, 4)
	_plate("hot", 12, UiKit.ACCENT.darkened(0.04), 0.3, false, 4)
	_plate("hot_hover", 12, UiKit.ACCENT.lightened(0.12), 0.2, false, 4)
	_plate("hot_down", 12, UiKit.ACCENT.darkened(0.3), 0.3, false, 4, Color.TRANSPARENT, true)
	_paint()
	_switch("switch_on", true)
	_switch("switch_off", false)
	_knob("knob", UiKit.PANEL_HI.lightened(0.35))
	_knob("knob_hot", UiKit.ACCENT.lightened(0.1))
	_theme()
	quit()


func _noise(noise_seed: int, frequency: float, octaves: int) -> Image:
	var n: FastNoiseLite = FastNoiseLite.new()
	n.seed = noise_seed
	n.frequency = frequency
	n.fractal_octaves = octaves
	return n.get_seamless_image(P, P)


func _at(im: Image, x: int, y: int) -> float:
	return im.get_pixel(posmod(x, P), posmod(y, P)).r - 0.5


## A plate with cut corners. `lit` is a lamp strip along its left edge, `sunk` turns the light round.
func _plate(called: String, m: int, base: Color, rust: float, rivets: bool, cut: int, lit: Color = Color.TRANSPARENT, sunk: bool = false) -> void:
	var w: int = P + 2 * m
	var im: Image = Image.create_empty(w, w, false, Image.FORMAT_RGBA8)
	for y in w:
		for x in w:
			var side: int = mini(mini(x, w - 1 - x), mini(y, w - 1 - y))
			var corner: int = mini(x, w - 1 - x) + mini(y, w - 1 - y) - cut
			if corner < 0:
				continue
			var edge: int = mini(side, corner)
			var c: Color = base * (1.0 + 0.22 * _at(_grain, x / 5, y) + 0.12 * _at(_blot, x, y))
			var near: float = clampf(1.0 - edge / float(m), 0.0, 1.0)
			var r: float = smoothstep(0.16, 0.6, _at(_blot, x + 40, y + 17) * 0.75 + near * near * 0.62) * rust
			c = c.lerp(RUST.lerp(RUST_DARK, 0.5 + _at(_grain, y, x)), r)
			var up: bool = (y < w - 1 - y if mini(y, w - 1 - y) <= mini(x, w - 1 - x) else x < w - 1 - x) != sunk
			if edge == 0:
				c = Color("0c0a08")
			elif edge <= 2:
				c = c.lightened(0.2 if edge == 1 else 0.1) if up else c.darkened(0.45 if edge == 1 else 0.25)
			if lit.a > 0.0 and x >= 3 and x <= 5 and side >= 3:
				c = lit
			c.a = 1.0
			im.set_pixel(x, y, c)
	if rivets:
		for v: Vector2i in [Vector2i(13, 13), Vector2i(w - 14, 13), Vector2i(13, w - 14), Vector2i(w - 14, w - 14)]:
			_rivet(im, v, 4.5, base.lightened(0.12))
	im.save_png(ProjectSettings.globalize_path(OUT + called + ".png"))


func _rivet(im: Image, v: Vector2i, r: float, c: Color) -> void:
	for y in range(-6, 8):
		for x in range(-6, 8):
			var d: float = Vector2(x, y).length()
			var p: Vector2i = v + Vector2i(x, y)
			if d > r:
				var s: float = clampf(r + 2.0 - Vector2(x - 1, y - 1).length(), 0.0, 1.0) * 0.55
				im.set_pixelv(p, im.get_pixelv(p).darkened(s))
			else:
				var light: float = (-x - y) / (r * 2.0)
				im.set_pixelv(p, (c.lightened(light * 0.5) if light > 0.0 else c.darkened(-light * 0.6)).lerp(RUST, 0.25))


## Old paint on iron, it can be laid side by side without a seam: the letters of the name are cut from it.
func _paint() -> void:
	var im: Image = Image.create_empty(P, P, false, Image.FORMAT_RGBA8)
	for y in P:
		for x in P:
			var c: Color = Color("e8903c") * (1.0 + 0.2 * _at(_grain, x / 5, y) + 0.25 * _at(_blot, x, y))
			c = c.lerp(RUST_DARK, smoothstep(0.1, 0.34, _at(_blot, x + 11, y + 50) + 0.3 * _at(_grain, x, y)) * 0.85)
			c.a = 1.0
			im.set_pixel(x, y, c)
	im.save_png(ProjectSettings.globalize_path(OUT + "paint.png"))


func _switch(called: String, on: bool) -> void:
	var im: Image = Image.create_empty(40, 22, false, Image.FORMAT_RGBA8)
	for y in 22:
		for x in 40:
			var side: int = mini(mini(x, 39 - x), mini(y, 21 - y))
			im.set_pixel(x, y, Color("0c0a08") if side == 0 else UiKit.EDGE if side == 1 else (Color("4a2c12") if on else UiKit.PANEL_LO))
	var from: int = 21 if on else 4
	for y in range(4, 18):
		for x in range(from, from + 15):
			var side: int = mini(mini(x - from, from + 14 - x), mini(y - 4, 17 - y))
			var c: Color = UiKit.ACCENT if on else UiKit.TEXT_OFF
			im.set_pixel(x, y, c.lightened(0.25) if side == 0 and y < 11 else c.darkened(0.3) if side == 0 else c.darkened(0.25 if (x - from) in [5, 7, 9] else 0.0))
	im.save_png(ProjectSettings.globalize_path(OUT + called + ".png"))


func _knob(called: String, c: Color) -> void:
	var im: Image = Image.create_empty(16, 24, false, Image.FORMAT_RGBA8)
	for y in 24:
		for x in 16:
			var side: int = mini(mini(x, 15 - x), mini(y, 23 - y))
			im.set_pixel(x, y, Color("0c0a08") if side == 0 else c.lightened(0.25) if side == 1 and (y < 12 or x < 8) else c.darkened(0.3) if side == 1 or x in [6, 9] and y in range(6, 18) else c)
	im.save_png(ProjectSettings.globalize_path(OUT + called + ".png"))


# ---------------------------------------------------------------- the theme

func _tex(called: String) -> Texture2D:
	if not ResourceLoader.exists(OUT + called + ".png"):
		push_error("import the pictures first, then run this again")
		return null
	return load(OUT + called + ".png")


func _skin(called: String, m: int, pad_x: float, pad_y: float) -> StyleBoxTexture:
	var s: StyleBoxTexture = StyleBoxTexture.new()
	s.texture = _tex(called)
	s.set_texture_margin_all(m)
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	return s


func _flat(c: Color, edge: Color, width: int = 1, pad: float = 8.0) -> StyleBoxFlat:
	var s: StyleBoxFlat = UiKit.box(c, edge, 0, int(pad))
	s.set_content_margin_all(pad)
	s.set_border_width_all(width)
	return s


func _theme() -> void:
	var t: Theme = Theme.new()
	var body: SystemFont = SystemFont.new()
	body.font_names = ["Bahnschrift", "Segoe UI", "Noto Sans", "DejaVu Sans", "Arial"]
	var head: SystemFont = SystemFont.new()
	head.font_names = ["Bahnschrift", "Arial Narrow", "Segoe UI", "Noto Sans", "DejaVu Sans"]
	head.font_weight = 700
	head.font_stretch = 75
	var mono: SystemFont = SystemFont.new()
	mono.font_names = ["Consolas", "Cascadia Mono", "DejaVu Sans Mono", "Courier New", "monospace"]
	t.default_font = body
	t.default_font_size = 18
	var hollow: StyleBoxFlat = _flat(Color(0, 0, 0, 0), UiKit.ACCENT, 2)
	hollow.draw_center = false
	for kind: String in ["Button", "OptionButton", "MenuButton"]:
		t.set_stylebox("normal", kind, _skin("key", 12, 12, 8))
		t.set_stylebox("hover", kind, _skin("key_hover", 12, 12, 8))
		t.set_stylebox("pressed", kind, _skin("key_down", 12, 12, 8))
		t.set_stylebox("disabled", kind, _skin("key_off", 12, 12, 8))
		t.set_stylebox("focus", kind, hollow)
		t.set_color("font_color", kind, UiKit.TEXT)
		t.set_color("font_hover_color", kind, Color.WHITE)
		t.set_color("font_focus_color", kind, UiKit.TEXT)
		t.set_color("font_pressed_color", kind, UiKit.ACCENT_HI)
		t.set_color("font_disabled_color", kind, UiKit.TEXT_OFF)
	t.set_type_variation("AccentButton", "Button")
	t.set_stylebox("normal", "AccentButton", _skin("hot", 12, 12, 8))
	t.set_stylebox("hover", "AccentButton", _skin("hot_hover", 12, 12, 8))
	t.set_stylebox("pressed", "AccentButton", _skin("hot_down", 12, 12, 8))
	for c: String in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color"]:
		t.set_color(c, "AccentButton", UiKit.ON_ACCENT)
	t.set_type_variation("SlotButton", "Button")
	t.set_font_size("font_size", "SlotButton", 15)
	t.set_stylebox("normal", "SlotButton", _flat(UiKit.PANEL_HI, UiKit.EDGE, 1, 6))
	t.set_stylebox("hover", "SlotButton", _flat(UiKit.PANEL_HI.lightened(0.08), UiKit.ACCENT, 1, 6))
	t.set_stylebox("pressed", "SlotButton", _flat(Color("3d2614"), UiKit.ACCENT_HI, 2, 6))
	t.set_type_variation("MenuKey", "Button")
	t.set_font("font", "MenuKey", head)
	t.set_font_size("font_size", "MenuKey", 23)
	for s: Array in [["normal", "key"], ["hover", "key_hover"], ["pressed", "key_down"], ["disabled", "key_off"]]:
		t.set_stylebox(s[0], "MenuKey", _skin(s[1], 12, 20, 9))
	for v: Array in [["HeaderLabel", UiKit.ACCENT, 24, head], ["CaptionLabel", UiKit.DIM, 14, null], ["ReadoutLabel", UiKit.TEXT, 20, mono], ["TechLabel", UiKit.TECH, 13, mono],
			["GoodLabel", UiKit.GOOD, 0, null], ["WarnLabel", UiKit.WARN, 0, null], ["BadLabel", UiKit.BAD, 0, null]]:
		t.set_type_variation(v[0], "Label")
		t.set_color("font_color", v[0], v[1])
		if v[2] > 0:
			t.set_font_size("font_size", v[0], v[2])
		if v[3] != null:
			t.set_font("font", v[0], v[3])
	t.set_color("font_color", "Label", UiKit.TEXT)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0))
	for kind: String in ["CheckBox", "CheckButton"]:
		for c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			t.set_color(c, kind, UiKit.TEXT)
		t.set_stylebox("focus", kind, hollow)
		for s: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
			t.set_stylebox(s, kind, _flat(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 4))
		t.set_icon("checked", kind, _tex("switch_on"))
		t.set_icon("unchecked", kind, _tex("switch_off"))
		t.set_constant("h_separation", kind, 10)
	t.set_stylebox("panel", "PanelContainer", _skin("plate", M, 26, 22))
	t.set_stylebox("panel", "Panel", _skin("plate", M, 26, 22))
	t.set_type_variation("InsetPanel", "PanelContainer")
	t.set_stylebox("panel", "InsetPanel", _skin("plate_dark", M, 12, 10))
	for v: Array in [["HudPanel", Color(UiKit.BG, 0.9), UiKit.EDGE], ["InspectorPanel", Color(UiKit.BG, 0.88), UiKit.EDGE], ["InspectorPanelActive", Color(UiKit.BG, 0.92), UiKit.ACCENT]]:
		var s: StyleBoxFlat = _flat(v[1], v[2], 1, 10)
		s.border_width_left = 4
		s.corner_radius_top_right = 8
		s.corner_radius_bottom_right = 2
		s.corner_detail = 1
		t.set_type_variation(v[0], "PanelContainer")
		t.set_stylebox("panel", v[0], s)
	t.set_stylebox("normal", "LineEdit", _flat(UiKit.PANEL_LO, UiKit.EDGE))
	t.set_stylebox("focus", "LineEdit", _flat(UiKit.PANEL_LO, UiKit.ACCENT))
	t.set_stylebox("read_only", "LineEdit", _flat(UiKit.BG, UiKit.EDGE.darkened(0.3)))
	t.set_color("font_color", "LineEdit", UiKit.TEXT)
	t.set_color("font_placeholder_color", "LineEdit", UiKit.TEXT_OFF)
	t.set_color("caret_color", "LineEdit", UiKit.ACCENT_HI)
	t.set_color("selection_color", "LineEdit", Color(UiKit.ACCENT, 0.35))
	for state: String in ["normal", "read_only"]: # the text of a program is read before nothing but its ground
		t.set_stylebox(state, "CodeEdit", _flat(UiKit.PANEL_LO, UiKit.EDGE))
	t.set_stylebox("focus", "CodeEdit", _flat(Color(0, 0, 0, 0), UiKit.ACCENT))
	t.set_color("font_readonly_color", "CodeEdit", UiKit.TEXT)
	for kind: String in ["HSlider", "VSlider"]:
		t.set_stylebox("slider", kind, _flat(UiKit.PANEL_LO, UiKit.EDGE, 1, 4))
		t.set_stylebox("grabber_area", kind, _flat(UiKit.ACCENT.darkened(0.35), UiKit.EDGE, 1, 4))
		t.set_stylebox("grabber_area_highlight", kind, _flat(UiKit.ACCENT.darkened(0.1), UiKit.EDGE, 1, 4))
	t.set_icon("grabber", "HSlider", _tex("knob"))
	t.set_icon("grabber_highlight", "HSlider", _tex("knob_hot"))
	t.set_stylebox("background", "ProgressBar", _flat(UiKit.PANEL_LO, UiKit.EDGE, 1, 4))
	t.set_stylebox("fill", "ProgressBar", _flat(UiKit.ACCENT.darkened(0.25), UiKit.ACCENT, 1, 4))
	t.set_color("font_color", "ProgressBar", UiKit.TEXT)
	t.set_color("font_outline_color", "ProgressBar", UiKit.BG)
	t.set_constant("outline_size", "ProgressBar", 4)
	t.set_stylebox("panel", "TabContainer", _skin("plate_dark", M, 14, 12))
	t.set_stylebox("tab_selected", "TabContainer", _skin("key_down", 12, 14, 8))
	t.set_stylebox("tab_hovered", "TabContainer", _skin("key_hover", 12, 14, 8))
	t.set_stylebox("tab_unselected", "TabContainer", _skin("key_off", 12, 14, 8))
	t.set_stylebox("tab_focus", "TabContainer", hollow)
	t.set_color("font_selected_color", "TabContainer", UiKit.ACCENT_HI)
	t.set_color("font_hovered_color", "TabContainer", UiKit.TEXT)
	t.set_color("font_unselected_color", "TabContainer", UiKit.DIM)
	t.set_stylebox("panel", "ItemList", _flat(UiKit.PANEL_LO, UiKit.EDGE))
	t.set_stylebox("focus", "ItemList", hollow)
	t.set_stylebox("hovered", "ItemList", _flat(UiKit.PANEL_HI, UiKit.EDGE, 0, 4))
	t.set_stylebox("selected", "ItemList", _flat(Color("3d2614"), UiKit.ACCENT, 1, 4))
	t.set_stylebox("selected_focus", "ItemList", _flat(Color("3d2614"), UiKit.ACCENT_HI, 1, 4))
	for c: String in ["font_color", "font_hovered_color", "font_selected_color"]:
		t.set_color(c, "ItemList", UiKit.TEXT)
	t.set_stylebox("panel", "PopupMenu", _flat(UiKit.PANEL_LO, UiKit.ACCENT.darkened(0.3)))
	t.set_stylebox("hover", "PopupMenu", _flat(Color("3d2614"), UiKit.ACCENT, 0, 4))
	t.set_color("font_color", "PopupMenu", UiKit.TEXT)
	t.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	t.set_color("font_disabled_color", "PopupMenu", UiKit.TEXT_OFF)
	t.set_stylebox("panel", "TooltipPanel", _flat(UiKit.BG, UiKit.ACCENT.darkened(0.2)))
	t.set_color("font_color", "TooltipLabel", UiKit.TEXT)
	var bar: StyleBoxFlat = _flat(UiKit.PANEL_LO, UiKit.EDGE.darkened(0.3), 1, 4)
	for kind: String in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", kind, bar)
		t.set_stylebox("grabber", kind, _flat(UiKit.EDGE, UiKit.EDGE.lightened(0.2), 1, 4))
		t.set_stylebox("grabber_highlight", kind, _flat(UiKit.ACCENT.darkened(0.2), UiKit.ACCENT, 1, 4))
		t.set_stylebox("grabber_pressed", kind, _flat(UiKit.ACCENT, UiKit.ACCENT_HI, 1, 4))
	var line: StyleBoxLine = StyleBoxLine.new()
	line.color = UiKit.EDGE
	line.thickness = 2
	t.set_stylebox("separator", "HSeparator", line)
	t.set_constant("separation", "HSeparator", 10)
	for g: Array in [["GridContainer", "h_separation", 6], ["GridContainer", "v_separation", 6], ["HBoxContainer", "separation", 8], ["VBoxContainer", "separation", 6]]:
		t.set_constant(g[1], g[0], g[2])
	if _tex("plate") != null:
		print("theme saved: ", error_string(ResourceSaver.save(t, UiKit.THEME_PATH)))
