class_name PlannerTab
extends VBoxContainer
## Works a wish backwards: how many machines and how much raw material a minute it takes.

var panel: InventoryPanel = null
var item: String = "gear_wood"
var per_minute: float = 6.0
var rpm: float = 60.0
var choice: Dictionary = {} # item -> recipe the player wants it made by, "" to bring it in
var live: bool = false # what stands against the plan, instead of the plan alone
var _clock: float = 0.0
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
	_list()
	_pick.item_selected.connect(func(i: int) -> void:
		item = _ids[i]
		choice.clear()
		_draw_result())
	bar.add_child(_pick)
	_spin(bar, "a minute", 1.0, 240.0, per_minute, func(v: float) -> void: per_minute = v)
	_spin(bar, "shaft speed, rpm", RecipeDB.MIN_RPM, 400.0, rpm, func(v: float) -> void: rpm = v)
	for x: Array in [["The plan", false], ["What stands", true]]:
		var b: Button = InventoryPanel.small_button(x[0], func() -> void: show_live(x[1]))
		b.toggle_mode = true
		b.set_meta("live", x[1])
		bar.add_child(b)
	_result = VBoxContainer.new()
	add_child(_result)


func show_live(yes: bool) -> void:
	live = yes
	_draw_result()


func _process(delta: float) -> void:
	_clock -= delta
	if live and _clock <= 0.0 and is_visible_in_tree():
		_draw_result()


## Everything a machine makes. Boards of one's own come and go, each revision by itself; the steps on their way do not count.
func _list() -> void:
	_ids.clear()
	_pick.clear()
	for id: String in ItemDB.ids():
		if RecipeDB.making(id).any(func(r: String) -> bool: return not RecipeDB.by_hand(r) and RecipeDB.RECIPES[r]["at"] != RecipeDB.SITE and not RecipeDB.RECIPES[r].has("vein") and not RecipeDB.RECIPES[r].has("lost")) \
				and (id.begins_with("board_") or not Designs.STEPS.keys().any(func(x: String) -> bool: return id.begins_with(x) and not Designs.of(id).is_empty())):
			_ids.append(id)
			_pick.add_item(ItemDB.item_name(id))
	item = item if _ids.has(item) else "gear_wood"
	_pick.select(_ids.find(item))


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
	_list()
	_draw_result()
	return "Counts from the same recipes the machines use. By-products such as gravel are not reused."


func _draw_result() -> void:
	_clock = 1.0
	InventoryPanel.clear(_result)
	for b: Node in get_child(0).get_children():
		if b.has_meta("live"):
			(b as Button).button_pressed = b.get_meta("live") == live
	var p: Dictionary = FactoryStats.plan(item, per_minute, rpm, choice)
	if live:
		_draw_live(p)
		return
	var needs: Dictionary = {"shaft": 0.0, "steam": 0.0, "fire": 0.0, "current": 0.0}
	var litres: float = 0.0
	for step: Dictionary in p["steps"]:
		var r: String = step["recipe"]
		needs[step["by"]] += step["watts"]
		litres += step["litres"]
		_row(RecipeDB.RECIPES[r]["at"], "%d x %s for %s" % [step["machines"], BuildingDB.display_name(RecipeDB.RECIPES[r]["at"]).to_lower(), RecipeDB.title(r).to_lower()],
			"%.2f busy, %.1f runs a minute, %.0f W of %s%s" % [step["exact"], step["runs"], step["watts"], step["by"], ", %.1f litres" % step["litres"] if step["litres"] > 0.0 else ""], r)
	for id: String in p["raw"]:
		_row(id, "%.1f %s a minute" % [p["raw"][id], ItemDB.item_name(id).to_lower()], "to bring in", "", id if choice.get(id) == "" else "")
	var said: PackedStringArray = []
	if not (p["circles"] as Array).is_empty():
		said.append("Goes into itself and is brought in there: %s." % ", ".join((p["circles"] as Array).map(func(id: String) -> String: return ItemDB.item_name(id).to_lower())))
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
	if item.begins_with("board_"):
		said.append(for_boards(p["on_the_way"]))
	for text: String in said:
		_result.add_child(UiKit.label(text, 14, UiKit.ACCENT))


## What goes into the boards of a plan, in one sentence.
static func for_boards(way: Dictionary) -> String:
	var parts: float = 0.0
	var out: PackedStringArray = []
	for id: String in way:
		if ElParts.PARTS.has(id) or ElChips.INFO.has(id) or id.begins_with("chip_"):
			parts += way[id]
		elif id in ["copper_foil", "fine_copper_foil", "solder_paste"] or EraFive.STUFFS.values().any(func(x: Dictionary) -> bool: return x["blank"] == id):
			out.append("%.1f %s" % [way[id], ItemDB.item_name(id).to_lower()])
	return "Into the boards go %.1f components%s a minute." % [parts, ", " + ", ".join(out) if not out.is_empty() else ""]


## The plan against the machines that stand, and what holds it back.
func _draw_live(p: Dictionary) -> void:
	var a: Dictionary = panel.sim.stats.against(p)
	var most: float = per_minute * float(a["share"])
	_result.add_child(UiKit.label("What stands could make %.1f a minute at the speed it has now, and made %.1f of %.0f in the last minute." % [most, per_minute * float(a["does"]), per_minute], 15, UiKit.GOOD if float(a["does"]) >= 0.98 else UiKit.WARN))
	if a["first"] != "":
		var name_: String = a["first"]
		_result.add_child(UiKit.label("The narrow place: %s" % (RecipeDB.title(name_) if RecipeDB.RECIPES.has(name_) else ItemDB.item_name(name_)).to_lower(), 14, UiKit.WARN))
	for i in (a["steps"] as Array).size():
		var x: Dictionary = a["steps"][i]
		var need: int = p["steps"][i]["machines"]
		_live_row(RecipeDB.RECIPES[x["recipe"]]["at"], "%d of %d %s for %s" % [x["stand"], need, BuildingDB.display_name(RecipeDB.RECIPES[x["recipe"]]["at"]).to_lower(), RecipeDB.title(x["recipe"]).to_lower()], x, "runs", x["recipe"] == a["first"])
	for id: String in a["raw"]:
		_live_row(id, ItemDB.item_name(id), a["raw"][id], "pieces", id == a["first"])


func _live_row(icon: String, text: String, x: Dictionary, what: String, narrow: bool) -> void:
	_row(icon, text, ("none stands yet: wants %.1f runs a minute" if what == "runs" else "nobody makes it here: bring %.1f a minute") % x["need"] if x["stand"] == 0 else "wants %.1f %s a minute, could %.1f, did %.1f%s" % [x["need"], what, x["can"], x["does"], "\n" + x["why"] if x["why"] != "" else ""])
	var l: Label = _result.get_child(-1).get_child(2)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if narrow or x["stand"] > 0 and float(x["does"]) < float(x["need"]) * 0.98:
		l.add_theme_color_override("font_color", UiKit.WARN)


## The next way to make what this recipe makes, and after the last one: bring it in.
func other_way(id: String) -> void:
	var all: Array = FactoryStats.ways(id) + [""]
	var now: String = choice.get(id, all[0])
	choice[id] = all[(all.find(now) + 1) % all.size()]
	if choice[id] == all[0]:
		choice.erase(id)
	_draw_result()


## `of`: the recipe of this row; `back`: an item that is brought in because the player said so.
func _row(icon: String, text: String, more: String, of: String = "", back: String = "") -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.add_child(Icons.rect(icon, 36))
	var l: Label = UiKit.label(text, 15)
	l.custom_minimum_size = Vector2(330, 0)
	row.add_child(l)
	row.add_child(UiKit.label(more, 13, UiKit.DIM))
	_result.add_child(row)
	var id: String = RecipeDB.product(of) if of != "" else back
	if id != "" and id != item:
		var b: Button = InventoryPanel.small_button("Make it here" if back != "" else "Other way" if FactoryStats.ways(id).size() > 1 else "Bring it in", other_way.bind(id))
		b.tooltip_text = "%d ways to make it, or none" % FactoryStats.ways(id).size()
		row.add_child(b)
	elif of != "" and FactoryStats.ways(id).size() > 1:
		row.add_child(InventoryPanel.small_button("Other way", other_way.bind(id)))
