class_name PlansTab
extends VBoxContainer
## The player's book of plans: what each takes, building one, renaming and throwing away.

var panel: InventoryPanel = null


func _init(p: InventoryPanel) -> void:
	panel = p
	add_theme_constant_override("separation", 10)


func refresh() -> String:
	InventoryPanel.clear(self)
	var use: PlanUse = panel.plan_use
	for n in use.plans.size():
		var plan: Dictionary = use.plans[n]
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		add_child(row)
		var name_: LineEdit = LineEdit.new()
		name_.text = plan["name"]
		name_.max_length = GameSession.NAME_MAX
		name_.custom_minimum_size.x = 190.0
		name_.text_changed.connect(func(t: String) -> void: plan["name"] = Blueprints.clean_name(t))
		name_.focus_exited.connect(_store)
		row.add_child(name_)
		row.add_child(InventoryPanel.small_button("Build", func() -> void:
			_store()
			panel.close_requested.emit()
			use.start(plan)))
		row.add_child(InventoryPanel.small_button("Throw away", func() -> void:
			use.plans.erase(plan)
			_store()
			panel.refresh(panel.session)))
		row.add_child(UiKit.label("%d x %d cells, %d pieces" % [plan["w"], plan["d"], (plan["pieces"] as Array).size()], 13, UiKit.DIM))
		var flow: HFlowContainer = HFlowContainer.new()
		add_child(flow)
		var need: Dictionary = Blueprints.cost(plan)
		for id: String in need:
			var slot: ItemSlot = ItemSlot.new(["", id], 44.0)
			var have: bool = panel.session.is_creative() or panel.session.inventory.count(id) >= int(need[id])
			slot.show_item(id, int(need[id]), false, not have)
			slot.tooltip_text = "%s: %d needed, %d in the bag" % [ItemDB.item_name(id), need[id], panel.session.inventory.count(id)]
			slot.hit.connect(func(_s: ItemSlot, _e: InputEventMouseButton) -> void: panel.show_recipes_of(id))
			flow.add_child(slot)
	return "Hold a blueprint sheet and mark two corners to draw what stands between them. A plan keeps the layout and settings, never the contents."


func _store() -> void:
	if not Blueprints.save_all(panel.plan_use.plans):
		panel.said.emit("The plans could not be written to disk")
