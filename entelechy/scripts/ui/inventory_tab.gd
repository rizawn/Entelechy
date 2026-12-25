class_name InventoryTab
extends HBoxContainer
## Main slots, details of one item, and the crafting grid. In creative worlds a catalogue of
## everything that can be built stands in for the slots.

var panel: InventoryPanel = null
var grid: PackedStringArray = [] # item ids laid out for crafting; they stay in the inventory
var choice: int = 0 # which of the matching recipes
var search: String = ""

var _side: float = 50.0
var _slots: Array[ItemSlot] = []
var _main: GridContainer = null
var _left: VBoxContainer = null
var _info: Label = null
var _craft: VBoxContainer = null
var _find: LineEdit = null


func _init(p: InventoryPanel) -> void:
	panel = p
	add_theme_constant_override("separation", 18)
	_left = VBoxContainer.new()
	add_child(_left)
	var bar: HBoxContainer = HBoxContainer.new()
	_left.add_child(bar)
	_find = LineEdit.new()
	_find.placeholder_text = "Search"
	_find.custom_minimum_size = Vector2(170, 0)
	_find.text_changed.connect(func(t: String) -> void:
		search = t.to_lower()
		panel.refresh(panel.session))
	bar.add_child(_find)
	bar.add_child(InventoryPanel.small_button("Sort", func() -> void: panel.session.inventory.sort_main()))
	_main = GridContainer.new()
	_main.columns = 9
	_main.add_theme_constant_override("h_separation", 4)
	_main.add_theme_constant_override("v_separation", 4)
	_left.add_child(_main)
	_info = UiKit.label("", 13, UiKit.DIM)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD
	_info.custom_minimum_size = Vector2(0, 60)
	_left.add_child(_info)
	_craft = VBoxContainer.new()
	_craft.add_theme_constant_override("separation", 6)
	add_child(_craft)
	grid.resize(4)


## Smaller slots on narrow windows.
func set_side(side: float) -> void:
	_side = side
	for slot: ItemSlot in _slots:
		slot.custom_minimum_size = Vector2(side, side)


func clear_grid() -> void:
	grid.fill("")
	choice = 0


func width() -> int:
	return 2 if panel.benches.is_empty() else 3


func refresh() -> String:
	var s: GameSession = panel.session
	var creative: bool = s.is_creative()
	if grid.size() != width() * width():
		grid.resize(0)
		grid.resize(width() * width())
	var want: Array = ItemDB.placeables() if creative else range(Inventory.QUICK, Inventory.SIZE)
	if _slots.size() != want.size():
		InventoryPanel.clear(_main)
		_slots.clear()
		for w: Variant in want:
			var slot: ItemSlot = ItemSlot.new(["new" if creative else "inv", w], _side)
			slot.hit.connect(panel.slot_hit)
			slot.mouse_entered.connect(func() -> void: _describe(slot))
			_main.add_child(slot)
			_slots.append(slot)
	for slot: ItemSlot in _slots:
		var id: String = slot.address[1] if creative else s.inventory.id_at(slot.address[1])
		slot.visible = search == "" or not creative or ItemDB.item_name(id).to_lower().contains(search)
		var other: bool = search != "" and id != "" and not ItemDB.item_name(id).to_lower().contains(search)
		slot.show_item(id, 1 if creative else s.inventory.count_at(slot.address[1]), false, other or panel.carry.get("from") == slot.address)
	_craft.visible = not creative
	if not creative:
		_draw_craft()
	if not panel.carry.is_empty():
		return "Holding %d %s. Click a slot to put it down, right-click for one piece." % [panel.carry["n"], ItemDB.item_name(panel.carry["id"]).to_lower()]
	if creative:
		return "Everything is free. Drag a picture onto the hotbar, or shift-click it."
	return "Drag or click to move, right-click takes half, shift-click sends to the hotbar and back, middle-click shows recipes."


func _describe(slot: ItemSlot) -> void:
	if slot.id == "":
		return
	var uses: int = RecipeDB.using(slot.id).size()
	_info.text = "%s   (%s)\n%s%s" % [ItemDB.item_name(slot.id), ItemDB.GROUP_NAMES[ItemDB.GROUPS.find(ItemDB.group(slot.id))],
		ItemDB.desc(slot.id), "\nUsed in %d recipes." % uses if uses > 0 else ""]


# ---------------------------------------------------------------- crafting grid

## Press on a grid cell: the carried item is laid out there, an empty hand clears it.
func grid_hit(cell: int, right: bool) -> void:
	grid[cell] = "" if panel.carry.is_empty() else String(panel.carry["id"])
	choice = 0
	if not right:
		panel.carry = {}
	panel.refresh(panel.session)


## Lays a recipe out, from the recipe book.
func lay_out(recipe: String) -> void:
	var at: String = RecipeDB.RECIPES[recipe]["at"]
	if RecipeDB.BENCHES.has(at) and not panel.benches.has(at):
		return
	grid = Crafting.layout(recipe, width())
	choice = maxi(matches().find(recipe), 0)


func matches() -> Array:
	return Crafting.match_grid(grid, width(), panel.benches)


func _draw_craft() -> void:
	InventoryPanel.clear(_craft)
	_craft.add_child(UiKit.label("Craft by hand" if panel.benches.is_empty() else " and ".join(panel.benches.map(func(k: String) -> String: return BuildingDB.display_name(k))), 15, UiKit.ACCENT))
	var g: GridContainer = GridContainer.new()
	g.columns = width()
	g.add_theme_constant_override("h_separation", 4)
	g.add_theme_constant_override("v_separation", 4)
	_craft.add_child(g)
	for i in grid.size():
		var slot: ItemSlot = ItemSlot.new(["grid", i], _side)
		slot.hint = "Lay a material here. It stays yours until you craft."
		slot.hit.connect(panel.slot_hit)
		slot.show_item(grid[i], 1, false, grid[i] != "" and panel.session.inventory.count(grid[i]) == 0)
		g.add_child(slot)
	var found: Array = matches()
	if found.is_empty():
		var tip: Label = UiKit.label("Lay materials here to see what they make, or pick a recipe from the book." if Array(grid).all(func(x: String) -> bool: return x == "")
			else "These make nothing together.", 12, UiKit.DIM)
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD
		tip.custom_minimum_size = Vector2(170, 0)
		_craft.add_child(tip)
		_craft.add_child(InventoryPanel.small_button("Recipe book", func() -> void: panel.show_tab("Recipes")))
		return
	choice = choice % found.size()
	var id: String = found[choice]
	var r: Dictionary = RecipeDB.RECIPES[id]
	var row: HBoxContainer = HBoxContainer.new()
	_craft.add_child(row)
	var out: ItemSlot = ItemSlot.new([""], 58.0)
	out.show_item(RecipeDB.product(id), int(r["out"][RecipeDB.product(id)]))
	row.add_child(out)
	var side: VBoxContainer = VBoxContainer.new()
	row.add_child(side)
	side.add_child(UiKit.label(RecipeDB.title(id), 14))
	if found.size() > 1:
		side.add_child(InventoryPanel.small_button("Other  %d of %d" % [choice + 1, found.size()], func() -> void:
			choice += 1
			panel.refresh(panel.session)))
	_craft.add_child(RecipesTab.needs(panel.session, id))
	_craft.add_child(RecipesTab.craft_buttons(panel, id))
