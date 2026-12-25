class_name PlansTab
extends VBoxContainer
## The player's book of plans: what each takes, building one, renaming and throwing away. Below them the whole works
## of the official book whose machines are known already.

var panel: InventoryPanel = null

var _works: String = "" # the whole works that is looked at
var _values: Dictionary = {}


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
		_cost(plan)
	add_child(UiKit.label("Whole works from the book", 15, UiKit.ACCENT))
	for id: String in PlanBook.all():
		if PlanBook.of(id)["sort"] == "site" and PlanBook.unlocked(panel.session, id):
			DeskPage.entry(self, "%s  %s" % [id.substr(3), PlanBook.of(id)["name"]], id == _works, _look.bind(id, PlanBook.values(id, {})))
			if id == _works:
				_official(use)
	return "Hold a blueprint sheet and mark two corners to draw what stands between them. A plan keeps the layout and settings, never the contents."


func _look(id: String, v: Dictionary) -> void:
	var why: String = PlanBook.rule(id, v)
	if why != "":
		panel.said.emit(why)
		return
	_works = "" if id == _works and v == _values else id
	_values = v
	panel.refresh(panel.session)


func _official(use: PlanUse) -> void:
	var e: Dictionary = PlanBook.of(_works)
	DeskPage.say(self, "%s %s" % [e["purpose"], e["limits"]], 13)
	for name_: String in e.get("params", {}):
		var p: Array = e["params"][name_]
		var by: Callable = func(n: int) -> void: _look(_works, PlanBook.values(_works, _values.merged({name_: wrapi(int(_values[name_]) + n, p[1], int(p[2]) + 1)}, true)))
		DeskPage.row(self, [["<", by.bind(-1)], ["%s: %s" % [p[3], PlanBook.setting(_works, name_, _values[name_])], by.bind(1)], [">", by.bind(1)]])
	var t: SiteText = SiteText.read(PlanBook.text(_works, _values))
	var plan: Dictionary = t.plan(e["name"])
	DeskPage.say(self, "%d x %d cells, %d pieces%s%s" % [plan["w"], plan["d"], (plan["pieces"] as Array).size(), {"flat": "", "river": ", on the bank of a river", "lake": ", on the shore of a lake"}[t.ground], "" if t.undone(panel.session).is_empty() else ". Some of its machines work after designs of your own: a design desk shows which"], 13, UiKit.DIM)
	DeskPage.row(self, [["Build", func() -> void:
		panel.close_requested.emit()
		use.start(plan)]])
	_cost(plan)


func _cost(plan: Dictionary) -> void:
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


func _store() -> void:
	if not Blueprints.save_all(panel.plan_use.plans):
		panel.said.emit("The plans could not be written to disk")
