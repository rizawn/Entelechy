class_name StorageTab
extends VBoxContainer
## An opened crate above the player's slots.

var panel: InventoryPanel = null


func _init(p: InventoryPanel) -> void:
	panel = p
	add_theme_constant_override("separation", 8)


func refresh() -> String:
	InventoryPanel.clear(self)
	var b: Dictionary = panel.session.buildings[panel.crate]
	var size_: int = BuildingDB.CRATES[b["kind"]]
	var store: Dictionary = Logistics.crate_items(b)
	var ids: Array = store.keys()
	ids.sort()
	var box: GridContainer = grid(self)
	for id: String in ids:
		_slot(box, ["box", id], id, int(store[id]))
	for _i in maxi(9 - ids.size() % 9, 1):
		_slot(box, ["box", ""], "", 0)
	var bar: HBoxContainer = HBoxContainer.new()
	add_child(bar)
	bar.add_child(InventoryPanel.small_button("Take all", func() -> void:
		for id: String in store.keys():
			Logistics.hand_over(panel.session, b, id, -int(store[id]))
		panel._changed()))
	bar.add_child(InventoryPanel.small_button("Put materials", func() -> void:
		for id: String in panel.session.inventory.to_dict():
			if ItemDB.group(id) in ["raw", "material", "part"]:
				Logistics.hand_over(panel.session, b, id, panel.session.inventory.count(id))
		panel._changed()))
	var limit: int = int(b.get("limit", size_))
	bar.add_child(UiKit.label("   Belts fill it up to %d " % limit, 13, UiKit.DIM))
	for step: int in [-50, -10, 10, 50]:
		bar.add_child(InventoryPanel.small_button("%+d" % step, func() -> void:
			b["limit"] = clampi(limit + step, 10, size_)
			panel._changed()))
	carried(self, panel)
	return "%s: %d of %d. Drag or shift-click between it and your slots." % [BuildingDB.display_name(b["kind"]), Logistics.crate_total(b), size_]


static func grid(into: Control) -> GridContainer:
	var g: GridContainer = GridContainer.new()
	g.columns = 9
	g.add_theme_constant_override("h_separation", 4)
	g.add_theme_constant_override("v_separation", 4)
	into.add_child(g)
	return g


## The player's 27 main slots.
static func carried(into: Control, p: InventoryPanel) -> void:
	if p.session.is_creative():
		return
	into.add_child(UiKit.label("You carry", 14, UiKit.ACCENT))
	var g: GridContainer = grid(into)
	for i in range(Inventory.QUICK, Inventory.SIZE):
		var slot: ItemSlot = ItemSlot.new(["inv", i], 48.0)
		slot.hit.connect(p.slot_hit)
		slot.show_item(p.session.inventory.id_at(i), p.session.inventory.count_at(i), false, p.carry.get("from") == slot.address)
		g.add_child(slot)


func _slot(into: Control, where: Array, id: String, n: int) -> void:
	var slot: ItemSlot = ItemSlot.new(where, 48.0)
	slot.hit.connect(panel.slot_hit)
	slot.show_item(id, n, false, panel.carry.get("from") == where)
	into.add_child(slot)
