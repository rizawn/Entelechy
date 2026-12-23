class_name RecipesTab
extends HBoxContainer
## The recipe book. Everything in it is read from ItemDB and RecipeDB: what an item is, every way
## to make it, what it is used for, and which stage opens it.

const FILTERS: PackedStringArray = ["All", "Craftable now", "Unlocked"]

var panel: InventoryPanel = null
var item: String = "workbench"
var search: String = ""
var group: int = 0
var filter: int = 0

var _list: GridContainer = null
var _page: VBoxContainer = null
var _page_scroll: ScrollContainer = null
var _shown: String = ""


func _init(p: InventoryPanel) -> void:
	panel = p
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 16)
	var left: VBoxContainer = VBoxContainer.new()
	add_child(left)
	var find: LineEdit = LineEdit.new()
	find.placeholder_text = "Search an item"
	find.text_changed.connect(func(t: String) -> void:
		search = t.to_lower()
		panel.refresh(panel.session))
	left.add_child(find)
	var bar: HBoxContainer = HBoxContainer.new()
	left.add_child(bar)
	_choice(bar, PackedStringArray(["Everything"]) + ItemDB.GROUP_NAMES, func(i: int) -> void: group = i)
	_choice(bar, FILTERS, func(i: int) -> void: filter = i)
	_list = GridContainer.new()
	_list.columns = 6
	_list.add_theme_constant_override("h_separation", 3)
	_list.add_theme_constant_override("v_separation", 3)
	left.add_child(_scrolling(_list))
	_page = VBoxContainer.new()
	_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page.add_theme_constant_override("separation", 6)
	_page_scroll = _scrolling(_page)
	_page_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_page_scroll)


## The pictures and the page beside them scroll on their own.
static func _scrolling(inside: Control) -> ScrollContainer:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(inside)
	return scroll


func _choice(bar: Control, names: PackedStringArray, picked: Callable) -> void:
	var o: OptionButton = OptionButton.new()
	o.focus_mode = Control.FOCUS_NONE
	o.add_theme_font_size_override("font_size", 13)
	for n: String in names:
		o.add_item(n)
	o.item_selected.connect(func(i: int) -> void:
		picked.call(i)
		panel.refresh(panel.session))
	bar.add_child(o)


func select(id: String) -> void:
	item = id
	_page_scroll.scroll_vertical = 0


func listed() -> Array:
	var s: GameSession = panel.session
	return Array(ItemDB.ids()).filter(func(id: String) -> bool:
		if search != "" and not ItemDB.item_name(id).to_lower().contains(search):
			return false
		if group > 0 and ItemDB.group(id) != ItemDB.GROUPS[group - 1]:
			return false
		var ways: Array = RecipeDB.making(id)
		match filter:
			1:
				return ways.any(func(r: String) -> bool: return Crafting.check(s, r, panel.at_bench)["ok"])
			2:
				return ways.is_empty() or ways.any(func(r: String) -> bool: return Quests.unlocked_recipe(s, r))
		return true)


func refresh() -> String:
	var s: GameSession = panel.session
	var ids: Array = listed()
	if str(ids) != _shown:
		_shown = str(ids)
		InventoryPanel.clear(_list)
		for id: String in ids:
			var slot: ItemSlot = ItemSlot.new(["", id], 44.0)
			slot.hit.connect(func(_slot: ItemSlot, _e: InputEventMouseButton) -> void:
				select(id)
				panel.refresh(panel.session))
			_list.add_child(slot)
	for slot: ItemSlot in _list.get_children():
		var ways: Array = RecipeDB.making(slot.address[1])
		slot.show_item(slot.address[1], 1, slot.address[1] == item,
			not ways.is_empty() and not ways.any(func(r: String) -> bool: return Quests.unlocked_recipe(s, r)))
	_draw_page()
	return "Pale pictures are still locked. Click a picture on the right to follow it." if not s.is_creative() else ""


func _draw_page() -> void:
	InventoryPanel.clear(_page)
	var head: HBoxContainer = HBoxContainer.new()
	_page.add_child(head)
	head.add_child(Icons.rect(item, 64))
	var col: VBoxContainer = VBoxContainer.new()
	head.add_child(col)
	col.add_child(UiKit.label(ItemDB.item_name(item), 18, UiKit.ACCENT))
	col.add_child(UiKit.label("%s   %s   you carry %d" % [ItemDB.GROUP_NAMES[ItemDB.GROUPS.find(ItemDB.group(item))], Quests.place_name(maxi(Quests.tier_of(item), 1)), panel.session.inventory.count(item)], 12, UiKit.DIM))
	_text(ItemDB.desc(item), UiKit.TEXT)
	for kind: String in ItemDB.RESOURCES:
		var def: Dictionary = ItemDB.RESOURCES[kind]
		if def["item"] == item or (def["extra"] as Dictionary).has(item):
			_text("Gathered from: %s" % String(def["name"]).to_lower(), UiKit.DIM)
	var ways: Array = RecipeDB.making(item)
	for id: String in ways:
		_page.add_child(_recipe(id))
	var uses: Array = RecipeDB.using(item)
	if not uses.is_empty():
		_text("Used for", UiKit.ACCENT)
		var flow: HFlowContainer = HFlowContainer.new()
		_page.add_child(flow)
		var done: Dictionary = {}
		for id: String in uses:
			if not done.has(RecipeDB.product(id)):
				done[RecipeDB.product(id)] = true
				flow.add_child(_link(RecipeDB.product(id), 1))


func _recipe(id: String) -> Control:
	var r: Dictionary = RecipeDB.RECIPES[id]
	var s: GameSession = panel.session
	var box: PanelContainer = PanelContainer.new()
	box.add_theme_stylebox_override("panel", UiKit.box(UiKit.PANEL_LO, UiKit.EDGE, 3, 8))
	var vb: VBoxContainer = VBoxContainer.new()
	box.add_child(vb)
	var open: bool = Quests.unlocked_recipe(s, id)
	var where: String = RecipeDB.station_name(id)
	if r.has("needs"):
		where += ", with a %s" % ItemDB.item_name(r["needs"]).to_lower()
	if r.has("heat"):
		where += "   %.0f kJ of heat, %.1f a minute in a hot fire" % [float(r["heat"]) / 1000.0, RecipeDB.rate(id, 0.0)]
	elif not RecipeDB.by_hand(id):
		where += "   %.0f N·m, %.1f a minute at 60 rpm" % [r["load"], RecipeDB.rate(id, 60.0)]
	vb.add_child(UiKit.label(where if open else "%s   opens at stage %d" % [where, RecipeDB.stage(id)], 13, UiKit.TEXT if open else UiKit.WARN))
	var row: HBoxContainer = HBoxContainer.new()
	vb.add_child(row)
	for i: String in r["in"]:
		row.add_child(_link(i, int(r["in"][i])))
	row.add_child(UiKit.label(" makes ", 13, UiKit.DIM))
	for i: String in r["out"]:
		row.add_child(_link(i, int(r["out"][i])))
	if RecipeDB.by_hand(id) and not s.is_creative():
		vb.add_child(craft_buttons(panel, id))
	return box


func _link(id: String, n: int) -> ItemSlot:
	var slot: ItemSlot = ItemSlot.new(["", id], 42.0)
	slot.show_item(id, n)
	slot.hit.connect(func(_slot: ItemSlot, _e: InputEventMouseButton) -> void:
		select(id)
		panel.refresh(panel.session))
	return slot


func _text(text: String, color: Color) -> void:
	var l: Label = UiKit.label(text, 13, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.custom_minimum_size = Vector2(maxf(panel.text_width() - 320.0, 200.0), 0)
	_page.add_child(l)


## "3 of 4 timber" for every ingredient, red where it is short.
static func needs(s: GameSession, id: String) -> Control:
	var vb: VBoxContainer = VBoxContainer.new()
	var need: Dictionary = RecipeDB.RECIPES[id]["in"]
	for i: String in need:
		var have: int = s.inventory.count(i)
		vb.add_child(UiKit.label("%d of %d %s" % [have, need[i], ItemDB.item_name(i).to_lower()], 13, UiKit.TEXT if have >= int(need[i]) else UiKit.BAD))
	return vb


## Craft 1, 5 or as many as possible; when it cannot be made the reason stands there instead.
static func craft_buttons(p: InventoryPanel, id: String) -> Control:
	var c: Dictionary = Crafting.check(p.session, id, p.at_bench)
	if not c["ok"]:
		var l: Label = UiKit.label(c["reason"], 12, UiKit.WARN)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		l.custom_minimum_size = Vector2(170, 0)
		return l
	var row: HBoxContainer = HBoxContainer.new()
	for n: int in [1, 5, 100]:
		row.add_child(InventoryPanel.small_button("Craft" if n == 1 else ("5" if n == 5 else "All"), func() -> void: p.craft_requested.emit(id, n)))
	if p.tab == "Recipes":
		row.add_child(InventoryPanel.small_button("Show in grid", func() -> void:
			(p.pages["Inventory"] as InventoryTab).lay_out(id)
			p.show_tab("Inventory")))
	return row
