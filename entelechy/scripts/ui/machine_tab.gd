class_name MachineTab
extends VBoxContainer
## An opened machine: what it makes, what lies in it, how it runs and why it does not.

var panel: InventoryPanel = null
var _live: Label = null
var _bar: ProgressBar = null
var _boxes: Array[ItemSlot] = []
var _view: PartView = null # the job of a machine tool
var _at: int = -2 # step that is shown


func _init(p: InventoryPanel) -> void:
	panel = p
	add_theme_constant_override("separation", 8)


func _process(_delta: float) -> void:
	if not is_visible_in_tree() or panel.machine == null or not panel.session.crushers.has(panel.machine):
		return
	var e: Dictionary = panel.session.crushers[panel.machine]
	_bar.value = Processing.progress(e)
	_live.text = "%s\n%s" % [panel.sim.diagnose(panel.machine), panel.sim.stats.line(panel.machine)]
	var run: ToolUnit = panel.sim.plant.boards.runs.get(panel.machine) as ToolUnit
	if _view != null and run != null and int(run.core.s["at"]) != _at:
		_at = run.core.s["at"]
		if _at >= 0:
			_view.show_job(run.core.prog, _at)
	for slot: ItemSlot in _boxes:
		var n: int = int(e[slot.address[0]].get(slot.address[1], 0))
		if n != slot.count:
			slot.show_item(slot.address[1], n)


func refresh() -> String:
	InventoryPanel.clear(self)
	_boxes.clear()
	var s: GameSession = panel.session
	var kind: String = s.buildings[panel.machine]["kind"]
	var e: Dictionary = s.crusher_entry(panel.machine)
	var r: Dictionary = Processing.recipe_of(e)
	if Orders.takes(kind):
		add_child(OrderBox.new(panel))
	elif not r.has("vein"):
		add_child(UiKit.label("Recipe", 14, UiKit.ACCENT))
		var flow: HFlowContainer = HFlowContainer.new()
		add_child(flow)
		for id: String in RecipeDB.at(kind):
			var slot: ItemSlot = ItemSlot.new(["", id], 50.0)
			slot.show_item(RecipeDB.product(id), int(RecipeDB.RECIPES[id]["out"][RecipeDB.product(id)]), id == e["recipe"], not Quests.unlocked_recipe(s, id))
			slot.tooltip_text = "%s from %s" % [ItemDB.cost_text(RecipeDB.RECIPES[id]["out"]), ItemDB.cost_text(RecipeDB.RECIPES[id]["in"])]
			slot.hit.connect(func(_x: ItemSlot, _e: InputEventMouseButton) -> void: choose(id))
			flow.add_child(slot)
	if not Starters.at(kind).is_empty():
		var start: Button = InventoryPanel.small_button("Templates", func() -> void: panel.templates_asked.emit())
		start.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		start.tooltip_text = "Programs to begin with"
		add_child(start)
	if BuildingDB.INFO[kind].has("sets"):
		var sets: Array = BuildingDB.INFO[kind]["sets"]
		var keys: HBoxContainer = HBoxContainer.new()
		add_child(keys)
		keys.add_child(UiKit.label("Set: %s" % sets[int(s.buildings[panel.machine].get("set", 0)) % sets.size()], 14))
		for by: int in [-1, 1]:
			keys.add_child(InventoryPanel.small_button("+" if by > 0 else "-", func() -> void:
				panel.sim.build.configure(panel.machine, "set", posmod(int(s.buildings[panel.machine].get("set", 0)) + by, sets.size()))
				panel._changed()))
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	add_child(row)
	for id: String in r["in"]:
		_box(row, "in", id, int(e["in"].get(id, 0)), "needs %d" % int(r["in"][id]))
	_bar = ProgressBar.new()
	_bar.max_value = 1.0
	_bar.step = 0.001
	_bar.custom_minimum_size = Vector2(140, 22)
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_bar)
	for id: String in r["out"]:
		_box(row, "out", id, int(e["out"].get(id, 0)), "makes %d" % int(r["out"][id]))
	_live = UiKit.label("", 14)
	_live.autowrap_mode = TextServer.AUTOWRAP_WORD
	_live.custom_minimum_size = Vector2(panel.text_width(), 40)
	add_child(_live)
	_view = null
	if r.has("job") or r.has("text"):
		_view = PartView.new()
		_view.custom_minimum_size.y = 300.0
		add_child(_view)
		var j: Dictionary = ShopUnit.job_of(e["recipe"])
		_at = -2
		_view.show_job(CncText.read(j["text"], j["machine"]), 0)
	StorageTab.carried(self, panel)
	return "%s. Shift-click your items to load it, click its output to take it." % BuildingDB.display_name(kind)


func _box(row: Control, side: String, id: String, n: int, text: String) -> void:
	var col: VBoxContainer = VBoxContainer.new()
	row.add_child(col)
	var slot: ItemSlot = ItemSlot.new([side, id], 54.0)
	slot.show_item(id, n)
	slot.hit.connect(panel.slot_hit)
	col.add_child(slot)
	_boxes.append(slot)
	col.add_child(UiKit.label(text, 11, UiKit.DIM))


func choose(id: String) -> void:
	var r: Dictionary = Processing.set_recipe(panel.session, panel.machine, id)
	if not r["ok"]:
		panel.said.emit(r["reason"])
	panel._changed()
