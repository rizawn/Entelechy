class_name InventoryPanel
extends PanelContainer
## The player's book: build and craft, carried items, an opened crate, and the journal.
## Hud owns placement; fit() sizes the panel to a width and height budget and the content
## scrolls when the window is too short. While it is open the mouse is a pointer.

signal craft_requested(kind: String)
signal close_requested
## The player put a kind into a hotbar slot.
signal hotbar_assigned(slot: int, kind: String)

const TABS: PackedStringArray = ["Build", "Items", "Crate", "Journal"]

var tab: String = "Build"
var crate: Variant = null # cell of the opened crate
var selected: String = "" # kind that a number key puts into the hotbar
var sim: MechSim = null

var _session: GameSession = null
var _tab_buttons: Dictionary = {}
var _scroll: ScrollContainer = null
var _content: VBoxContainer = null
var _note: Label = null
var _w: float = 600.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme_type_variation = &"HudPanel"
	visible = false
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	add_child(vb)
	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 6)
	vb.add_child(bar)
	for t: String in TABS:
		var b: Button = _button(t, func() -> void: show_tab(t))
		b.toggle_mode = true
		_tab_buttons[t] = b
		bar.add_child(b)
	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(gap)
	bar.add_child(_button("Close  [I]", func() -> void: close_requested.emit()))
	_note = UiKit.label("", 13, UiKit.DIM)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	vb.add_child(_note)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(_scroll)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 6)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_content)


static func _button(text: String, pressed: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(pressed)
	return b


func show_tab(t: String) -> void:
	if t != tab:
		_scroll.scroll_vertical = 0
	tab = t
	if t != "Crate":
		crate = null
	if _session != null:
		refresh(_session)


## Item counts as displayed, id -> label text (test hook).
func item_texts() -> Dictionary:
	var out: Dictionary = {}
	for id: String in ItemDB.ITEMS:
		out[id] = "%s  %d" % [ItemDB.item_name(id), _session.inventory.count(id) if _session != null else 0]
	return out


func refresh(session: GameSession) -> void:
	_session = session
	if crate != null and not session.buildings.has(crate):
		crate = null
	if tab == "Crate" and crate == null:
		tab = "Build"
	for t: String in TABS:
		(_tab_buttons[t] as Button).set_pressed_no_signal(t == tab)
		(_tab_buttons[t] as Button).visible = t != "Crate" or crate != null
	for ch: Node in _content.get_children():
		_content.remove_child(ch)
		ch.queue_free()
	match tab:
		"Build": _build_tab()
		"Items": _items_tab()
		"Crate": _crate_tab()
		"Journal": _journal_tab()


# ---------------------------------------------------------------- build and craft

func _build_tab() -> void:
	_note.text = "Drag a row onto the hotbar, or click it and press a number key. %s" % (
		"Creative: everything is free." if _session.is_creative() else "Craft first, then place it from the hotbar.")
	var group: String = ""
	for kind: String in ItemDB.placeables():
		if BuildingDB.group(kind) != group:
			group = BuildingDB.group(kind)
			_content.add_child(UiKit.label(group, 14, UiKit.ACCENT))
		_content.add_child(_kind_row(kind))


func _kind_row(kind: String) -> Control:
	var open: bool = Quests.unlocked(_session, kind)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var pick: Button = _button("", func() -> void:
		selected = "" if selected == kind else kind
		refresh(_session))
	pick.toggle_mode = true
	pick.button_pressed = selected == kind
	pick.disabled = not open
	pick.text = "%s%s" % [BuildingDB.display_name(kind), "" if _session.is_creative() else "  (%d)" % _session.inventory.count(kind)]
	pick.alignment = HORIZONTAL_ALIGNMENT_LEFT
	pick.clip_text = true
	pick.custom_minimum_size = Vector2(190, 0)
	pick.tooltip_text = BuildingDB.role(kind)
	if open:
		pick.set_drag_forwarding(func(_at: Vector2) -> Variant:
			var ghost: Label = UiKit.label(BuildingDB.display_name(kind), 15, UiKit.ACCENT)
			pick.set_drag_preview(ghost)
			return {"kind": kind}, Callable(), Callable())
	row.add_child(pick)
	var info: Label = UiKit.label(BuildingDB.role(kind) if open else "Locked. Opens at stage %d: %s" % [
		Quests.tier_of(kind), Quests.TIERS[Quests.tier_of(kind) - 1]["name"]], 12, UiKit.DIM)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.custom_minimum_size = Vector2(110, 0)
	row.add_child(info)
	if not _session.is_creative() and open:
		var res: Dictionary = Crafting.check(_session, kind)
		var cost: Label = UiKit.label(ItemDB.cost_text(ItemDB.RECIPES[kind]["cost"]), 12, UiKit.TEXT if res["ok"] else UiKit.BAD)
		cost.autowrap_mode = TextServer.AUTOWRAP_WORD
		cost.custom_minimum_size = Vector2(118, 0)
		row.add_child(cost)
		var btn: Button = _button("Craft", func() -> void: craft_requested.emit(kind))
		btn.disabled = not res["ok"]
		btn.tooltip_text = String(res["reason"])
		row.add_child(btn)
	return row


## A number key while the panel is open: put the selected kind into that slot.
func assign_selected(slot: int) -> bool:
	if selected == "" or tab != "Build":
		return false
	hotbar_assigned.emit(slot, selected)
	return true


# ---------------------------------------------------------------- items and crate

func _items_tab() -> void:
	_note.text = "Gather wood from trees, stone from rocks and ore from deposits."
	var any: bool = false
	for id: String in ItemDB.ITEMS:
		if _session.inventory.count(id) > 0:
			any = true
			_content.add_child(_item_row(id, _session.inventory.count(id), []))
	if not any:
		_content.add_child(UiKit.label("You carry nothing.", 14, UiKit.DIM))


func _item_row(id: String, count: int, buttons: Array) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var sw: ColorRect = ColorRect.new()
	sw.color = ItemDB.ITEMS[id]["color"]
	sw.custom_minimum_size = Vector2(12, 12)
	sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(sw)
	var l: Label = UiKit.label("%s  %d" % [ItemDB.item_name(id), count], 15)
	l.custom_minimum_size = Vector2(170, 0)
	row.add_child(l)
	var d: Label = UiKit.label(String(ItemDB.ITEMS[id]["desc"]), 12, UiKit.DIM)
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.clip_text = true
	row.add_child(d)
	for b: Button in buttons:
		row.add_child(b)
	return row


func _crate_tab() -> void:
	var b: Dictionary = _session.buildings[crate]
	_note.text = "Crate holds %d of %d. Hoppers and conveyors use the same contents." % [Logistics.crate_total(b), BuildingDB.CRATE_MAX]
	_content.add_child(UiKit.label("In the crate", 14, UiKit.ACCENT))
	var store: Dictionary = Logistics.crate_items(b)
	for id: String in store.keys():
		_content.add_child(_item_row(id, int(store[id]), [
			_button("Take 10", func() -> void: move_items(id, -10)), _button("Take all", func() -> void: move_items(id, -BuildingDB.CRATE_MAX))]))
	if store.is_empty():
		_content.add_child(UiKit.label("Empty", 14, UiKit.DIM))
	_content.add_child(UiKit.label("You carry", 14, UiKit.ACCENT))
	for id: String in ItemDB.ITEMS:
		if _session.inventory.count(id) > 0 and not BuildingDB.is_placeable(id):
			_content.add_child(_item_row(id, _session.inventory.count(id), [
				_button("Put 10", func() -> void: move_items(id, 10)), _button("Put all", func() -> void: move_items(id, BuildingDB.CRATE_MAX))]))


## Positive: from the player into the crate. Never moves more than fits.
func move_items(id: String, amount: int) -> void:
	var b: Dictionary = _session.buildings[crate]
	var store: Dictionary = Logistics.crate_items(b)
	if amount > 0:
		var n: int = mini(mini(amount, _session.inventory.count(id)), BuildingDB.CRATE_MAX - Logistics.crate_total(b))
		if n > 0 and _session.inventory.remove(id, n):
			store[id] = int(store.get(id, 0)) + n
	else:
		var n: int = _session.inventory.add(id, mini(-amount, int(store.get(id, 0))))
		if n > 0:
			store[id] = int(store[id]) - n
			if int(store[id]) <= 0:
				store.erase(id)
	_session.dirty = true
	refresh(_session)


# ---------------------------------------------------------------- journal

func _journal_tab() -> void:
	var now: int = Quests.tier(_session)
	_note.text = "Creative: every machine is open. The goals count in survival worlds." if _session.is_creative() else "Your roadmap. Finish the goals of a stage to open the machines of the next one."
	_content.add_child(UiKit.label(Quests.ERAS[0]["name"], 17, UiKit.ACCENT))
	_paragraph(Quests.ERAS[0]["text"], UiKit.DIM)
	for t in range(1, Quests.TIERS.size() + 1):
		var def: Dictionary = Quests.TIERS[t - 1]
		var state: String = "done" if t < now else ("now" if t == now else "locked")
		_content.add_child(UiKit.label("Stage %d: %s   (%s)" % [t, def["name"], state], 15,
			UiKit.GOOD if t < now else (UiKit.TEXT if t == now else UiKit.TEXT_OFF)))
		if t <= now:
			if t == now:
				_paragraph(def["why"], UiKit.DIM)
				for g: Dictionary in Quests.goals_of(_session, t, sim):
					_paragraph(goal_line(g), UiKit.GOOD if g["done"] else UiKit.TEXT)
		var names: PackedStringArray = []
		for k: String in def["unlocks"]:
			names.append(BuildingDB.display_name(k).to_lower())
		_paragraph("Opens: " + ", ".join(names), UiKit.DIM)
	if now > Quests.TIERS.size():
		_paragraph("Era I is complete. Your workshop runs on its own.", UiKit.GOOD)
	for i in range(1, Quests.ERAS.size()):
		_content.add_child(UiKit.label(Quests.ERAS[i]["name"], 15, UiKit.TEXT_OFF))
		_paragraph(Quests.ERAS[i]["text"], UiKit.TEXT_OFF)
	_content.add_child(UiKit.label("Good to know", 15, UiKit.ACCENT))
	for line: String in ["Machines keep running wherever you are. They stop only while the game is paused or closed.",
		"One power source drives one line. Two sources on one line, or shafts in a closed loop, lock it.",
		"Aim at a machine to see what it does and why it stands still. N shows all power lines in colour."]:
		_paragraph(line, UiKit.DIM)


func _paragraph(text: String, color: Color) -> void:
	var l: Label = UiKit.label(text, 13, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.custom_minimum_size = Vector2(_w - 56.0, 0)
	_content.add_child(l)


static func goal_line(g: Dictionary) -> String:
	if g["done"]:
		return "[x] %s" % g["text"]
	return "[ ] %s%s" % [g["text"], "  %d/%d" % [g["have"], g["need"]] if int(g["need"]) > 1 else ""]


## Place at pos with width w; the scroll area shrinks so the panel never exceeds max_h.
func fit(pos: Vector2, w: float, max_h: float) -> void:
	if _w != w:
		_w = w
		if tab == "Journal" and _session != null:
			refresh(_session)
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
