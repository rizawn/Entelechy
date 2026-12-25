class_name OrderBox
extends VBoxContainer
## The orders of a machine that makes finished boards: what it works on, what comes after, and a new one.

var panel: InventoryPanel = null
var recipe: String = ""
var many: int = 5

var _now: Label = UiKit.label("", 14)


func _init(p: InventoryPanel) -> void:
	panel = p
	add_theme_constant_override("separation", 6)
	add_child(UiKit.label("Orders", 14, UiKit.ACCENT))
	add_child(_now)
	var s: GameSession = p.session
	var e: Dictionary = s.crusher_entry(p.machine)
	if int(e.get("left", 0)) > 0:
		add_child(InventoryPanel.small_button("Call it off and take the parts out", func() -> void: _cancel(-1)))
	for i in (e.get("queue", []) as Array).size():
		var x: Array = e["queue"][i]
		var line: HBoxContainer = HBoxContainer.new()
		line.add_child(UiKit.label("then %d of %s" % [x[1], Designs.title(RecipeDB.product(x[0]))], 13, UiKit.DIM))
		line.add_child(InventoryPanel.small_button("Call off", _cancel.bind(i)))
		add_child(line)
	var kind: String = s.buildings[p.machine]["kind"]
	var all: Array = Orders.all(s, kind)
	if all.is_empty():
		add_child(UiKit.label("No board of yours is released for making yet: draw one at the design desk.", 13, UiKit.DIM))
		return
	recipe = e["recipe"] if all.has(e["recipe"]) else all[-1]
	var pick: OptionButton = OptionButton.new()
	pick.focus_mode = Control.FOCUS_NONE
	for id: String in all:
		pick.add_item(Designs.title(RecipeDB.product(id)))
	pick.selected = all.find(recipe)
	pick.item_selected.connect(func(i: int) -> void: recipe = all[i])
	var row: HBoxContainer = HBoxContainer.new()
	row.add_child(pick)
	var n: SpinBox = SpinBox.new()
	n.min_value = 1
	n.max_value = Orders.MOST
	n.value = many
	n.value_changed.connect(func(v: float) -> void: many = int(v))
	row.add_child(n)
	row.add_child(InventoryPanel.small_button("Order", add))
	add_child(row)


func add() -> void:
	var why: String = Orders.add(panel.session, panel.machine, recipe, many)
	if why != "":
		panel.said.emit(why)
	panel._changed()


func _cancel(i: int) -> void:
	Orders.cancel(panel.session, panel.machine, i)
	panel._changed()


func _process(_delta: float) -> void:
	if not is_visible_in_tree() or panel.machine == null or not panel.session.crushers.has(panel.machine):
		return
	var e: Dictionary = panel.session.crushers[panel.machine]
	var lacks: Dictionary = Orders.missing(e) if int(e.get("left", 0)) > 0 else {}
	_now.text = "%d of %d still to make: %s%s" % [e.get("left", 0), e.get("of", 0), Designs.title(RecipeDB.product(e["recipe"])), "" if lacks.is_empty() else ". It waits for %s" % ItemDB.cost_text(lacks)] if int(e.get("left", 0)) > 0 else "Nothing is ordered"
