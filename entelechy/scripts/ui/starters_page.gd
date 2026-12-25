class_name StartersPage
extends DeskPage
## Programs to begin with for the device one stands at: what each does, what it wants, its settings and its text. Nothing
## here runs anything: it is taken over into the editor or kept as one's own, and starts only when somebody loads it.

signal taken(text: String)

var plant: PlantSim = null
var cell: Vector2i = Vector2i.ZERO
var kind: String = ""
var chosen: String = ""
var values: Dictionary = {}

var _code: CodeEdit = CodeEdit.new()
var _line: Label = UiKit.label("", 13, UiKit.DIM)


func _init(p: PlantSim, s: GameSession) -> void:
	super(s, 270.0, 330.0)
	plant = p
	_code.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_code.gutters_draw_line_numbers = true
	_code.add_theme_font_size_override("font_size", 14)
	_code.highlight_current_line = true
	_code.editable = false
	_code.caret_changed.connect(_explain)
	middle.add_child(_code)
	middle.add_child(BenchView._wrapped(_line))
	_line.custom_minimum_size.y = 38.0


## The kind a processor on a board goes by is not that of the building it lies in.
func open(at: Vector2i, kind_: String) -> void:
	cell = at
	if kind != kind_ or chosen == "":
		kind = kind_
		choose(Starters.at(kind)[0])
	else:
		refresh()


func choose(id: String) -> void:
	chosen = id
	values = Starters.values(id, kind, null)
	refresh()


func text() -> String:
	return Starters.text(chosen, kind, values)


func lang() -> String:
	return Starters.of(chosen)["lang"]


## Whether the device can be given the text itself.
func fits() -> bool:
	return not Starters.ORDERED.has(kind) and lang() in ["asm", "plc", "robot"]


func refresh() -> void:
	DeskPage.empty(left)
	DeskPage.empty(side)
	var e: Dictionary = Starters.of(chosen)
	var level: int = 0
	for id: String in Starters.at(kind):
		if int(Starters.all()[id]["level"]) != level:
			level = Starters.all()[id]["level"]
			DeskPage.head(left, Starters.LEVELS[level])
		DeskPage.entry(left, Starters.all()[id]["name"], id == chosen, choose.bind(id))
	if Starters.ORDERED.has(kind):
		DeskPage.say(left, "This device has no program of its own: it gets its orders %s. Keep one of these and load it there." % Starters.ORDERED[kind], 12, UiKit.DIM)
	_code.syntax_highlighter = ProgramPage._colours() if lang() == "asm" else UnitPage.colours()
	_code.text = text()
	_explain()
	DeskPage.head(side, e["name"])
	DeskPage.say(side, e["does"], 14)
	DeskPage.row(side, ([["Take it over", take, null, "Into the editor. It is not loaded and nothing starts"]] if fits() else []) + [["Keep as my own", keep, null, "A copy in the library that can be changed. This one stays as it is"]])
	if note != "":
		DeskPage.say(side, note, 13, UiKit.GOOD)
	note = ""
	if not (e.get("params", {}) as Dictionary).is_empty():
		DeskPage.head(side, "Settings")
		for name: String in e["params"]:
			_setting(name, e["params"][name])
		DeskPage.row(side, [["As it was", choose.bind(chosen)]])
		if Starters.rule(chosen, values) != "":
			DeskPage.say(side, Starters.rule(chosen, values), 13, UiKit.BAD)
	if fits():
		var lacks: PackedStringArray = StarterCheck.lacks(plant, cell, lang(), text())
		if not lacks.is_empty():
			DeskPage.head(side, "Missing here")
		for why: String in lacks:
			DeskPage.say(side, why, 12, UiKit.WARN)
	for x: Array in [["It needs", "needs"], ["It gives", "gives"]]:
		DeskPage.head(side, x[0])
		for row: String in e[x[1]]:
			DeskPage.say(side, row, 12)
	DeskPage.head(side, "When something is missing")
	DeskPage.say(side, e["fails"], 12)


func _setting(name: String, p: Array) -> void:
	var says: String = p[4][values[name]] if p.size() > 4 else str(values[name])
	DeskPage.say(side, "%s: %s" % [p[3], says], 13)
	var big: int = maxi((int(p[2]) - int(p[1])) / 20, 2)
	DeskPage.row(side, [["--", change.bind(name, -big)], ["-", change.bind(name, -1)], ["+", change.bind(name, 1)], ["++", change.bind(name, big)]])


func change(name: String, by: int) -> void:
	var v: Dictionary = values.duplicate()
	v[name] = int(v[name]) + by
	values = Starters.values(chosen, kind, v)
	worked.emit("switch")
	refresh()


func _explain() -> void:
	_line.text = LineHelp.say(lang(), _code.get_line(_code.get_caret_line())) if chosen != "" else ""


func take() -> void:
	if Starters.rule(chosen, values) == "":
		taken.emit(text())
		worked.emit("craft")


func keep() -> void:
	if Starters.rule(chosen, values) != "":
		return
	var id: String = Starters.keep(session, chosen, kind, values)
	note = "Your library is full" if id == "" else "Kept as \"%s\". %s" % [session.designs[id]["name"], _next(id)]
	worked.emit("craft" if id != "" else "operate")
	refresh()


func _next(id: String) -> String:
	if lang() == "asm":
		return "It is in the list of the editor now."
	if lang() in ["job", "machine"]:
		var n: int = Plans.freeze(session, id, Plans.examine(lang(), session.designs[id]["text"], session.designs[id]["tests"]))
		return "It passed its tests: choose it %s." % ("among the recipes of the machine" if lang() == "job" else "at the assembly bench") if n > 0 else "Look at it at Plans, on the desk."
	return "Change and test it at Plans, on the desk."
