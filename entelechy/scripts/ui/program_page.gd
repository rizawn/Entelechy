class_name ProgramPage
extends HBoxContainer
## Writing a program and watching the machine that runs it: text on the left, what the processor holds on the right,
## its terminal below. Everything goes through ElProgram.

signal worked(sound: String)

const FLAGS: Array = ["Z", "N", "C"]

var session: GameSession = null
var plant: PlantSim = null
var it: ElProgram = null

var _pick: OptionButton = OptionButton.new()
var _code: CodeEdit = CodeEdit.new()
var _said: Label = UiKit.label("", 13)
var _line: Label = UiKit.label("", 12, UiKit.DIM)
var _screen: Label = UiKit.label("", 14, Color("a6e8a0"))
var _glass: PanelContainer = PanelContainer.new()
var _regs: Label = UiKit.label("", 13)
var _next: Label = UiKit.label("", 13)
var _mem: Label = UiKit.label("", 12)
var _plate: Label = UiKit.label("", 13)
var _inside: VBoxContainer = VBoxContainer.new()
var _book: ScrollContainer = ScrollContainer.new()
var _buttons: HFlowContainer = HFlowContainer.new()
var _sockets: HFlowContainer = HFlowContainer.new()
var _from: int = 0x800
var _line_of: Dictionary = {}
var _marked: int = -1
var _ids: Array = []


func _init(p: PlantSim, s: GameSession) -> void:
	plant = p
	session = s
	add_theme_constant_override("separation", 6)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var mono: Font = UiKit.theme().get_font("font", "ReadoutLabel") if UiKit.theme().has_font("font", "ReadoutLabel") else get_theme_default_font()
	var left: PanelContainer = PanelContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.25
	add_child(left)
	var a: VBoxContainer = VBoxContainer.new()
	left.add_child(a)
	var top: HBoxContainer = HBoxContainer.new()
	a.add_child(top)
	_pick.focus_mode = Control.FOCUS_NONE
	_pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pick.clip_text = true
	_pick.fit_to_longest_item = false
	_pick.item_selected.connect(_take_program)
	top.add_child(_pick)
	top.add_child(InventoryPanel.small_button("Load it", load_it))
	top.add_child(InventoryPanel.small_button("Keep in library", keep_it))
	_code.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_code.gutters_draw_line_numbers = true
	_code.add_theme_font_override("font", mono)
	_code.add_theme_font_size_override("font_size", 14)
	_code.highlight_current_line = true
	_code.syntax_highlighter = _colours()
	_code.caret_changed.connect(func() -> void: _line.text = LineHelp.say("asm", _code.get_line(_code.get_caret_line())))
	a.add_child(_code)
	a.add_child(BenchView._wrapped(_line))
	a.add_child(BenchView._wrapped(_said))
	_said.custom_minimum_size.y = 38.0
	var right: PanelContainer = PanelContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(right)
	var c: VBoxContainer = VBoxContainer.new()
	right.add_child(c)
	c.add_child(_sockets)
	c.add_child(_buttons)
	for l: Label in [_regs, _next, _mem, _screen]:
		l.add_theme_font_override("font", mono)
	c.add_child(_inside)
	var now: HBoxContainer = HBoxContainer.new()
	now.add_theme_constant_override("separation", 22)
	_inside.add_child(now)
	now.add_child(_regs)
	now.add_child(_next)
	var row: HBoxContainer = HBoxContainer.new()
	_inside.add_child(row)
	row.add_child(UiKit.label("Memory", 13, UiKit.ACCENT))
	row.add_child(InventoryPanel.small_button("<", func() -> void: _from = maxi(_from - 0x40, 0)))
	row.add_child(InventoryPanel.small_button(">", func() -> void: _from = mini(_from + 0x40, 0xFC0)))
	row.add_child(InventoryPanel.small_button("Program", func() -> void: _from = 0))
	row.add_child(InventoryPanel.small_button("Data", func() -> void: _from = 0x800))
	_inside.add_child(_mem)
	_book.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_book.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_book.visible = false
	_plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_book.add_child(BenchView._wrapped(_plate))
	c.add_child(_book)
	c.add_child(UiKit.label("Terminal: click it, then type", 13, UiKit.ACCENT))
	_glass.add_theme_stylebox_override("panel", UiKit.box(Color("0b130d"), Color("3b4a3d"), 4, 10))
	_glass.focus_mode = Control.FOCUS_CLICK
	_glass.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_glass.gui_input.connect(_typed)
	_glass.focus_entered.connect(func() -> void: _glass.add_theme_stylebox_override("panel", UiKit.box(Color("0b130d"), UiKit.ACCENT, 4, 10)))
	_glass.focus_exited.connect(func() -> void: _glass.add_theme_stylebox_override("panel", UiKit.box(Color("0b130d"), Color("3b4a3d"), 4, 10)))
	_screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_screen.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_screen.clip_text = true
	_screen.add_theme_constant_override("line_spacing", 0)
	_glass.add_child(_screen)
	c.add_child(_glass)


static func _colours() -> CodeHighlighter:
	var h: CodeHighlighter = CodeHighlighter.new()
	h.number_color = Color("e6c26e")
	h.symbol_color = Color("b7b0a3")
	h.function_color = UiKit.TEXT
	h.member_variable_color = UiKit.TEXT
	for w: String in Assembler.PLAIN.keys() + Assembler.WITH.keys():
		h.add_keyword_color(w, Color("8fd0c8"))
	h.add_color_region(";", "", Color("7f8a80"), true)
	h.add_color_region("\"", "\"", Color("ef9f86"))
	h.add_color_region("'", "'", Color("ef9f86"))
	return h


# ---------------------------------------------------------------- open

func open(at: Vector2i, part: int = -1) -> void:
	it = ElProgram.new(plant, at, part)
	_from = 0x800
	_marked = -1
	if not it.valid():
		return
	_code.text = it.text()
	_code.clear_undo_history()
	_line_of = Assembler.build(_code.text, it.room())["line_of"] if _code.text != "" else {}
	_said.text = ""
	refresh()


func typing() -> bool:
	return _code.has_focus() or _glass.has_focus()


func refresh() -> void:
	if it == null or not it.valid():
		return
	_ids = ["", ""]
	_pick.clear()
	_pick.add_item("Take a program ...")
	_pick.add_item("Empty")
	for id: String in ProgramBook.of(it.kind()):
		_ids.append(id)
		_pick.add_item(ProgramBook.ALL[id]["name"])
	for id: String in session.designs:
		if session.designs[id]["kind"] == "program":
			_ids.append(id)
			_pick.add_item("Yours: %s" % session.designs[id]["name"])
	InventoryPanel.clear(_buttons)
	for x: Array in [["Go on" if it.held() else "Stop", func() -> void: it.hold(not it.held())], ["One instruction", _step], ["From the start", it.restart]]:
		_buttons.add_child(InventoryPanel.small_button(x[0], func() -> void:
			x[1].call()
			worked.emit("switch")
			refresh()))
	var help: Button = InventoryPanel.small_button("Words and ports", func() -> void:
		_book.visible = not _book.visible
		_inside.visible = not _book.visible)
	help.toggle_mode = true
	help.button_pressed = _book.visible
	_buttons.add_child(help)
	InventoryPanel.clear(_sockets)
	_sockets.visible = it.kind() == "computer"
	if _sockets.visible:
		var in_it: Dictionary = it.b().get("slots", {})
		_sockets.add_child(InventoryPanel.small_button("Switched on" if it.b().get("on", true) else "Switched off", func() -> void:
			it.b()["on"] = not it.b().get("on", true)
			_socket("")))
		for chip: String in ElComputer.SLOTS:
			_sockets.add_child(InventoryPanel.small_button("%s %d/%d" % [ItemDB.item_name(chip), int(in_it.get(chip, 0)), ElComputer.SLOTS[chip]], func() -> void: _socket(ElWork.fit(session, it.b(), chip))))
			if int(in_it.get(chip, 0)) > 0:
				_sockets.add_child(InventoryPanel.small_button("out", func() -> void: _socket(ElWork.pull(session, it.b(), chip))))
	var lines: PackedStringArray = []
	if it.part < 0 and it.run() is ElBrain:
		lines.append("Posts: " + ControllerBook.wiring(BuildingDB.INFO[it.b()["kind"]]["own"]))
	for p: int in it.ports():
		lines.append("Port %d  %s" % [p, it.ports()[p]])
	lines.append("")
	for w: String in Assembler.MEANS:
		lines.append("%s  %s" % [w, Assembler.MEANS[w]])
	_plate.text = "\n".join(lines)
	show_now()


func _socket(why: String) -> void:
	_said.text = why
	session.dirty = true
	it.run().setup()
	worked.emit("place" if why == "" else "operate")
	refresh()


func _step() -> void:
	if not it.held():
		it.hold(true)
	it.step()


func _take_program(n: int) -> void:
	var id: String = _ids[n]
	if n == 1:
		_code.text = ""
	elif n > 1:
		_code.text = ProgramBook.ALL[id]["text"] if ProgramBook.ALL.has(id) else session.designs[id]["text"]
		_said.text = ProgramBook.ALL[id]["about"] if ProgramBook.ALL.has(id) else ""
	_pick.select(0)


## Takes a text over into the editor without loading it.
func take(text: String) -> void:
	_code.text = text
	_said.text = "Not loaded yet: this is only written here."
	_said.add_theme_color_override("font_color", UiKit.TEXT)


func load_it() -> void:
	var made: Dictionary = it.write(_code.text)
	var errors: Array = made["errors"]
	for l in _code.get_line_count():
		_code.set_line_background_color(l, Color(0, 0, 0, 0))
	if errors.is_empty():
		_line_of = made["line_of"]
		_said.text = "Loaded: %d of %d bytes." % [(made["bytes"] as PackedByteArray).size(), it.room()]
	else:
		_said.text = "\n".join(errors.slice(0, 3).map(func(e: Array) -> String: return "Line %d: %s" % [e[0], e[1]]))
		_code.set_caret_line(int(errors[0][0]) - 1)
		for e: Array in errors:
			if int(e[0]) <= _code.get_line_count():
				_code.set_line_background_color(int(e[0]) - 1, Color(0.6, 0.15, 0.1, 0.35))
	_said.add_theme_color_override("font_color", UiKit.GOOD if errors.is_empty() else UiKit.BAD)
	worked.emit("craft" if errors.is_empty() else "operate")
	refresh()


func keep_it() -> void:
	var first: String = _code.text.get_slice("\n", 0).trim_prefix(";").strip_edges()
	var id: String = Designs.add(session, {"kind": "program", "name": Designs.clean(first if first != "" else "Program"), "text": _code.text.left(Assembler.TEXT_MAX)})
	_said.text = "Your library is full" if id == "" else "Kept as \"%s\"." % session.designs[id]["name"]
	refresh()


func _typed(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and _glass.has_focus():
		if event.keycode == KEY_ESCAPE:
			_glass.release_focus()
		elif event.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			it.press(10)
		elif event.keycode == KEY_BACKSPACE:
			it.press(8)
		elif event.unicode >= 32 and event.unicode < 127:
			it.press(event.unicode)
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- what the machine does

func show_now() -> void:
	if it == null or not it.valid():
		return
	var c: Processor = it.cpu()
	var why: String = ""
	if it.run() is ElComputer:
		why = ElComputer.missing(it.b())
		if why == "" and not it.alive():
			why = "WAITING FOR POWER: it wants 230 V at L and N" if it.b().get("on", true) else "SWITCHED OFF"
	elif not it.alive():
		why = "NO SUPPLY"
	var state: String = why if why != "" else Processor.STOPS[c.stopped()] if c.stopped() != 0 else "Stopped by hand" if it.held() else "Runs"
	var f: int = int(c.of("flags"))
	_regs.text = "%s\nA %02X %-3d  B %02X %-3d  X %02X %-3d\nPC %03X  SP %03X  %s\n%d instructions" % [state, int(c.of("a")), int(c.of("a")), int(c.of("b")), int(c.of("b")), int(c.of("x")), int(c.of("x")), int(c.of("pc")), int(c.of("sp")),
		" ".join(range(3).map(func(k: int) -> String: return "%s%d" % [FLAGS[k], f >> k & 1])) + ("  INT" if c.of("ie") > 0.0 else ""), int(c.of("count"))]
	var at: int = int(c.of("pc"))
	var rows: PackedStringArray = []
	var code: PackedByteArray = c.program()
	for k in 4:
		if at >= code.size():
			break
		var line: Array = Assembler.read(code, at)
		rows.append("%s%03X  %s" % ["> " if k == 0 else "  ", at, line[0]])
		at += int(line[1])
	_next.text = "\n".join(rows)
	var dump: PackedStringArray = []
	for r in 4:
		var a: int = _from + 16 * r
		var line: String = "%03X " % a
		for k in 16:
			line += " %02X" % c.byte_at(a + k)
		dump.append(line)
	_mem.text = "\n".join(dump)
	_screen.text = (it.screen() if why == "" else why) + ("_" if _glass.has_focus() and Time.get_ticks_msec() / 400 % 2 == 0 else "")
	var now: int = int(_line_of.get(int(c.of("pc")), 0)) - 1 if it.held() else -1
	if now != _marked:
		if _marked >= 0 and _marked < _code.get_line_count():
			_code.set_line_background_color(_marked, Color(0, 0, 0, 0))
		if now >= 0 and now < _code.get_line_count():
			_code.set_line_background_color(now, Color(0.35, 0.3, 0.1, 0.6))
			_code.set_caret_line(now)
		_marked = now
