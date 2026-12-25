class_name LibraryPage
extends HBoxContainer
## Circuits to learn from and the player's own designs. A design is paper: building it takes the components out of the
## bag every time.

signal worked(sound: String)
signal board_asked

var session: GameSession = null
var bench: BenchPage = null
var chosen: String = "" # id of an example or design

var _list: VBoxContainer = VBoxContainer.new()
var _view: BreadCanvas = BreadCanvas.new()
var _side: VBoxContainer = VBoxContainer.new()
var _name: LineEdit = LineEdit.new()
var _note: String = ""


func _init(s: GameSession, page: BenchPage) -> void:
	session = s
	bench = page
	add_theme_constant_override("separation", 6)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left: PanelContainer = PanelContainer.new()
	left.custom_minimum_size.x = 260.0
	add_child(left)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_view)
	var right: PanelContainer = PanelContainer.new()
	right.custom_minimum_size.x = 300.0
	add_child(right)
	right.add_child(_side)
	_name.text_submitted.connect(func(t: String) -> void:
		Designs.rename(session, chosen, t)
		_name.release_focus()
		refresh())


func typing() -> bool:
	return _name.has_focus()


## The circuit that is shown, {} for a chip or program.
func circuit() -> Dictionary:
	return ElExamples.lay(chosen) if ElExamples.ALL.has(chosen) else session.designs.get(chosen, {}).get("bread", {})


func refresh() -> void:
	InventoryPanel.clear(_list)
	if chosen != "" and not ElExamples.ALL.has(chosen) and not session.designs.has(chosen):
		chosen = ""
	for x: Array in [["Your circuits", "circuit"], ["Your chips", "chip"], ["Your programs", "program"]]:
		var own: Array = session.designs.keys().filter(func(id: String) -> bool: return session.designs[id]["kind"] == x[1])
		if own.is_empty():
			continue
		_list.add_child(UiKit.label(x[0], 15, UiKit.ACCENT))
		for id: String in own:
			_entry(id, session.designs[id]["name"])
	_list.add_child(UiKit.label("Examples", 15, UiKit.ACCENT))
	for id: String in ElExamples.ALL:
		_entry(id, ElExamples.ALL[id]["name"])
	if _name.get_parent() != null:
		_name.get_parent().remove_child(_name)
	InventoryPanel.clear(_side)
	var d: Dictionary = circuit()
	_view.visible = not d.is_empty()
	if not d.is_empty():
		_view.show_design(d)
		_view.fit()
	_say_about(d)
	_side.add_child(UiKit.label("From your bench", 15, UiKit.ACCENT))
	_button("Keep this circuit", keep_circuit)
	_button("Make a chip of it", keep_chip)
	_button("Make a circuit board of it", func() -> void: board_asked.emit())
	_side.add_child(BenchView._wrapped(UiKit.label("A chip needs logic chips only, fed from + and -. The signal screws you used become its pins; a packaging press makes it.", 12, UiKit.DIM)))
	if _note != "":
		_side.add_child(BenchView._wrapped(UiKit.label(_note, 14, UiKit.WARN)))
	_note = ""


func _entry(id: String, name: String) -> void:
	var b: Button = InventoryPanel.small_button(name, func() -> void:
		chosen = id
		refresh())
	b.toggle_mode = true
	b.button_pressed = id == chosen
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	_list.add_child(b)


func _button(text: String, does: Callable) -> void:
	_side.add_child(InventoryPanel.small_button(text, does))


func _say_about(d: Dictionary) -> void:
	if chosen == "":
		_side.add_child(BenchView._wrapped(UiKit.label("Choose a circuit on the left to look at it.", 14)))
		return
	if ElExamples.ALL.has(chosen):
		_side.add_child(BenchView._wrapped(UiKit.label(ElExamples.ALL[chosen]["name"], 16, UiKit.ACCENT)))
		_side.add_child(BenchView._wrapped(UiKit.label(ElExamples.ALL[chosen]["text"], 14)))
	else:
		_name.text = session.designs[chosen]["name"]
		_side.add_child(_name)
		if session.designs[chosen]["kind"] == "chip":
			_side.add_child(BenchView._wrapped(UiKit.label("%d gates. Pins: %s" % [session.designs[chosen]["gates"], session.designs[chosen]["pins"]], 14)))
		elif session.designs[chosen]["kind"] == "program":
			_side.add_child(BenchView._wrapped(UiKit.label(String(session.designs[chosen]["text"]).left(600), 12)))
		_button("Delete", remove)
	if d.is_empty():
		return
	var lacks: Dictionary = ElWork.missing(session, d)
	_side.add_child(BenchView._wrapped(UiKit.label("It takes %s" % ItemDB.cost_text(ElWork.on_board(ElWork.plan(d))), 12, UiKit.DIM)))
	if not lacks.is_empty():
		_side.add_child(BenchView._wrapped(UiKit.label("You still need %s" % ItemDB.cost_text(lacks), 13, UiKit.WARN)))
	_button("Build it on the bench", build)


# ---------------------------------------------------------------- doing

func build() -> void:
	_note = ElWork.build(session, bench.b(), circuit())
	if _note == "":
		worked.emit("place")
		_note = "It lies on the bench."
		bench.chosen = -1
		bench.changed()
		bench.canvas.fit()
		bench.scheme.fit()
	refresh()


func keep_circuit() -> void:
	if not bench.b().has("bread") or (bench.b()["bread"]["parts"] as Array).is_empty():
		_note = "There is nothing on the bench"
	else:
		var n: int = session.designs.values().filter(func(x: Dictionary) -> bool: return x["kind"] == "circuit").size()
		var id: String = Designs.add(session, {"kind": "circuit", "name": "Circuit %d" % (n + 1), "bread": ElWork.plan(bench.b()["bread"])})
		_note = "Your library is full" if id == "" else ""
		chosen = id if id != "" else chosen
	refresh()


func keep_chip() -> void:
	if not bench.b().has("bread"):
		_note = "There is nothing on the bench"
	else:
		var n: int = session.designs.values().filter(func(x: Dictionary) -> bool: return x["kind"] == "chip").size()
		var d: Dictionary = Designs.chip_from(bench.b()["bread"], "Chip %d" % (n + 1))
		if d.has("why"):
			_note = d["why"]
		else:
			var id: String = Designs.add(session, d)
			_note = "Your library is full" if id == "" else ""
			chosen = id if id != "" else chosen
	refresh()


func remove() -> void:
	if not Designs.remove(session, chosen):
		_note = "Something is made after it: it stays"
	refresh()
