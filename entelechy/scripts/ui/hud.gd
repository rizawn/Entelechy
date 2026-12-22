class_name Hud
extends Control
## In-game heads-up display. It only reads state (inventory, interaction, camera) and
## forwards clicks to Interaction / Crafting.
##
## Toasts arrive through exactly one path: Main connects WorldView.toast (which re-emits
## Interaction.toast) to show_toast. bind() must not subscribe to Interaction.toast as well,
## or every message is shown twice.
##
## Placement is computed every frame by _layout() from the real panel sizes and the visible
## viewport, so panels never overlap at any window size or interface scale.

const TOAST_SECONDS: float = 3.2
const MAX_TOASTS: int = 5
const MARGIN: float = 14.0
const GAP: float = 8.0
const SLOT_MAX_W: float = 150.0
const SLOT_MIN_W: float = 96.0
const CRAFT_MAX_W: float = 430.0
const INSPECTOR_MAX_W: float = 330.0
const TOAST_MAX_W: float = 380.0
const DEBUG_FONT: int = 13


var session: GameSession = null
var interaction: Interaction = null
var rig: CameraRig = null
var debug_text_fn: Callable = Callable()

var crafting_open: bool = false
var debug_open: bool = false
## True while F3 is on but the window is too small to show the overlay without covering a panel.
var debug_suppressed: bool = false
## Test hooks: every show_toast call is counted, so duplicate delivery is detectable.
var toast_total: int = 0
var toast_log: PackedStringArray = []

var _blockers: Array[Control] = []
var _top: PanelContainer = null
var _res_label: Label = null
var _mode_label: Label = null
var _hint_label: Label = null
var _bottom: VBoxContainer = null
var _hotbar: HBoxContainer = null
var _slots: Array[Button] = []
var _slot_w: float = SLOT_MAX_W
var _prompt: Label = null
var _insp_panel: PanelContainer = null
var _insp_title: Label = null
var _insp_body: Label = null
var _toasts: VBoxContainer = null
var _toast_times: Array[float] = []
var _toast_w: float = TOAST_MAX_W
var _cross: Label = null
var _craft_panel: InventoryPanel = null
var _debug: Label = null
var _fps: Label = null
var _last_prompt: String = "\u0001"
var _last_insp: String = "\u0001"
var _clock: float = 0.0


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UiKit.theme()
	_build_top_left()
	_build_bottom()
	_build_right()
	_build_crafting()
	_cross = UiKit.label("+", 26, Color(1, 1, 1, 0.8))
	_cross.set_anchors_preset(Control.PRESET_CENTER)
	_cross.offset_left = -8.0
	_cross.offset_top = -18.0
	_cross.visible = false
	add_child(_cross)
	_debug = UiKit.label("", DEBUG_FONT, Color(0.80, 0.95, 0.80))
	_debug.clip_text = true
	_debug.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_debug.visible = false
	_debug.add_theme_stylebox_override("normal", UiKit.box(UiKit.SHADE, Color(0, 0, 0, 0), 3, 8))
	add_child(_debug)
	_fps = UiKit.label("", 14, UiKit.GOOD)
	add_child(_fps)


func _panel(variation: StringName, min_size: Vector2 = Vector2.ZERO) -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	p.custom_minimum_size = min_size
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.theme_type_variation = variation
	_blockers.append(p)
	return p


func _build_top_left() -> void:
	_top = _panel(&"HudPanel")
	add_child(_top)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	_top.add_child(vb)
	_res_label = UiKit.label("", 16)
	vb.add_child(_res_label)
	_mode_label = UiKit.label("", 13, UiKit.DIM)
	vb.add_child(_mode_label)
	_hint_label = UiKit.label(HudText.controls_hint(), 12, UiKit.DIM)
	vb.add_child(_hint_label)


func _build_bottom() -> void:
	_bottom = VBoxContainer.new()
	_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bottom.alignment = BoxContainer.ALIGNMENT_END
	add_child(_bottom)
	_prompt = UiKit.label("", 17)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.autowrap_mode = TextServer.AUTOWRAP_WORD
	_prompt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_prompt.add_theme_constant_override("shadow_offset_x", 1)
	_prompt.add_theme_constant_override("shadow_offset_y", 1)
	_bottom.add_child(_prompt)
	var p: PanelContainer = _panel(&"HudPanel")
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_bottom.add_child(p)
	_hotbar = HBoxContainer.new()
	_hotbar.add_theme_constant_override("separation", 6)
	p.add_child(_hotbar)
	for i in BuildingDB.HOTBAR.size():
		var b: Button = Button.new()
		b.toggle_mode = true
		b.theme_type_variation = &"SlotButton"
		b.custom_minimum_size = Vector2(SLOT_MAX_W, 56)
		b.focus_mode = Control.FOCUS_NONE
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 13)
		var kind: String = BuildingDB.HOTBAR[i]
		b.pressed.connect(func() -> void:
			if interaction != null:
				interaction.select_build(kind))
		_hotbar.add_child(b)
		_slots.append(b)


func _build_right() -> void:
	_toasts = VBoxContainer.new()
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts.add_theme_constant_override("separation", 4)
	add_child(_toasts)
	_insp_panel = _panel(&"InspectorPanel")
	_insp_panel.visible = false
	add_child(_insp_panel)
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_insp_panel.add_child(vb)
	_insp_title = UiKit.label("", 17, UiKit.ACCENT)
	vb.add_child(_insp_title)
	_insp_body = UiKit.label("", 14)
	_insp_body.autowrap_mode = TextServer.AUTOWRAP_WORD
	_insp_body.custom_minimum_size = Vector2(INSPECTOR_MAX_W - 30.0, 0)
	vb.add_child(_insp_body)


func _build_crafting() -> void:
	_craft_panel = InventoryPanel.new()
	_blockers.append(_craft_panel)
	_craft_panel.craft_requested.connect(craft)
	add_child(_craft_panel)


# ------------------------------------------------------------------ binding

func bind(s: GameSession, inter: Interaction, camera_rig: CameraRig, debug_fn: Callable) -> void:
	session = s
	interaction = inter
	rig = camera_rig
	debug_text_fn = debug_fn
	session.inventory.changed.connect(refresh_inventory)
	# No interaction.toast connection here: Main routes toasts via WorldView (single path).
	interaction.state_changed.connect(refresh_inventory)
	rig.mode_changed.connect(func(_fp: bool) -> void: refresh_inventory())
	refresh_inventory()


func pointer_over_ui() -> bool:
	if not visible:
		return false
	var m: Vector2 = get_viewport().get_mouse_position()
	for c: Control in _blockers:
		if c.is_visible_in_tree() and c.get_global_rect().has_point(m):
			return true
	return false


func toggle_crafting() -> void:
	crafting_open = not crafting_open
	_craft_panel.visible = crafting_open
	refresh_inventory()
	_layout()


func toggle_debug() -> void:
	debug_open = not debug_open
	_debug.visible = debug_open
	_layout()


func close_panels() -> bool:
	if crafting_open:
		toggle_crafting()
		return true
	return false


# ------------------------------------------------------------------ refresh

func refresh_inventory() -> void:
	if session == null:
		return
	var inv: Inventory = session.inventory
	_res_label.text = "Wood %d    Stone %d    Ore %d    Crushed ore %d" % [
		inv.count("wood"), inv.count("stone"), inv.count("ore"), inv.count("crushed_ore")]
	var cam: String = "First person" if rig.first_person else "Engineering camera"
	_mode_label.text = "%s  [Tab]    %s mode%s" % [cam, "Creative" if session.is_creative() else "Survival",
		"    (debug hidden: window too small)" if debug_suppressed else ""]
	_refresh_slots()
	if crafting_open:
		_craft_panel.refresh(session)


func _refresh_slots() -> void:
	var compact: bool = _slot_w < SLOT_MAX_W
	for i in _slots.size():
		var kind: String = BuildingDB.HOTBAR[i]
		var b: Button = _slots[i]
		var line2: String = "free (creative)"
		if not session.is_creative():
			line2 = "own %d" % session.inventory.count(kind)
			if not compact: # cost on its own line so the longest recipe never clips
				line2 += "\n%s" % ItemDB.cost_text(ItemDB.RECIPES[kind]["cost"])
		b.text = "%d  %s\n%s" % [i + 1, BuildingDB.display_name(kind), line2]
		b.tooltip_text = "%s: %s" % [BuildingDB.display_name(kind), ItemDB.cost_text(ItemDB.RECIPES[kind]["cost"])]
		b.set_pressed_no_signal(interaction != null and interaction.build_kind == kind)


func craft(kind: String) -> void:
	var r: Dictionary = Crafting.craft(session, kind)
	if r["ok"]:
		show_toast("Crafted %s" % ItemDB.item_name(kind), 1)
	else:
		show_toast(String(r["reason"]), 2)


func show_toast(text: String, level: int) -> void:
	toast_total += 1
	toast_log.append(text)
	if toast_log.size() > 40:
		toast_log.remove_at(0)
	var color: Color = UiKit.TEXT
	if level == 1:
		color = UiKit.GOOD
	elif level == 2:
		color = UiKit.BAD
	var l: Label = UiKit.label(text, 16, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.size_flags_horizontal = Control.SIZE_SHRINK_END
	l.add_theme_stylebox_override("normal", UiKit.box(UiKit.SHADE, Color(0, 0, 0, 0), 3, 6))
	_toasts.add_child(l)
	_toast_times.append(_clock + TOAST_SECONDS)
	while _toasts.get_child_count() > MAX_TOASTS:
		var old: Node = _toasts.get_child(0)
		_toasts.remove_child(old)
		old.queue_free()
		_toast_times.pop_front()
	_fit_toast(l)
	_layout()


func _fit_toast(l: Label) -> void:
	var font: Font = l.get_theme_font("font")
	var w: float = font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 16.0
	if w > _toast_w:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		l.custom_minimum_size = Vector2(_toast_w, 0)
		l.size_flags_horizontal = Control.SIZE_FILL
	else:
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.custom_minimum_size = Vector2.ZERO
		l.size_flags_horizontal = Control.SIZE_SHRINK_END


func _process(delta: float) -> void:
	_clock += delta
	if session == null:
		return
	while not _toast_times.is_empty() and _toast_times[0] <= _clock:
		_toast_times.pop_front()
		var old: Node = _toasts.get_child(0)
		_toasts.remove_child(old)
		old.queue_free()
	_cross.visible = rig.first_person and interaction.enabled
	if interaction.prompt != _last_prompt:
		_last_prompt = interaction.prompt
		_prompt.text = _last_prompt
	_update_inspector()
	_fps.visible = Settings.show_fps
	if Settings.show_fps:
		_fps.text = "%d FPS" % Engine.get_frames_per_second()
	_layout()


func _update_inspector() -> void:
	var insp: Dictionary = interaction.inspector
	var key: String = ""
	if not insp.is_empty():
		key = String(insp["title"]) + "\n" + "\n".join(PackedStringArray(insp["lines"]))
	if key == _last_insp:
		return
	_last_insp = key
	_insp_panel.visible = key != ""
	if key != "":
		_insp_title.text = String(insp["title"])
		_insp_body.text = "\n".join(PackedStringArray(insp["lines"]))


func inventory_panel() -> InventoryPanel:
	return _craft_panel


## Inspector text as shown (for tests and screenshots).
func inspector_text() -> String:
	return _insp_title.text + "\n" + _insp_body.text if _insp_panel.visible else ""


# ------------------------------------------------------------------ layout

func view_size() -> Vector2:
	var s: Vector2 = size
	if s.x < 1.0 or s.y < 1.0:
		s = get_viewport_rect().size
	return s


func _fit(c: Control, pos: Vector2, w: float = -1.0) -> void:
	c.size = Vector2.ZERO
	var m: Vector2 = c.get_combined_minimum_size()
	c.position = pos
	c.size = Vector2(maxf(m.x, w), m.y)


func _layout() -> void:
	var vs: Vector2 = view_size()
	var slot_w: float = clampf(floorf((vs.x - 2.0 * MARGIN - 24.0 - 6.0 * 4.0) / 5.0), SLOT_MIN_W, SLOT_MAX_W)
	if slot_w != _slot_w:
		_slot_w = slot_w
		for b: Button in _slots:
			b.custom_minimum_size = Vector2(slot_w, 56)
		if session != null:
			_refresh_slots()
	# Bottom band: prompt + hotbar, full width.
	var bw: float = vs.x - 2.0 * MARGIN
	_prompt.custom_minimum_size = Vector2(bw, 0)
	_bottom.size = Vector2.ZERO
	var bh: float = _bottom.get_combined_minimum_size().y
	_bottom.position = Vector2(MARGIN, vs.y - 10.0 - bh)
	_bottom.size = Vector2(bw, bh)
	var floor_y: float = _bottom.position.y - GAP
	# Top-left status panel.
	_fit(_top, Vector2(12, 12))
	var left_top: float = _top.position.y + _top.size.y + GAP
	# FPS, top right.
	_fit(_fps, Vector2.ZERO)
	_fps.position = Vector2(vs.x - MARGIN - _fps.size.x, 6)
	var top_right: float = _top.position.x + _top.size.x + GAP
	var status_bottom: float = _top.position.y + _top.size.y
	# Toasts sit beside the status panel when there is room, else below it.
	var toast_top: float = 34.0 if vs.x - MARGIN - top_right >= 220.0 else left_top
	# Inspector, right column, centred between the first toast row and the bottom band.
	var iw: float = minf(INSPECTOR_MAX_W, vs.x * 0.42)
	var right_limit: float = vs.x - MARGIN
	var insp_top_limit: float = toast_top + 40.0
	if vs.x - MARGIN - iw < top_right:
		insp_top_limit = maxf(insp_top_limit, left_top)
	if _insp_panel.visible:
		_insp_body.custom_minimum_size = Vector2(iw - 30.0, 0)
		_fit(_insp_panel, Vector2.ZERO, iw)
		var ih: float = _insp_panel.size.y
		var iy: float = clampf(vs.y * 0.5 - ih * 0.5, insp_top_limit, maxf(insp_top_limit, floor_y - ih))
		_insp_panel.position = Vector2(vs.x - MARGIN - _insp_panel.size.x, iy)
		right_limit = _insp_panel.position.x - GAP
	# Left column: inventory/crafting first.
	var y: float = left_top
	var craft_right: float = MARGIN
	if crafting_open:
		_craft_panel.fit(Vector2(MARGIN, y), minf(CRAFT_MAX_W, right_limit - MARGIN), floor_y - y)
		craft_right = _craft_panel.position.x + _craft_panel.size.x
		y = _craft_panel.position.y + _craft_panel.size.y + GAP
	# Toasts take the space right of whatever occupies their rows.
	var bound: float = top_right if toast_top < status_bottom else MARGIN
	if crafting_open:
		bound = maxf(bound, craft_right + GAP)
	_toast_w = minf(TOAST_MAX_W, vs.x - MARGIN - bound)
	_layout_toasts(vs, toast_top, (_insp_panel.position.y - GAP) if _insp_panel.visible else floor_y)
	if _toasts.get_child_count() > 0 and _toasts.size.y > 1.0:
		right_limit = minf(right_limit, _toasts.position.x - GAP)
	_layout_debug(y, left_top, floor_y, right_limit, craft_right)


func _layout_toasts(vs: Vector2, top: float, limit: float) -> void:
	var kids: Array[Node] = _toasts.get_children()
	for l: Node in kids:
		_fit_toast(l as Label)
	# Hide the oldest toasts that would run into the inspector or the hotbar; hide all when
	# the window is too narrow to show them beside the open panels (they stay in toast_log).
	var bottom: float = top
	var keep_from: int = kids.size()
	for i in range(kids.size() - 1, -1, -1):
		var h: float = (kids[i] as Control).get_combined_minimum_size().y + 4.0
		if bottom + h > limit or _toast_w < 120.0:
			break
		bottom += h
		keep_from = i
	for i in kids.size():
		(kids[i] as Control).visible = i >= keep_from
	_toasts.size = Vector2.ZERO
	var m: Vector2 = _toasts.get_combined_minimum_size()
	_toasts.size = Vector2(minf(maxf(m.x, 1.0), maxf(_toast_w, 1.0)), m.y if keep_from < kids.size() else 0.0)
	_toasts.position = Vector2(vs.x - MARGIN - _toasts.size.x, top)


func _layout_debug(y: float, left_top: float, floor_y: float, right_limit: float, craft_right: float) -> void:
	var was: bool = debug_suppressed
	debug_suppressed = false
	if not debug_open:
		_debug.visible = false
	else:
		var raw: String = String(debug_text_fn.call()) if debug_text_fn.is_valid() else ""
		var lines: PackedStringArray = HudText.patch_debug_text(raw).split("\n")
		var line_h: float = _debug.get_line_height() + float(_debug.get_theme_constant("line_spacing"))
		var pad: float = 14.0
		var x: float = MARGIN
		var top: float = y
		var max_w: float = right_limit - MARGIN
		if floor_y - y < 4.0 * line_h + pad and crafting_open and right_limit - craft_right - GAP >= 260.0:
			x = craft_right + GAP
			top = left_top
			max_w = right_limit - x
		var fit_lines: int = int(floorf((floor_y - top - pad) / line_h))
		if fit_lines < 4 or max_w < 200.0:
			debug_suppressed = true
			_debug.visible = false
		else:
			if lines.size() > fit_lines:
				lines.resize(fit_lines)
			var text: String = "\n".join(lines)
			var font: Font = _debug.get_theme_font("font")
			var natural: float = font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, DEBUG_FONT).x + 18.0
			_debug.text = text
			_debug.visible = true
			_debug.position = Vector2(x, top)
			_debug.size = Vector2(minf(natural, max_w), lines.size() * line_h + pad)
	if was != debug_suppressed and session != null:
		refresh_inventory()


## Global rects of every visible HUD block, for layout tests and the smoke run.
func layout_rects() -> Dictionary:
	var out: Dictionary = {}
	var named: Dictionary = {"status": _top, "bottom": _bottom, "inspector": _insp_panel,
		"inventory": _craft_panel, "debug": _debug, "fps": _fps}
	for k: String in named:
		var c: Control = named[k]
		if c.is_visible_in_tree():
			out[k] = c.get_global_rect()
	var tr: Rect2 = Rect2()
	var any: bool = false
	for t: Node in _toasts.get_children():
		var tc: Control = t as Control
		if tc.is_visible_in_tree():
			tr = tc.get_global_rect() if not any else tr.merge(tc.get_global_rect())
			any = true
	if any:
		out["toasts"] = tr
	return out
