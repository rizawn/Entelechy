class_name DevicePage
extends DeskPage
## What is set by hand at a device beside a machine, at the keys of a panel, and which boards stand in a rack.

var world: WorldView = null
var plant: PlantSim = null
var cell: Vector2i = Vector2i.ZERO

var _live: Label = UiKit.label("", 14)
var _posts: Label = UiKit.label("", 13, UiKit.DIM)
var _find: LineEdit = null
var _pick: int = 0 # which of the three things of a reader is chosen now
var _board: int = -1 # place of a rack that is looked at
var _table: VBoxContainer = VBoxContainer.new()


func _init(w: WorldView, s: GameSession) -> void:
	super(s, 330.0, 300.0)
	world = w
	plant = w.sim.plant
	var frame: PanelContainer = PanelContainer.new()
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(_table)
	middle.add_child(frame)
	middle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_find = LineEdit.new()
	_find.placeholder_text = "Find a thing"
	_find.text_changed.connect(func(_t: String) -> void: refresh())
	_find.text_submitted.connect(func(_t: String) -> void: _find.release_focus())


func b() -> Dictionary:
	return session.buildings.get(cell, {})


func open(at: Vector2i) -> void:
	cell = at
	_board = -1
	refresh()


func show_now() -> void:
	if b().is_empty():
		return
	_live.text = plant.sim.diagnose(cell)
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	_posts.text = "\n".join(ElGadgets.posts(p)) if BuildingDB.INFO[b()["kind"]].has("gadget") and p != null else ""


func set_value(k: String, v: Variant) -> void:
	b()[k] = v
	session.dirty = true
	worked.emit("switch")
	refresh()


func refresh() -> void:
	DeskPage.empty(left, [_find])
	DeskPage.empty(side, [_live, _posts])
	InventoryPanel.clear(_table)
	(_table.get_parent() as Control).visible = false
	if b().is_empty():
		return
	DeskPage.head(side, "Now")
	side.add_child(BenchView._wrapped(_live))
	side.add_child(BenchView._wrapped(_posts))
	DeskPage.say(left, ItemDB.desc(b()["kind"]), 13, UiKit.DIM)
	match String(BuildingDB.INFO[b()["kind"]].get("gadget", "rack")):
		"interface":
			_interface()
		"reader":
			_reader()
		"panel":
			_panel_keys()
		"rack":
			_rack()
		"zone":
			var n: int = b().get("zone", 1)
			DeskPage.head(left, "Its number")
			DeskPage.row(left, [["--", set_value.bind("zone", maxi(n - 10, 1))], ["-", set_value.bind("zone", maxi(n - 1, 1))], [str(n), refresh], ["+", set_value.bind("zone", mini(n + 1, 99))], ["++", set_value.bind("zone", mini(n + 10, 99))]])
			DeskPage.say(left, "Robots whose programs have a zone with this number go in one after the other.", 12, UiKit.DIM)
	if note != "":
		DeskPage.say(side, note, 14, UiKit.WARN)
	note = ""
	show_now()


func _interface() -> void:
	DeskPage.head(left, "Who decides")
	for m in ElGadgets.MODES.size():
		DeskPage.entry(left, ElGadgets.MODES[m].capitalize(), int(b().get("mode", 0)) == m, set_value.bind("mode", m))
	DeskPage.say(left, "Automatic: the machine works while ENABLE is high and STOP is low, and is held when the wires say nothing. By hand: it works whatever the board says. Off: it is held.", 12, UiKit.DIM)


func _reader() -> void:
	var picks: Array = b().get("picks", ["", "", ""])
	DeskPage.head(left, "Its three classes")
	for i in 3:
		DeskPage.entry(left, "Class %d: %s" % [i + 1, ItemDB.item_name(picks[i]) if picks[i] != "" else "nothing"], i == _pick, func() -> void:
			_pick = i
			refresh())
	DeskPage.say(left, "CLASS0 and CLASS1 give the number of the class: 1 is CLASS0 alone, 2 CLASS1 alone, 3 both. Whatever is none of the three is class 0.", 12, UiKit.DIM)
	left.add_child(_find)
	var words: String = _find.text.to_lower().strip_edges()
	var all: Array = ItemDB.ITEMS.keys().filter(func(id: String) -> bool: return words != "" and ItemDB.item_name(id).to_lower().contains(words) or words == "" and session.inventory.count(id) > 0)
	var box: HFlowContainer = HFlowContainer.new()
	left.add_child(box)
	for id: String in [""] + all.slice(0, 40):
		box.add_child(InventoryPanel.small_button("Nothing" if id == "" else ItemDB.item_name(id), pick.bind(id)))


func pick(id: String) -> void:
	var picks: Array = (b().get("picks", ["", "", ""]) as Array).duplicate()
	if id != "" and picks.has(id):
		picks[picks.find(id)] = ""
	picks[_pick] = id
	_pick = mini(_pick + 1, 2)
	set_value("picks", picks)


func _panel_keys() -> void:
	DeskPage.head(left, "Keys")
	for k in 4:
		var down: bool = int(b().get("keys", 0)) >> k & 1 == 1
		var springs: bool = int(b().get("springs", 0)) >> k & 1 == 1
		DeskPage.row(left, [["Key %d: %s" % [k + 1, "down" if down else "up"], press.bind(k), down],
			["Springs back" if springs else "Stays", func() -> void: set_value("springs", int(b().get("springs", 0)) ^ 1 << k), null, "What it does when it is let go"]])
	DeskPage.say(left, "KEY1 to KEY4 are high while a key is down. LAMP1 to LAMP4 light its lamps.", 12, UiKit.DIM)


func press(k: int) -> void:
	plant.boards.gadgets.press(cell, k)
	worked.emit("switch")
	refresh()


# ---------------------------------------------------------------- the rack

func _rack() -> void:
	var rack: Array = b().get("rack", range(EraFive.RACK).map(func(_i: int) -> Variant: return null))
	DeskPage.head(left, "Its places")
	for i in rack.size():
		if rack[i] == null:
			DeskPage.say(left, "Place %d is empty" % (i + 1), 13, UiKit.DIM)
			continue
		var burnt: int = (rack[i]["live"] as Array).filter(func(p: Dictionary) -> bool: return p.get("burnt", false)).size()
		DeskPage.entry(left, "%d  %s%s" % [i + 1, Designs.title(rack[i]["made"]), ", %d parts burnt" % burnt if burnt > 0 else ""], i == _board, func() -> void:
			_board = i if _board != i else -1
			refresh(), UiKit.BAD if burnt > 0 else UiKit.TEXT)
		DeskPage.row(left, [["Take it out", func() -> void: done(ElRack.take(session, b(), i))]] + ([["New parts for the burnt ones", func() -> void: done(ElWork.mend(session, rack[i]["live"]))]] if burnt > 0 else []))
	DeskPage.head(left, "Boards in your bag")
	var mine: Array = session.designs.keys().map(func(id: String) -> String: return "board_" + id).filter(func(item: String) -> bool: return session.inventory.count(item) > 0)
	for item: String in mine:
		DeskPage.entry(left, "%s  x%d" % [Designs.title(item), session.inventory.count(item)], false, func() -> void:
			var free: int = rack.find(null)
			done(ElRack.put(session, b(), free, item) if free >= 0 else "All places are taken"))
	if mine.is_empty():
		DeskPage.say(left, "None", 13, UiKit.DIM)
	_lines(rack)


func done(why: String) -> void:
	note = why
	if why == "":
		worked.emit("place")
		world.build.configure(cell, "lab", b().get("lab")) # the works and the picture in the rack see it too
	refresh()


## Which line of the backplane each screw of a board is led to. A click takes the next line, a right click the one before.
func _lines(rack: Array) -> void:
	(_table.get_parent() as Control).visible = true
	DeskPage.head(_table, "Lines of the backplane")
	DeskPage.say(_table, "Screws on the same line are joined, on every board and at the clamps of the rack. Plus and minus are joined already. Click a number to lead a screw to the next line, right click to the one before; - is no line at all.", 13, UiKit.DIM)
	var grid: GridContainer = GridContainer.new()
	grid.columns = 1 + rack.size()
	grid.add_theme_constant_override("h_separation", 14)
	_table.add_child(grid)
	grid.add_child(UiKit.label("Screw", 13, UiKit.DIM))
	for i in rack.size():
		grid.add_child(UiKit.label(Designs.title(rack[i]["made"]).left(20) if rack[i] != null else "-", 13, UiKit.ACCENT if i == _board else UiKit.TEXT))
	for screw in range(1, ElRack.LINES + 1):
		grid.add_child(UiKit.label(str(screw), 13, UiKit.DIM))
		for i in rack.size():
			if rack[i] == null:
				grid.add_child(UiKit.label("", 13))
				continue
			var line: int = rack[i]["to"][screw - 1]
			var word: String = signal_of(rack[i]["made"], screw)
			var btn: Button = InventoryPanel.small_button("%s  %s" % [str(line) if line > 0 else "-", word], func() -> void: _lead(i, screw, 1))
			btn.disabled = word == ""
			btn.gui_input.connect(func(e: InputEvent) -> void:
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT and word != "":
					_lead(i, screw, -1))
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			grid.add_child(btn)


func _lead(slot: int, screw: int, by: int) -> void:
	ElRack.lead(session, b(), slot, screw, int(b()["rack"][slot]["to"][screw - 1]) + by)
	world.build.configure(cell, "lab", b().get("lab"))
	worked.emit("switch")
	refresh()


## Name of the signal at a screw of a finished board, "" when nothing is led there.
static func signal_of(item: String, screw: int) -> String:
	var d: Dictionary = Designs.of(item)
	if d.is_empty():
		return ""
	var r: Dictionary = Designs.revision(d.get("from", ""), int(d.get("rev", 0)))
	for q: Dictionary in r.get("sheet", {}).get("ports", []):
		if q["s"] == screw:
			return q["n"]
	return "signal" if (d["pcb"]["nets"] as Array).any(func(net: Array) -> bool: return net.any(func(e: Array) -> bool: return int(e[0]) < 0 and int(e[1]) == screw + 1)) else ""
