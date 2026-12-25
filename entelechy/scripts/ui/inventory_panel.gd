class_name InventoryPanel
extends PanelContainer
## The player's book: carried items and crafting, recipes, an opened crate or machine, the
## factory, the planner and the journal. Hud owns placement. While it is open the mouse is a
## pointer.
##
## A pile under the cursor is only a note of where it lies (`carry`); it moves in the instant it
## is dropped. Closing the panel forgets the note, so nothing can get lost on the way.

signal close_requested
signal craft_requested(recipe: String, times: int)
signal said(text: String)
signal templates_asked

const TABS: PackedStringArray = ["Inventory", "Recipes", "Storage", "Machine", "Factory", "Planner", "Plans", "Works", "Fixtures", "Journal"]

var tab: String = "Inventory"
var crate: Variant = null # cell of the opened crate
var machine: Variant = null # cell of the opened machine
var benches: Array = [] # kinds that stand within reach
var sim: MechSim = null
var plan_use: PlanUse = null
var site_use: SiteUse = null
var session: GameSession = null
## {} or {from: address, id, n}
var carry: Dictionary = {}
var pages: Dictionary = {}

var _tab_buttons: Dictionary = {}
var _scroll: ScrollContainer = null
var _note: Label = null
var _w: float = 0.0
var _press_at: Vector2 = Vector2.ZERO
var _picked_now: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme_type_variation = &"HudPanel"
	visible = false
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	add_child(vb)
	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 4)
	vb.add_child(bar)
	for t: String in TABS:
		var b: Button = small_button(t, func() -> void: show_tab(t))
		b.toggle_mode = true
		_tab_buttons[t] = b
		bar.add_child(b)
	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(gap)
	bar.add_child(small_button("Close", func() -> void: close_requested.emit()))
	_note = UiKit.label("", 13, UiKit.DIM)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	vb.add_child(_note)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(_scroll)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.add_child(box)
	pages = {"Inventory": InventoryTab.new(self), "Recipes": RecipesTab.new(self), "Storage": StorageTab.new(self),
		"Machine": MachineTab.new(self), "Factory": FactoryTab.new(self), "Planner": PlannerTab.new(self), "Plans": PlansTab.new(self), "Works": WorksTab.new(self), "Fixtures": FixturesTab.new(self), "Journal": JournalTab.new(self)}
	for t: String in TABS:
		box.add_child(pages[t])


static func small_button(text: String, pressed: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 14)
	b.pressed.connect(pressed)
	return b


static func clear(box: Node) -> void:
	for ch: Node in box.get_children():
		box.remove_child(ch)
		ch.queue_free()


func show_tab(t: String) -> void:
	if t != tab:
		_scroll.scroll_vertical = 0
	tab = t
	if session != null:
		refresh(session)


## Shows a recipe in the recipe book.
func show_recipes_of(item: String) -> void:
	(pages["Recipes"] as RecipesTab).select(item)
	show_tab("Recipes")


## Forgets what was opened. Reach is checked when a crate or machine is opened, not later.
func closed() -> void:
	carry = {}
	crate = null
	machine = null
	(pages["Inventory"] as InventoryTab).clear_grid()


## Item counts as displayed, id -> text (test hook).
func item_texts() -> Dictionary:
	var out: Dictionary = {}
	for id: String in ItemDB.ids():
		out[id] = "%s  %d" % [ItemDB.item_name(id), session.inventory.count(id) if session != null else 0]
	return out


func refresh(s: GameSession) -> void:
	session = s
	if crate != null and not session.buildings.has(crate):
		crate = null
	if machine != null and not session.buildings.has(machine):
		machine = null
	if (tab == "Storage" and crate == null) or (tab == "Machine" and machine == null) or (tab == "Fixtures" and s.mode != GameSession.MODE_LAB):
		tab = "Inventory"
	if not carry.is_empty() and _held(carry["from"]) != carry["id"]:
		carry = {}
	for t: String in TABS:
		(_tab_buttons[t] as Button).set_pressed_no_signal(t == tab)
		(_tab_buttons[t] as Button).visible = (t != "Storage" or crate != null) and (t != "Machine" or machine != null) and (t != "Fixtures" or s.mode == GameSession.MODE_LAB)
		(pages[t] as Control).visible = t == tab
	_note.text = pages[tab].call("refresh")
	_note.visible = _note.text != ""


# ---------------------------------------------------------------- moving piles

## Item id that an address holds now.
func _held(from: Array) -> String:
	match String(from[0]):
		"inv":
			return session.quick_id(from[1]) if session.is_creative() and from[1] < Inventory.QUICK else session.inventory.id_at(from[1])
		"box", "out":
			return from[1] if amount_at(from) > 0 else ""
		"new":
			return from[1]
	return ""


func amount_at(from: Array) -> int:
	match String(from[0]):
		"inv":
			return 1 if session.is_creative() and from[1] < Inventory.QUICK else session.inventory.count_at(from[1])
		"box":
			return int(Logistics.crate_items(session.buildings[crate]).get(from[1], 0)) if crate != null else 0
		"out":
			return int(session.crusher_entry(machine)["out"].get(from[1], 0)) if machine != null else 0
		"new":
			return 1
	return 0


## A press on any slot, the hotbar's included.
func slot_hit(slot: ItemSlot, event: InputEventMouseButton) -> void:
	var right: bool = event.button_index == MOUSE_BUTTON_RIGHT
	if slot.address[0] == "grid":
		(pages["Inventory"] as InventoryTab).grid_hit(slot.address[1], right)
		return
	if event.shift_pressed and carry.is_empty():
		quick_transfer(slot.address)
		return
	if event.button_index == MOUSE_BUTTON_MIDDLE:
		if slot.id != "":
			show_recipes_of(slot.id)
		return
	if not carry.is_empty():
		drop(slot.address, 1 if right else int(carry["n"]))
		return
	var id: String = _held(slot.address)
	if id == "":
		return
	if session.is_creative() and right and slot.address[0] == "inv" and slot.address[1] < Inventory.QUICK:
		session.hotbar[slot.address[1]] = ""
		_changed()
		return
	var n: int = amount_at(slot.address)
	carry = {"from": slot.address, "id": id, "n": ceili(n * 0.5) if right else n}
	_press_at = event.global_position
	_picked_now = true
	refresh(session)


## Letting go over another slot drops there (drag); over the same slot the pile stays in hand (click).
func _input(event: InputEvent) -> void:
	if carry.is_empty() or not is_visible_in_tree():
		return
	if event is InputEventMouseMotion:
		queue_redraw()
	if not (event is InputEventMouseButton) or event.pressed or not _picked_now:
		return
	_picked_now = false
	if event.global_position.distance_to(_press_at) < 8.0:
		return
	for slot: ItemSlot in get_tree().get_nodes_in_group("item_slots"):
		if slot.is_visible_in_tree() and slot.get_global_rect().has_point(event.global_position):
			if slot.address[0] == "grid":
				(pages["Inventory"] as InventoryTab).grid_hit(slot.address[1], false)
			else:
				drop(slot.address, int(carry["n"]))
			return
	carry = {}
	refresh(session)


## Moves up to `n` of the carried pile to a slot. What does not fit stays where it was.
func drop(to: Array, n: int) -> void:
	if carry.is_empty():
		return
	var pile: Dictionary = carry # moving items refreshes the panel, which may empty the hand
	var moved: int = transfer(pile["from"], to, n)
	pile["n"] = int(pile["n"]) - moved
	if int(pile["n"]) <= 0 or moved == 0:
		carry = {}
	_changed()


## The one place where items change hands in the panel. Returns how many moved.
func transfer(from: Array, to: Array, n: int) -> int:
	var id: String = _held(from)
	var inv: Inventory = session.inventory
	n = mini(n, amount_at(from))
	if id == "" or n <= 0 or from == to:
		return 0
	if session.is_creative() and to[0] == "inv" and to[1] < Inventory.QUICK:
		if from[0] != "inv" and not BuildingDB.is_placeable(id):
			return 0
		var there: String = session.hotbar[to[1]]
		session.hotbar[to[1]] = id
		if from[0] == "inv" and from[1] < Inventory.QUICK:
			session.hotbar[from[1]] = there
		return n
	if from[0] == "new" or (session.is_creative() and from[0] == "inv" and from[1] < Inventory.QUICK):
		return 0
	if from[0] == "inv" and to[0] == "inv":
		return inv.move(from[1], to[1], n)
	if to[0] == "inv":
		if inv.slots[to[1]] != null and inv.id_at(to[1]) != id:
			return 0
		n = mini(n, ItemDB.stack_of(id) - inv.count_at(to[1]))
		if n > 0:
			_take(from, id, n)
			inv.slots[to[1]] = [id, inv.count_at(to[1]) + n]
	elif from[0] == "inv" and to[0] == "box":
		n = mini(n, Logistics.crate_room(session.buildings[crate], id, true))
		if n > 0:
			inv.take(from[1], n)
			Processing._change(Logistics.crate_items(session.buildings[crate]), id, n)
	elif from[0] == "inv" and to[0] == "in":
		n = Processing.put(session.crusher_entry(machine), id, n)
		if n > 0:
			inv.take(from[1], n)
	else:
		return 0
	return maxi(n, 0)


func _take(from: Array, id: String, n: int) -> void:
	Processing._change(Logistics.crate_items(session.buildings[crate]) if from[0] == "box" else session.crusher_entry(machine)["out"], id, -n)


## Shift-click: into the opened crate or machine, out of it, or between hotbar and main slots.
func quick_transfer(from: Array) -> void:
	var id: String = _held(from)
	if id == "":
		return
	if from[0] in ["box", "out"]:
		var n: int = session.inventory.add(id, amount_at(from))
		if n > 0:
			_take(from, id, n)
	elif from[0] == "inv" and tab == "Storage":
		transfer(from, ["box", id], amount_at(from))
	elif from[0] == "inv" and tab == "Machine":
		transfer(from, ["in", id], amount_at(from))
	elif from[0] == "inv" and not session.is_creative():
		session.inventory.quick_move(from[1])
	elif from[0] == "new" and session.hotbar.has(""):
		transfer(from, ["inv", session.hotbar.find("")], 1)
	_changed()


func _changed() -> void:
	session.dirty = true
	session.inventory.changed.emit()


## Positive: from the player into the crate.
func move_items(id: String, amount: int) -> void:
	Logistics.hand_over(session, session.buildings[crate], id, amount)
	_changed()


## A number key over a slot swaps it with that quick slot.
func assign_hovered(quick: int) -> bool:
	for slot: ItemSlot in get_tree().get_nodes_in_group("item_slots"):
		if slot._hover and slot.is_visible_in_tree() and slot.address[0] in ["inv", "new", "box", "out"]:
			transfer(slot.address, ["inv", quick], amount_at(slot.address))
			_changed()
			return true
	return false


# ---------------------------------------------------------------- layout

## Place at pos with width w; the content scrolls when it is taller than max_h.
func fit(pos: Vector2, w: float, max_h: float) -> void:
	if _w != w:
		_w = w
		_note.custom_minimum_size = Vector2(w - 40.0, 0)
		(pages["Inventory"] as InventoryTab).set_side(50.0 if w >= 720.0 else 42.0)
	var page: Control = pages[tab]
	_scroll.custom_minimum_size = Vector2(w - 28.0, 0)
	size = Vector2.ZERO
	var chrome: float = get_combined_minimum_size().y
	var room: float = maxf(60.0, max_h - chrome)
	# the recipe book scrolls inside itself and takes all the room
	_scroll.custom_minimum_size.y = room if tab == "Recipes" else clampf(page.get_combined_minimum_size().y, 60.0, room)
	size = Vector2.ZERO
	var m: Vector2 = get_combined_minimum_size()
	position = pos
	size = Vector2(maxf(m.x, w), m.y)


## Width a paragraph may take.
func text_width() -> float:
	return maxf(_w - 56.0, 200.0)
