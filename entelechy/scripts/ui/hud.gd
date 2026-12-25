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

## A panel that needs the mouse pointer opened or closed.
signal panel_toggled(open: bool)
signal world_event(sound: String)

const MARGIN: float = 14.0
const GAP: float = 8.0
const CRAFT_MAX_W: float = 780.0
const QUEST_W: float = 330.0
const INSPECTOR_MAX_W: float = 330.0
const DEBUG_FONT: int = 13


var session: GameSession = null
var interaction: Interaction = null
var rig: CameraRig = null
var debug_text_fn: Callable = Callable()
var views: MachineViews = null # whose lines the bar above the hotbar chooses

var crafting_open: bool = false
var debug_open: bool = false
## True while F3 is on but the window is too small to show the overlay without covering a panel.
var debug_suppressed: bool = false
## Test hooks: every show_toast call is counted, so duplicate delivery is detectable.
var toast_total: int = 0
var toast_log: PackedStringArray = []

var _blockers: Array[Control] = []
var _top: PanelContainer = null
var _lines: HFlowContainer = HFlowContainer.new()
var _lines_of: int = 0
var _picked: Label = null # name of the item just selected
var _picked_time: float = 0.0
var _last_pick: String = "\u0001"
var _carry_icon: TextureRect = null
var _mode_label: Label = null
var _hint_label: Label = null
var _bottom: VBoxContainer = null
var _hotbar: Hotbar = null
var _quest: PanelContainer = null
var _quest_text: Label = null
var _quest_clock: float = 0.0
var _graph: InspectorGraph = null
var _prompt: Label = null
var _insp_panel: PanelContainer = null
var _insp_title: Label = null
var _insp_body: Label = null
var _toasts: ToastList = null
var _cross: Label = null
var _craft_panel: InventoryPanel = null
var _debug: Label = null
var _fps: Label = null
var _last_prompt: String = "\u0001"
var _last_insp: String = "\u0001"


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
	_picked = UiKit.label("", 15, UiKit.ACCENT)
	_picked.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_picked.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_bottom.add_child(_picked)
	_lines.alignment = FlowContainer.ALIGNMENT_CENTER
	_lines.visible = false
	_blockers.append(_lines)
	_bottom.add_child(_lines)
	var p: PanelContainer = _panel(&"HudPanel")
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_bottom.add_child(p)
	_hotbar = Hotbar.new()
	p.add_child(_hotbar)
	for slot: ItemSlot in _hotbar.slots:
		slot.hit.connect(_on_slot)
	_quest = _panel(&"HudPanel")
	add_child(_quest)
	_quest_text = UiKit.label("", 13)
	_quest_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	_quest_text.custom_minimum_size = Vector2(QUEST_W - 28.0, 0)
	_quest.add_child(_quest_text)


func _build_right() -> void:
	_toasts = ToastList.new()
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
	_graph = InspectorGraph.new()
	vb.add_child(_graph)


func _build_crafting() -> void:
	_craft_panel = InventoryPanel.new()
	_blockers.append(_craft_panel)
	_craft_panel.craft_requested.connect(craft)
	_craft_panel.close_requested.connect(close_panels)
	_craft_panel.templates_asked.connect(func() -> void:
		close_panels()
		interaction.board_opened.emit(_craft_panel.machine))
	_craft_panel.said.connect(func(text: String) -> void: show_toast(text, 2))
	add_child(_craft_panel)
	_carry_icon = Icons.rect("wood", 46)
	_carry_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_carry_icon.z_index = 10
	_carry_icon.visible = false
	add_child(_carry_icon)


# ------------------------------------------------------------------ binding

func bind(s: GameSession, inter: Interaction, camera_rig: CameraRig, debug_fn: Callable) -> void:
	session = s
	interaction = inter
	rig = camera_rig
	debug_text_fn = debug_fn
	_graph.sim = interaction.sim
	_craft_panel.sim = interaction.sim
	_craft_panel.plan_use = interaction.plans
	_craft_panel.site_use = interaction.site
	interaction.fixture_opened.connect(func(cell: Variant) -> void:
		(_craft_panel.pages["Fixtures"] as FixturesTab).cell = cell
		open_tab("Fixtures"))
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
	if not crafting_open:
		_craft_panel.closed()
	_craft_panel.benches = interaction.benches() if interaction != null else []
	_craft_panel.visible = crafting_open
	refresh_inventory()
	_layout()
	panel_toggled.emit(crafting_open)


## Opens the panel on a tab; the same key closes it again.
func open_tab(tab: String) -> void:
	if crafting_open and _craft_panel.tab == tab:
		toggle_crafting()
		return
	_craft_panel.show_tab(tab)
	if not crafting_open:
		toggle_crafting()


func open_crate(cell: Vector2i) -> void:
	_craft_panel.crate = cell
	open_tab("Storage")


func open_machine(cell: Vector2i) -> void:
	_craft_panel.machine = cell
	open_tab("Machine")


func _on_slot(slot: ItemSlot, event: InputEventMouseButton) -> void:
	if crafting_open:
		_craft_panel.slot_hit(slot, event)
	else:
		interaction.select_slot(slot.address[1])


## Tab and Esc close the panel even while a search field has the focus.
func _input(event: InputEvent) -> void:
	if crafting_open and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_TAB, KEY_ESCAPE]:
		close_panels()
		get_viewport().set_input_as_handled()


## While the panel is open a number key swaps the slot under the pointer into the hotbar.
func _unhandled_input(event: InputEvent) -> void:
	if not crafting_open or session == null:
		return
	for i in Hotbar.COUNT:
		if event.is_action_pressed("hotbar_%d" % (i + 1)):
			_craft_panel.assign_hovered(i)
			get_viewport().set_input_as_handled()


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
	var cam: String = "First person" if rig.first_person else "Engineering camera"
	_mode_label.text = "%s  [V]    %s%s" % [cam, WorldRules.title(session.mode) + (": nothing here leaves this world" if session.mode == GameSession.MODE_LAB else ""),
		"    (debug hidden: window too small)" if debug_suppressed else ""]
	_refresh_slots()
	if crafting_open:
		_craft_panel.refresh(session)


func _refresh_slots() -> void:
	var from: Array = _craft_panel.carry.get("from", [""])
	_hotbar.refresh(session, interaction.selected, from[1] if from[0] == "inv" else null)
	var id: String = session.quick_id(interaction.selected)
	var pick: String = "%d:%s" % [interaction.selected, id]
	if pick != _last_pick:
		_last_pick = pick
		_picked.text = ItemDB.item_name(id) if id != "" else " "
		_picked_time = 2.0


## Crafts up to `times` runs of a recipe and says once what came of it.
func craft(recipe: String, times: int = 1) -> void:
	var made: int = 0
	var r: Dictionary = {}
	while made < times:
		r = Crafting.craft(session, recipe, interaction.benches())
		if not r["ok"]:
			break
		made += 1
	if made > 0:
		var id: String = RecipeDB.product(recipe)
		show_toast("Crafted %d %s" % [made * int(RecipeDB.RECIPES[recipe]["out"][id]), ItemDB.item_name(id).to_lower()], 1)
		world_event.emit("craft")
	else:
		show_toast(String(r["reason"]), 2)


func show_toast(text: String, level: int) -> void:
	toast_total += 1
	toast_log.append(text)
	if toast_log.size() > 40:
		toast_log.remove_at(0)
	_toasts.push(text, level)
	_layout()


func _process(delta: float) -> void:
	if session == null:
		return
	_cross.visible = rig.first_person and interaction.enabled
	if interaction.prompt != _last_prompt:
		_last_prompt = interaction.prompt
		_prompt.text = _last_prompt
	_update_inspector()
	_picked_time -= delta
	_picked.modulate.a = clampf(_picked_time * 2.0, 0.0, 1.0)
	_carry_icon.visible = crafting_open and not _craft_panel.carry.is_empty()
	if _carry_icon.visible:
		_carry_icon.texture = Icons.of(_craft_panel.carry["id"])
		_carry_icon.size = Vector2(46, 46)
		_carry_icon.position = get_local_mouse_position() - Vector2(23, 23)
	_quest_clock -= delta
	if _quest_clock <= 0.0:
		_quest_clock = 0.25
		_quest_text.text = HudText.quest_text(session, interaction.sim)
	_fps.visible = Settings.show_fps
	if Settings.show_fps:
		_fps.text = "%d FPS" % Engine.get_frames_per_second()
	_layout()


func _update_inspector() -> void:
	var insp: Dictionary = interaction.inspector
	var key: String = ""
	if not insp.is_empty():
		key = String(insp["title"]) + "\n" + "\n".join(PackedStringArray(insp["lines"]))
	_graph.visible = bool(insp.get("graph", false))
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


## Which lines are shown (N): a key for each of them, as long as any are.
func _choose_lines() -> void:
	if views == null or views.overlay == _lines_of:
		return
	_lines_of = views.overlay
	_lines.visible = _lines_of > 0
	InventoryPanel.clear(_lines)
	for n in range(1, MachineViews.OVERLAYS.size() + 1) if _lines_of > 0 else []:
		var b: Button = InventoryPanel.small_button(MachineViews.OVERLAYS[n] if n < MachineViews.OVERLAYS.size() else "Hide", func() -> void: views.choose_overlay(n % MachineViews.OVERLAYS.size()))
		b.toggle_mode = true
		b.button_pressed = n == _lines_of
		b.add_theme_font_size_override("font_size", 12)
		_lines.add_child(b)


func _layout() -> void:
	_choose_lines()
	var vs: Vector2 = view_size()
	_hotbar.fit_width(vs.x - 2.0 * MARGIN - 28.0)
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
	# An open inventory wins on a view too narrow for both.
	_insp_panel.visible = _last_insp != "" and not (crafting_open and vs.x - iw - 2.0 * MARGIN - GAP < _craft_panel.get_combined_minimum_size().x)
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
	# The goal tracker sits below the status panel while nothing else needs that place.
	_quest.visible = Settings.show_goals and not crafting_open and session != null and not session.is_creative()
	if _quest.visible:
		var qw: float = minf(QUEST_W, right_limit - MARGIN)
		_quest_text.custom_minimum_size = Vector2(qw - 28.0, 0)
		_fit(_quest, Vector2(12, y), qw)
		_quest.visible = qw >= 200.0 and y + _quest.size.y <= floor_y
		if _quest.visible:
			y += _quest.size.y + GAP
	# Toasts take the space right of whatever occupies their rows.
	var bound: float = top_right if toast_top < status_bottom else MARGIN
	if crafting_open:
		bound = maxf(bound, craft_right + GAP)
	_toasts.arrange(vs.x - MARGIN, minf(ToastList.MAX_W, vs.x - MARGIN - bound), toast_top, (_insp_panel.position.y - GAP) if _insp_panel.visible else floor_y)
	if _toasts.get_child_count() > 0 and _toasts.size.y > 1.0:
		right_limit = minf(right_limit, _toasts.position.x - GAP)
	_layout_debug(y, left_top, floor_y, right_limit, craft_right)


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
		"inventory": _craft_panel, "debug": _debug, "fps": _fps, "goals": _quest}
	for k: String in named:
		var c: Control = named[k]
		if c.is_visible_in_tree():
			out[k] = c.get_global_rect()
	var tr: Rect2 = _toasts.shown_rect()
	if tr.has_area():
		out["toasts"] = tr
	return out
