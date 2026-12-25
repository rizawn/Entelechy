class_name LogicPage
extends DeskPage
## One output of up to six inputs: as a sentence, as a table, as a map and as gates. It helps with small circuits; the
## result is short, not proven to be the shortest, and it is tried on the solver before it is drawn.

signal drawn(design: String)

var id: String = "" # the drawing that is open, to take a table from or to put a test into
var table: LogicTable = LogicTable.from_text("Y = A & B | !C")

var _text: LineEdit = null
var _grid: GridContainer = GridContainer.new()
var _map: LogicMap = LogicMap.new()


func _init(s: GameSession) -> void:
	super(s, 330.0, 320.0)
	_text = DeskPage.field("Y = A & B | !C", 300, read)
	_text.text = table.text()
	DeskPage.head(middle, "Map")
	middle.add_child(_map)


func read(t: String) -> void:
	_text.text = t
	var next: LogicTable = LogicTable.from_text(t)
	if next.why != "":
		note = next.why
	else:
		table = next
	refresh()


func blank(many: int) -> void:
	table = LogicTable.blank(many)
	_text.text = ""
	refresh()


func turn(x: int) -> void:
	table.rows[x] = (table.rows[x] + 1) % 3
	_text.text = table.text()
	worked.emit("switch")
	refresh()


## The table of an output of the open drawing, tried out row by row.
func take(port: String) -> void:
	var t: LogicTable = LogicTable.measured(session.designs[id]["sheet"], port)
	if t.why != "":
		note = t.why
	else:
		table = t
		_text.text = t.text()
	refresh()


func draw_it(nand: bool) -> void:
	var s: Dictionary = table.sheet(nand)
	note = table.why if s.is_empty() else table.proven(s)
	if note == "":
		var d: Dictionary = SheetDesigns.fresh(table.text().left(32), "logic")
		d["sheet"] = s
		d["tests"] = [{"n": "Truth table", "t": "table", "x": _asks(), "v": 10.0}]
		var made: String = Designs.add(session, d)
		note = "The library is full" if made == "" else ""
		if made != "":
			worked.emit("craft")
			drawn.emit(made)
			return
	refresh()


func _asks() -> String:
	var free: LogicTable = LogicTable.new()
	free.names = table.names
	free.out = table.out
	for x in table.rows.size():
		free.rows.append(int(table.rows[x] == LogicTable.ANY))
	var ask: String = table.text()
	return ask if not free.rows.has(1) else "only !(%s); %s" % [free.text().get_slice("= ", 1), ask]


func add_test() -> void:
	var d: Dictionary = session.designs.get(id, {})
	if d.get("kind", "") != "sheet":
		note = "No drawing is open"
	elif (d["tests"] as Array).size() >= 32:
		note = "32 tests are the most"
	else:
		d["tests"].append({"n": "Table of %s" % table.out, "t": "table", "x": _asks(), "v": 10.0})
		session.dirty = true
		note = "It is a test of %s now" % d["name"]
	refresh()


func idle() -> void:
	var sheet: Dictionary = session.designs[id]["sheet"]
	var found: Array = LogicTable.idle_gates(sheet)
	note = "No gate was found that could go. Only drawings without memory and with up to %d inputs can be searched." % LogicTable.MOST if found.is_empty() else "It would do the same without %s. Try one at a time." % ", ".join(found.map(func(i: int) -> String: return SheetRules.title(sheet, i)))
	refresh()


func refresh() -> void:
	DeskPage.empty(left, [_text, _grid])
	DeskPage.empty(side)
	DeskPage.head(left, "What the output shall do")
	left.add_child(_text)
	DeskPage.say(left, "& and, | or, ^ either, ! not, brackets. Behind a ? stands when it does not matter.", 11, UiKit.DIM)
	DeskPage.row(left, range(1, LogicTable.MOST + 1).map(func(n: int) -> Array: return [str(n), blank.bind(n), table.names.size() == n, "An empty table with %d inputs" % n]))
	left.add_child(_grid)
	InventoryPanel.clear(_grid)
	var two: int = 2 if table.rows.size() > 16 else 1 # tables side by side
	_grid.columns = (table.names.size() + 1) * two
	for k in two:
		for i in range(table.names.size() - 1, -1, -1):
			_grid.add_child(UiKit.label(table.names[i].left(6), 12, UiKit.DIM))
		_grid.add_child(UiKit.label(table.out.left(6), 12, UiKit.ACCENT))
	var down: int = ceili(float(table.rows.size()) / two)
	for r in down:
		for k in two:
			var x: int = r + k * down
			for i in range(table.names.size() - 1, -1, -1):
				_grid.add_child(UiKit.label(str(x >> i & 1), 12, UiKit.DIM))
			_grid.add_child(InventoryPanel.small_button(["0", "1", "x"][table.rows[x]], turn.bind(x)))
	_map.table = table
	_map.queue_redraw()
	DeskPage.head(side, "A short form")
	DeskPage.say(side, table.text(), 15)
	for nand: bool in [false, true]:
		var s: Dictionary = table.sheet(nand)
		if s.is_empty():
			DeskPage.say(side, table.why, 13, UiKit.DIM)
			break
		var bill: Dictionary = SheetFlat.bill(SheetFlat.of(s))
		DeskPage.say(side, "%s: %d gates, %s" % ["NAND gates only" if nand else "Any gates", (s["parts"] as Array).size(), ItemDB.cost_text(bill)], 13)
		DeskPage.row(side, [["Draw it", draw_it.bind(nand)]])
	table.why = ""
	DeskPage.say(side, "Short, not surely the shortest. Another way to the same table may take less room or fewer chips.", 11, UiKit.DIM)
	var d: Dictionary = session.designs.get(id, {})
	if d.get("kind", "") == "sheet":
		DeskPage.head(side, d["name"])
		DeskPage.row(side, (d["sheet"]["ports"] as Array).filter(func(q: Dictionary) -> bool: return q["d"] == "out").map(func(q: Dictionary) -> Array: return ["Table of %s" % q["n"], take.bind(q["n"])]))
		DeskPage.row(side, [["Make this a test of it", add_test], ["Look for gates that do nothing", idle]])
	if note != "":
		DeskPage.say(side, note, 14, UiKit.WARN)
	note = ""


## The table with neighbours that differ in one input only: ones side by side need fewer signals.
class LogicMap extends Control:
	var table: LogicTable = null

	func _init() -> void:
		size_flags_vertical = Control.SIZE_EXPAND_FILL
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), UiKit.PANEL_LO)
		var font: Font = get_theme_default_font()
		var m: Dictionary = table.map() if table != null else {}
		if m.is_empty():
			draw_string(font, Vector2(16, 30), "A map is drawn for 2 to 4 inputs", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiKit.DIM)
			return
		var low: int = m["low"]
		var n: int = table.names.size()
		var cell: float = minf(minf((size.x - 130.0) / (m["across"] as Array).size(), (size.y - 80.0) / (m["down"] as Array).size()), 90.0)
		var at: Vector2 = Vector2(100, 50)
		var word: Callable = func(x: int, bits: int) -> String: return "".join(range(bits - 1, -1, -1).map(func(i: int) -> String: return str(x >> i & 1)))
		draw_string(font, Vector2(8, 24), "%s \\ %s" % [" ".join(range(n - 1, low - 1, -1).map(func(i: int) -> String: return table.names[i])), " ".join(range(low - 1, -1, -1).map(func(i: int) -> String: return table.names[i]))], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, UiKit.ACCENT)
		var list: Array = table.terms()
		for r in (m["down"] as Array).size():
			draw_string(font, at + Vector2(-52, cell * (r + 0.6)), word.call(m["down"][r], n - low), HORIZONTAL_ALIGNMENT_RIGHT, 40, 14, UiKit.DIM)
			for k in (m["across"] as Array).size():
				if r == 0:
					draw_string(font, at + Vector2(cell * k, -10), word.call(m["across"][k], low), HORIZONTAL_ALIGNMENT_CENTER, cell, 14, UiKit.DIM)
				var x: int = m["at"][r][k]
				var box: Rect2 = Rect2(at + Vector2(k, r) * cell, Vector2(cell, cell)).grow(-2.0)
				draw_rect(box, UiKit.PANEL_HI)
				for t in list.size(): # a frame for every term that reaches this cell
					if x & int(list[t][1]) == int(list[t][0]):
						draw_rect(box.grow(-3.0 - 4.0 * (t % 5)), Color.from_hsv(fmod(0.12 + 0.17 * t, 1.0), 0.6, 0.9), false, 2.0)
				draw_string(font, box.position + Vector2(0, box.size.y * 0.5 + 8), ["0", "1", "x"][table.rows[x]], HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 20, [UiKit.TEXT_OFF, UiKit.TEXT, UiKit.DIM][table.rows[x]])
