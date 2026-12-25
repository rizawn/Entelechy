class_name UnitPage
extends DeskPage
## Standing at a controller or robot: its program as text and as a ladder, what it is doing now, and everything that
## can be done with it. Loading, stopping and watching go through PlcUnit and RobotUnit.

var world: WorldView = null
var plant: PlantSim = null
var cell: Vector2i = Vector2i.ZERO

var _code: CodeEdit = CodeEdit.new()
var _rungs: RungPanel = RungPanel.new()
var _teach: RobotTeach = RobotTeach.new()
var _said: Label = UiKit.label("", 13)
var _help: Label = UiKit.label("", 12, UiKit.DIM)
var _live: Label = UiKit.label("", 14)
var _values: Label = UiKit.label("", 13)
var _head: HFlowContainer = HFlowContainer.new()
var _look: String = "Text" # or "Ladder", "Blocks"; "Teach" for a robot
var _line: int = -1


func _init(w: WorldView, s: GameSession) -> void:
	super(s, 270.0, 300.0)
	world = w
	plant = w.sim.plant
	middle.add_child(_head)
	_code.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_code.gutters_draw_line_numbers = true
	_code.add_theme_font_size_override("font_size", 14)
	_code.highlight_current_line = true
	_code.syntax_highlighter = colours()
	middle.add_child(_code)
	for x: Array in [[_rungs, _rungs.changed], [_teach, _teach.taught]]:
		(x[1] as Signal).connect(func(text: String) -> void:
			_code.text = text
			_said.text = "Not loaded yet: this is only written here.")
		middle.add_child(x[0])
	middle.add_child(BenchView._wrapped(_help))
	middle.add_child(BenchView._wrapped(_said))
	_code.caret_changed.connect(func() -> void: _help.text = LineHelp.say(sort(), _code.get_line(_code.get_caret_line())))
	_said.custom_minimum_size.y = 36.0


static func colours() -> CodeHighlighter:
	var h: CodeHighlighter = CodeHighlighter.new()
	h.number_color = Color("e6c26e")
	h.symbol_color = Color("b7b0a3")
	h.function_color = UiKit.TEXT
	h.member_variable_color = UiKit.TEXT
	for w: String in Array(StText.WORDS) + Array(PlcText.KEYWORDS) + Array(RobotText.WORDS) + ["unit", "wire", "robot", "plc", "machine", "store"]:
		h.add_keyword_color(w, Color("8fd0c8"))
	h.add_color_region("//", "", Color("7f8a80"), true)
	h.add_color_region("\"", "\"", Color("ef9f86"))
	return h


func b() -> Dictionary:
	return session.buildings.get(cell, {})


func run() -> Object:
	return plant.boards.runs.get(cell)


func is_robot() -> bool:
	return run() is RobotUnit


func sort() -> String:
	return "robot" if is_robot() else "plc"


func open(at: Vector2i) -> void:
	cell = at
	_look = "Text"
	_code.text = b().get("text", "")
	_code.clear_undo_history()
	_said.text = ""
	_line = -1
	refresh()


func typing() -> bool:
	return _code.has_focus() or super()


## Takes a text over into the editor, as when a plan is brought from the library.
func take(text: String) -> void:
	_code.text = text
	_said.text = "Not loaded yet: this is only written here."
	refresh()


func refresh() -> void:
	DeskPage.empty(left)
	DeskPage.empty(side, [_live, _values])
	InventoryPanel.clear(_head)
	if b().is_empty() or run() == null:
		return
	var stopped: bool = b().get("paused", false)
	for x: Array in [["Load it", load_it], ["Go" if stopped else "Stop", func() -> void: hold(not stopped)], ["The one before", func() -> void: take(b().get("was", ""))]]:
		_head.add_child(InventoryPanel.small_button(x[0], x[1]))
	if is_robot():
		_head.add_child(InventoryPanel.small_button("On after a fault", func() -> void:
			run().core.reset()
			done("")))
		_head.add_child(InventoryPanel.small_button("One line", func() -> void:
			b()["paused"] = true
			run().core.s["go"] = true
			run().core.one = true
			done("")))
		_head.add_child(InventoryPanel.small_button("From the beginning", func() -> void:
			run().core.restart()
			done("")))
	else:
		_head.add_child(InventoryPanel.small_button("One round", func() -> void:
			if not b().get("paused", false):
				hold(true)
			run().one_scan()
			show_now()))
	for look: String in ["Text", "Teach"] if is_robot() else ["Text", "Ladder", "Blocks"]:
		var l: Button = InventoryPanel.small_button(look, func() -> void:
			_look = look
			refresh())
		l.toggle_mode = true
		l.button_pressed = _look == look
		_head.add_child(l)
	_head.add_child(InventoryPanel.small_button("Keep as a plan", keep))
	_code.visible = _look == "Text"
	_help.visible = _code.visible
	_teach.visible = _look == "Teach"
	_rungs.visible = not _code.visible and not _teach.visible
	if _teach.visible:
		_teach.show_robot(run(), _code.text)
	if _rungs.visible:
		_rungs.show_text(_code.text, run().core if _code.text == b().get("text", "") else null, _look == "Blocks")
	DeskPage.head(side, "Now")
	side.add_child(BenchView._wrapped(_live))
	side.add_child(BenchView._wrapped(_values))
	if is_robot():
		_robot()
	else:
		_controller()
	if note != "":
		DeskPage.say(left, note, 14, UiKit.WARN)
	note = ""
	show_now()


func hold(yes: bool) -> void:
	if yes:
		b()["paused"] = true
	else:
		b().erase("paused")
		if is_robot():
			run().core.one = false
			run().core.s["go"] = true
	done("")


func done(why: String) -> void:
	note = why
	session.dirty = true
	worked.emit("switch" if why == "" else "operate")
	refresh()


func load_it() -> void:
	for l in _code.get_line_count():
		_code.set_line_background_color(l, Color(0, 0, 0, 0))
	var bad: Array = Plans.faults(sort(), _code.text)
	for f: Array in bad:
		if int(f[0]) >= 1 and int(f[0]) <= _code.get_line_count():
			_code.set_line_background_color(int(f[0]) - 1, Color(0.6, 0.15, 0.1, 0.35))
	var why: String = "\n".join(bad.slice(0, 3).map(func(f: Array) -> String: return "Line %d: %s" % f)) if not bad.is_empty() else run().deploy(_code.text)
	if not bad.is_empty() and int(bad[0][0]) >= 1:
		_code.set_caret_line(mini(int(bad[0][0]), _code.get_line_count()) - 1)
	_said.text = why if why != "" else "Loaded. It is stopped: press Go." if b().get("paused", false) else "Loaded."
	_said.add_theme_color_override("font_color", UiKit.GOOD if why == "" else UiKit.BAD)
	worked.emit("craft" if why == "" else "operate")
	refresh()


func keep() -> void:
	var id: String = Designs.add(session, Plans.fresh(sort(), "%s %d" % [Plans.SORTS[sort()].get_slice(" ", 0), session.designs.size() + 1], _code.text))
	_said.text = "Your library is full" if id == "" else "Kept as \"%s\". Give it a name and tests at Plans." % session.designs[id]["name"]


# ---------------------------------------------------------------- controller

func _controller() -> void:
	var u: PlcUnit = run()
	DeskPage.head(left, "Its row")
	if u.row["slots"].is_empty():
		DeskPage.say(left, "No modules yet. Put them side by side to its right, turned the same way.", 13, UiKit.DIM)
	for i in u.row["slots"].size():
		var kind: String = session.buildings[u.row["slots"][i]]["kind"]
		var on: Array = u.core.prog.tags.keys().filter(func(n: String) -> bool: return u.core.prog.tags[n].get("slot", 0) == i + 1)
		DeskPage.say(left, "%d  %s" % [i + 1, BuildingDB.display_name(kind)], 13)
		if not on.is_empty():
			DeskPage.say(left, "     " + ", ".join(on.map(func(n: String) -> String: return "%d %s" % [u.core.prog.tags[n]["ch"], n])), 11, UiKit.DIM)
	var need: Dictionary = PlcText.read(_code.text).modules()
	for slot: int in need:
		if slot > u.row["slots"].size() or not (PlcText.MODULE[need[slot][0]] as Array).has(PlcRack.MODULES[session.buildings[u.row["slots"][slot - 1]]["kind"]][0]):
			DeskPage.say(left, "The text wants at place %d: %s" % [slot, " or ".join((PlcText.MODULE[need[slot][0]] as Array).map(func(m: String) -> String: return m.replace("_", " ") + " module"))], 12, UiKit.WARN)
	DeskPage.head(left, "Memory module")
	if b().get("memory", false):
		DeskPage.row(left, [["Take it out", func() -> void:
			var why: String = ElWork.give(session, {"plc_memory": 1})
			if why == "":
				b()["memory"] = false
			done(why)]])
	else:
		DeskPage.row(left, [["Put one in", func() -> void:
			var why: String = ElWork.pay(session, {"plc_memory": 1})
			if why == "":
				b()["memory"] = true
			done(why)]])
		DeskPage.say(left, "Without it everything marked \"keep\" begins anew after a loss of current. Set points and switches stay anyway.", 11, UiKit.DIM)
	if not u.log_.is_empty():
		DeskPage.head(left, "Last alarms")
		for a: Array in u.log_.slice(-8):
			DeskPage.say(left, "%s %s" % [a[1], "came" if a[2] else "went"], 12, UiKit.WARN if a[2] else UiKit.DIM)


# ---------------------------------------------------------------- robot

func _robot() -> void:
	var u: RobotUnit = run()
	var k: Dictionary = RobotArm.KINDS[u.arm()]
	DeskPage.say(left, "%s robot: begin its program with \"arm %s\"." % [k["name"], u.arm()], 13)
	DeskPage.say(left, "Lifts %.0f kg. Joints: %s." % [k["kg"], ", ".join((k["joints"] as Array).map(func(j: Array) -> String: return "%s %s to %s" % [j[0], j[1], j[2]]))], 11, UiKit.DIM)
	DeskPage.head(left, "Tool")
	DeskPage.say(left, ItemDB.item_name(u.core.s["tool"]) if u.core.s["tool"] != "" else "Nothing at its flange", 13)
	if u.core.s["tool"] != "":
		DeskPage.row(left, [["Take it off", func() -> void: done(u.fit_tool(""))]])
	else:
		DeskPage.row(left, Array(RobotText.TOOLS).filter(func(t: String) -> bool: return session.is_creative() or session.inventory.count(t) > 0).map(func(t: String) -> Array: return [ItemDB.item_name(t), func() -> void: done(u.fit_tool(t))]))
	if not (b().get("tray", {}) as Dictionary).is_empty():
		DeskPage.say(left, "At its foot lies %s" % ItemDB.cost_text(b()["tray"]), 12, UiKit.WARN)
		DeskPage.row(left, [["Pick it up", func() -> void:
			var why: String = ElWork.give(session, b()["tray"])
			if why == "":
				b().erase("tray")
			done(why)]])
	DeskPage.head(left, "Around it")
	DeskPage.say(left, "Write a place as: place NAME kind ahead right. A click puts the line into the text.", 11, UiKit.DIM)
	for x: Array in u.around():
		DeskPage.entry(left, "%d %d  %s%s" % [x[0].x, x[0].y, BuildingDB.display_name(x[1]), "" if x[2] == "" else "  (out of reach)"], false, func() -> void:
			_code.insert_line_at(_code.get_caret_line(), "place %s %s %d %d" % [String(x[1]).to_upper(), x[1], x[0].x, x[0].y]), UiKit.TEXT if x[2] == "" else UiKit.TEXT_OFF)


# ---------------------------------------------------------------- now

func show_now() -> void:
	if b().is_empty() or run() == null:
		return
	_live.text = run().state()
	var core: PlcCore = run().core.core if is_robot() else run().core
	var rows: PackedStringArray = []
	if is_robot():
		var s: Dictionary = run().core.s
		var at: Vector3 = RobotArm.place(run().arm(), s["j"])
		rows.append("Tool %.2f m ahead, %.2f right, %.2f up" % [at.x, at.y, at.z])
		rows.append("Holds %s" % ("%s x %d" % [ItemDB.item_name(s["held"]), s["many"]] if s["held"] != "" else "nothing"))
		rows.append("Carried %d" % int(s["sum"]))
		var l: int = run().core.prog.lines[s["at"]] - 1 if int(s["at"]) < run().core.prog.lines.size() else -1
		if _code.text == b().get("text", "") and l != _line:
			if _line >= 0 and _line < _code.get_line_count():
				_code.set_line_background_color(_line, Color(0, 0, 0, 0))
			if l >= 0 and l < _code.get_line_count():
				_code.set_line_background_color(l, Color(0.35, 0.3, 0.1, 0.6))
			_line = l
	for name: String in core.prog.tags:
		var t: Dictionary = core.prog.tags[name]
		if t["k"] == "own" and name != "MATH" or name.begins_with("_") or name.contains(".") and core.get_(name) == 0:
			continue
		rows.append("%s  %s" % [name, str(core.get_(name)) if t["t"] == "n" else "on" if core.get_(name) != 0 else "-"])
	_values.text = "\n".join(rows.slice(0, 60))
	if _rungs.visible:
		_rungs.view.queue_redraw()
