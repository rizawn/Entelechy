class_name FixturesTab
extends VBoxContainer
## The test fixtures of a laboratory: the machine that was opened or looked at last, and what it may be held at.

var panel: InventoryPanel = null
var cell: Variant = null


func _init(p: InventoryPanel) -> void:
	panel = p
	add_theme_constant_override("separation", 8)


func refresh() -> String:
	InventoryPanel.clear(self)
	var s: GameSession = panel.session
	if cell == null or not s.buildings.has(cell) or Fixtures.kinds(s.buildings[cell]["kind"]).is_empty():
		var can: Array = ["crate", "crank", "water tank", "boiler", "battery", "sensor", "controller", "robot", "machine tool"]
		return "Look at a machine and press K. These can be test fixtures: %s." % ", ".join(can)
	var b: Dictionary = s.buildings[cell]
	add_child(UiKit.label("%s at %d, %d" % [BuildingDB.display_name(b["kind"]), cell.x, BuildingDB.ground(cell).y], 16, UiKit.ACCENT))
	add_child(UiKit.label(Fixtures.say(b) if b.has("fixture") else "An ordinary machine", 13, UiKit.WARN if b.has("fixture") else UiKit.DIM))
	var row: HFlowContainer = HFlowContainer.new()
	add_child(row)
	_key(row, "Ordinary machine", not b.has("fixture"), func() -> void: put({}))
	for k: String in Fixtures.kinds(b["kind"]):
		if k in ["level", "reading"]:
			for p: int in Fixtures.STEPS:
				_key(row, "%s %d %%" % [Fixtures.NAMES[k], p], b.get("fixture", {}).get("p", -1) == p, func() -> void: put({"k": k, "p": p}))
		elif k == "source":
			var id: String = panel.plan_use.i.held()
			if id != "":
				_key(row, "Endless %s" % ItemDB.item_name(id).to_lower(), b.get("fixture", {}).get("item", "") == id, func() -> void: put({"k": k, "item": id}))
		else:
			_key(row, Fixtures.NAMES[k], b.get("fixture", {}).get("k", "") == k, func() -> void: put({"k": k}))
	return "A source gives what is in the slot you hold: put any good there from the inventory. The state of a fixture says so on the machine, and no plan or copied setting carries it."


func put(f: Dictionary) -> void:
	var v: Variant = Fixtures.read(f, panel.session.buildings[cell]["kind"]) if not f.is_empty() else null
	if f.is_empty() and panel.session.buildings[cell].get("fixture", {}).get("k", "") == "drive":
		panel.sim.set_crank_driven(cell, false)
	panel.plan_use.i.build.configure(cell, "fixture", v)
	panel.refresh(panel.session)


func _key(row: Control, text: String, on: bool, does: Callable) -> void:
	var b: Button = InventoryPanel.small_button(text, does)
	b.toggle_mode = true
	b.button_pressed = on
	row.add_child(b)
