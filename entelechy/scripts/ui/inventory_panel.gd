class_name InventoryPanel
extends PanelContainer
## Inventory and crafting panel of the HUD: every carried item with its count, then one
## row per recipe. Hud owns placement; fit() sizes the panel to a width and height budget
## and scrolls the content when the window is too short.

signal craft_requested(kind: String)

var _scroll: ScrollContainer = null
var _content: VBoxContainer = null
var _inv_labels: Dictionary = {}
var _rows: VBoxContainer = null
var _note: Label = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme_type_variation = &"HudPanel"
	visible = false
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	add_child(vb)
	vb.add_child(UiKit.label("Inventory and crafting  [I]", 18, UiKit.ACCENT))
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(_scroll)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 8)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_content)
	_content.add_child(UiKit.label("Carried items", 14, UiKit.DIM))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 4)
	_content.add_child(grid)
	for id: String in ItemDB.ITEMS:
		var cell: HBoxContainer = HBoxContainer.new()
		cell.add_theme_constant_override("separation", 6)
		var sw: ColorRect = ColorRect.new()
		sw.color = ItemDB.ITEMS[id]["color"]
		sw.custom_minimum_size = Vector2(10, 10)
		sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cell.add_child(sw)
		var l: Label = UiKit.label("", 14)
		l.custom_minimum_size = Vector2(108, 0)
		cell.add_child(l)
		_inv_labels[id] = l
		grid.add_child(cell)
	_content.add_child(HSeparator.new())
	_note = UiKit.label("", 13, UiKit.DIM)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	_content.add_child(_note)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 6)
	_content.add_child(_rows)


## Item counts as displayed, id -> label text (test hook).
func item_texts() -> Dictionary:
	var out: Dictionary = {}
	for id: String in _inv_labels:
		out[id] = (_inv_labels[id] as Label).text
	return out


func refresh(session: GameSession) -> void:
	var inv: Inventory = session.inventory
	for id: String in _inv_labels:
		(_inv_labels[id] as Label).text = "%s  %d" % [ItemDB.item_name(id), inv.count(id)]
	for ch: Node in _rows.get_children():
		_rows.remove_child(ch)
		ch.queue_free()
	_note.text = "Creative mode: machines cost nothing, there is nothing to craft." if session.is_creative() \
		else "Gather wood from trees, stone from rocks and ore from deposits (click them)."
	for kind: String in ItemDB.RECIPE_ORDER:
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		_rows.add_child(row)
		var name_l: Label = UiKit.label("%s (own %d)" % [ItemDB.item_name(kind), inv.count(kind)], 15)
		name_l.custom_minimum_size = Vector2(160, 0)
		row.add_child(name_l)
		var cost_l: Label = UiKit.label(ItemDB.cost_text(ItemDB.RECIPES[kind]["cost"]), 13, UiKit.DIM)
		cost_l.custom_minimum_size = Vector2(140, 0)
		cost_l.autowrap_mode = TextServer.AUTOWRAP_WORD
		cost_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(cost_l)
		var btn: Button = Button.new()
		btn.text = "Craft"
		btn.focus_mode = Control.FOCUS_NONE
		var res: Dictionary = Crafting.check(session, kind)
		btn.disabled = not res["ok"]
		btn.tooltip_text = String(res["reason"])
		btn.pressed.connect(func() -> void: craft_requested.emit(kind))
		row.add_child(btn)


## Place at pos with width w; the scroll area shrinks so the panel never exceeds max_h.
func fit(pos: Vector2, w: float, max_h: float) -> void:
	_note.custom_minimum_size = Vector2(w - 40.0, 0)
	_scroll.custom_minimum_size = Vector2(w - 28.0, 0)
	size = Vector2.ZERO
	var chrome: float = get_combined_minimum_size().y
	var content_h: float = _content.get_combined_minimum_size().y
	var sh: float = clampf(content_h, 60.0, maxf(60.0, max_h - chrome))
	_scroll.custom_minimum_size = Vector2(w - 28.0, sh)
	size = Vector2.ZERO
	var m: Vector2 = get_combined_minimum_size()
	position = pos
	size = Vector2(maxf(m.x, w), m.y)
