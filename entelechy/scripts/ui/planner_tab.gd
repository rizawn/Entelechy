class_name PlannerTab
extends VBoxContainer
## Works a wish backwards: how many machines and how much raw material a minute it takes.

var panel: InventoryPanel = null
var item: String = "gear_wood"
var per_minute: float = 6.0
var rpm: float = 60.0
var _result: VBoxContainer = null
var _pick: OptionButton = null
var _ids: Array = []


func _init(p: InventoryPanel) -> void:
	panel = p
	add_theme_constant_override("separation", 8)
	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 10)
	add_child(bar)
	_pick = OptionButton.new()
	_pick.focus_mode = Control.FOCUS_NONE
	for id: String in ItemDB.ids():
		if RecipeDB.making(id).any(func(r: String) -> bool: return not RecipeDB.by_hand(r) and RecipeDB.RECIPES[r]["at"] != RecipeDB.SITE and not RecipeDB.RECIPES[r].has("vein")):
			_ids.append(id)
			_pick.add_item(ItemDB.item_name(id))
	_pick.select(_ids.find(item))
	_pick.item_selected.connect(func(i: int) -> void:
		item = _ids[i]
		_draw_result())
	bar.add_child(_pick)
	_spin(bar, "a minute", 1.0, 240.0, per_minute, func(v: float) -> void: per_minute = v)
	_spin(bar, "shaft speed, rpm", RecipeDB.MIN_RPM, 400.0, rpm, func(v: float) -> void: rpm = v)
	_result = VBoxContainer.new()
	add_child(_result)


func _spin(bar: Control, text: String, lo: float, hi: float, v: float, changed: Callable) -> void:
	var b: SpinBox = SpinBox.new()
	b.min_value = lo
	b.max_value = hi
	b.value = v
	b.value_changed.connect(func(n: float) -> void:
		changed.call(n)
		_draw_result())
	bar.add_child(b)
	bar.add_child(UiKit.label(text, 13, UiKit.DIM))


func refresh() -> String:
	_draw_result()
	return "Counts from the same recipes the machines use. By-products such as gravel are not reused."


func _draw_result() -> void:
	InventoryPanel.clear(_result)
	var p: Dictionary = FactoryStats.plan(item, per_minute, rpm)
	var needs: Dictionary = {"shaft": 0.0, "steam": 0.0, "fire": 0.0, "current": 0.0}
	var litres: float = 0.0
	for step: Dictionary in p["steps"]:
		var r: String = step["recipe"]
		needs[step["by"]] += step["watts"]
		litres += step["litres"]
		_row(RecipeDB.RECIPES[r]["at"], "%d x %s for %s" % [step["machines"], BuildingDB.display_name(RecipeDB.RECIPES[r]["at"]).to_lower(), RecipeDB.title(r).to_lower()],
			"%.2f busy, %.1f runs a minute, %.0f W of %s%s" % [step["exact"], step["runs"], step["watts"], step["by"], ", %.1f litres" % step["litres"] if step["litres"] > 0.0 else ""])
	for id: String in p["raw"]:
		_row(id, "%.1f %s a minute" % [p["raw"][id], ItemDB.item_name(id).to_lower()], "to bring in")
	var said: PackedStringArray = []
	if needs["shaft"] > 0.0:
		said.append("%.0f W at the shafts. Each gear mesh on the way adds 5 %%." % needs["shaft"])
	if needs["steam"] > 0.0:
		said.append("%.0f W of steam." % needs["steam"])
	if needs["fire"] > 0.0:
		said.append("%.0f W of fire: %.1f coal a minute." % [needs["fire"], needs["fire"] * 60.0 / BuildingDB.FUELS["coal"]])
	if needs["current"] > 0.0:
		said.append("%.0f W of current while all of it works." % needs["current"])
	if litres > 0.0:
		said.append("%.1f litres of water a minute." % litres)
	for text: String in said:
		_result.add_child(UiKit.label(text, 14, UiKit.ACCENT))


func _row(icon: String, text: String, more: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.add_child(Icons.rect(icon, 36))
	var l: Label = UiKit.label(text, 15)
	l.custom_minimum_size = Vector2(330, 0)
	row.add_child(l)
	row.add_child(UiKit.label(more, 13, UiKit.DIM))
	_result.add_child(row)
