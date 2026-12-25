class_name PcbPage
extends HBoxContainer
## Drawing circuit boards: the parts and nets come from a breadboard and are fixed, the player sets the parts and lays
## the copper, by hand or with help. A design that keeps every rule can be released; then its items can be made.

signal worked(sound: String)

var session: GameSession = null
var canvas: PcbCanvas = PcbCanvas.new()
var id: String = ""
var moving: int = -1
var note: String = ""

var _list: VBoxContainer = VBoxContainer.new()
var _loose: HFlowContainer = HFlowContainer.new()
var _side: VBoxContainer = VBoxContainer.new()
var _said: Label = UiKit.label("", 13)
var _name: LineEdit = LineEdit.new()
var _pan: bool = false
var _turn: int = 0


func _init(s: GameSession) -> void:
	session = s
	add_theme_constant_override("separation", 6)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left: PanelContainer = PanelContainer.new()
	left.custom_minimum_size.x = 212.0
	add_child(left)
	var a: VBoxContainer = VBoxContainer.new()
	left.add_child(a)
	a.add_child(UiKit.label("Your boards", 15, UiKit.ACCENT))
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	a.add_child(scroll)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	a.add_child(UiKit.label("Not on the board yet", 15, UiKit.ACCENT))
	a.add_child(_loose)
	a.add_child(BenchView._wrapped(UiKit.label("Drag parts, R turns. Click a pad and lay copper from corner to corner, L changes the side, X takes copper or a part off.", 11, UiKit.DIM)))
	canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas.editing = true
	canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	canvas.gui_input.connect(_on_canvas)
	add_child(canvas)
	var right: PanelContainer = PanelContainer.new()
	right.custom_minimum_size.x = 268.0
	add_child(right)
	right.add_child(_side)
	_name.text_submitted.connect(func(t: String) -> void:
		Designs.rename(session, id, t)
		refresh())


func d() -> Dictionary:
	return session.designs[id]["pcb"] if session.designs.has(id) else {}


func fixed() -> bool:
	return id == "" or session.designs[id].get("ok", false)


func of_kind() -> Array:
	return session.designs.keys().filter(func(x: String) -> bool: return session.designs[x]["kind"] == "board" and not session.designs[x].get("lost", false))


func show_page() -> void:
	if not session.designs.has(id):
		id = of_kind()[-1] if not of_kind().is_empty() else ""
	refresh()
	canvas.fit()


## A new design of what stands on a breadboard. Returns why not.
func begin(bread: Dictionary) -> String:
	var why: String = Pcb.why_not(bread)
	if why == "":
		var made: String = Designs.add(session, {"kind": "board", "name": "Board %d" % (of_kind().size() + 1), "pcb": Pcb.from_bread(bread), "ok": false})
		why = "Your library is full" if made == "" else ""
		if made != "":
			id = made
	return why


# ---------------------------------------------------------------- doing

func arrange() -> void:
	note = "" if Pcb.arrange(d()) else "Not everything finds room: take a bigger board"
	_done()


func route() -> void:
	var left: int = Pcb.route(d())
	note = "" if left == 0 else "Put every part on the board first" if left < 0 else "%d connections found no way: move parts apart or take a bigger board" % left
	_done()


func all_of_it() -> void:
	note = "" if Pcb.make_all(d()) else "It does not fit on the biggest board"
	canvas.fit()
	_done()


func resize_to(step: int) -> void:
	var at: int = Pcb.SIZES.find([int(d()["w"]), int(d()["h"])])
	var s: Array = Pcb.SIZES[clampi(at + step, 0, Pcb.SIZES.size() - 1)]
	d()["w"] = s[0]
	d()["h"] = s[1]
	canvas.fit()
	_done()


func release() -> void:
	note = "Released. Boards of this design can be made now." if Designs.release(session, id) else "It still breaks a rule"
	worked.emit("craft" if session.designs[id].get("ok", false) else "operate")
	refresh()


func copy() -> void:
	id = Designs.add(session, {"kind": "board", "name": Designs.clean(String(session.designs[id]["name"]).left(27) + " copy"), "pcb": d().duplicate(true), "ok": false})
	show_page()


func remove() -> void:
	if Designs.remove(session, id):
		id = ""
		show_page()
	else:
		note = "Something is made after this design: it stays"
		refresh()


func _done() -> void:
	session.dirty = true
	worked.emit("operate")
	refresh()


## Copper of a part goes with it: what no longer touches is taken away by the next laying.
func put(part: int, place: Array) -> bool:
	if not _fits(part, place):
		return false
	d()["place"][part] = place
	_done()
	return true


func _fits(part: int, place: Array) -> bool:
	var box: Rect2i = Pcb.body(d()["parts"][part]["k"], place)
	if not Rect2i(0, 0, d()["w"], d()["h"]).encloses(box) or box.intersects(Rect2i(2, 0, 2 * Pcb.EDGE + 3, 5)):
		return false
	return range((d()["parts"] as Array).size()).all(func(i: int) -> bool: return i == part or (d()["place"][i] as Array).is_empty() or not Pcb.body(d()["parts"][i]["k"], d()["place"][i]).intersects(box))


# ---------------------------------------------------------------- input

func key(event: InputEventKey) -> bool:
	if get_viewport().gui_get_focus_owner() is LineEdit or not event.pressed:
		return false
	match event.physical_keycode:
		KEY_ESCAPE:
			if moving < 0 and canvas.line.is_empty():
				return false
			_drop()
		KEY_R:
			_turn = (_turn + 1) % 4
			if moving < 0 and canvas.part >= 0 and not fixed():
				var at: Array = (d()["place"][canvas.part] as Array).duplicate()
				at[2] = (int(at[2]) + 1) % 4
				put(canvas.part, at)
		KEY_L:
			_other_side()
		KEY_X, KEY_DELETE:
			_take_off()
		_:
			return false
	_point()
	return true


func _drop() -> void:
	moving = -1
	canvas.ghost = []
	canvas.line = []
	canvas.queue_redraw()


## Changes the side; a track in the hand gets a hole through the board where it is.
func _other_side() -> void:
	if int(d().get("layers", 2)) < 2:
		return
	if not canvas.line.is_empty():
		_lay()
		var at: Vector2i = canvas.line[-1]
		if not canvas._pads.has(at) and not (d()["vias"] as Array).has([at.x, at.y]):
			d()["vias"].append([at.x, at.y])
		canvas.line = [at]
	canvas.layer = 1 - canvas.layer
	refresh()


func _take_off() -> void:
	if fixed():
		return
	var t: int = canvas.track_at(canvas.cell_at)
	var via: int = (d()["vias"] as Array).find([canvas.cell_at.x, canvas.cell_at.y])
	if via >= 0:
		d()["vias"].remove_at(via)
	elif t >= 0:
		d()["tracks"].remove_at(t)
	elif canvas.part >= 0:
		d()["place"][canvas.part] = []
	else:
		return
	_done()


func _on_canvas(event: InputEvent) -> void:
	if d().is_empty():
		return
	if event is InputEventMouseMotion:
		if _pan:
			canvas.move(event.relative)
		canvas.point(event.position)
		_point()
	elif event is InputEventMouseButton:
		get_viewport().gui_release_focus()
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					canvas.zoom(event.position, 1.12 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12)
			MOUSE_BUTTON_MIDDLE:
				_pan = event.pressed
			MOUSE_BUTTON_RIGHT:
				_pan = event.pressed and moving < 0 and canvas.line.is_empty()
				if event.pressed and not _pan:
					_lay()
					_drop()
			MOUSE_BUTTON_LEFT:
				canvas.point(event.position)
				if fixed():
					return
				if event.pressed:
					_press()
				elif moving >= 0 and not canvas.ghost.is_empty() and not (d()["place"][moving] as Array).is_empty():
					put(moving, canvas.ghost[1]) # let go after dragging
					_drop()


func _press() -> void:
	if moving >= 0:
		if put(moving, [canvas.ghost[1][0], canvas.ghost[1][1], canvas.ghost[1][2]]):
			_drop()
	elif not canvas.line.is_empty():
		var to: Vector2i = PcbCanvas.straight(canvas.line[-1], canvas.cell_at)
		if to != canvas.line[-1]:
			canvas.line.append(to)
		if canvas._pads.has(to):
			_lay()
			_drop()
	elif canvas.pad.x >= 0:
		canvas.line = [canvas.pad]
		canvas.net = canvas.net_at(canvas.pad)
	elif canvas.part >= 0:
		moving = canvas.part
		canvas.chosen = canvas.part
		_turn = d()["place"][moving][2]
		_point()


## The track in the hand becomes copper.
func _lay() -> void:
	for k in canvas.line.size() - 1:
		var a: Vector2i = canvas.line[k]
		var b: Vector2i = canvas.line[k + 1]
		if (d()["tracks"] as Array).size() < Pcb.TRACK_MAX:
			d()["tracks"].append([canvas.layer, a.x, a.y, b.x, b.y])
	if canvas.line.size() > 1:
		_done()


func _point() -> void:
	if moving >= 0:
		var at: Vector2i = canvas.cell_at / 2 * 2
		canvas.ghost = [moving, [at.x, at.y, _turn]]
		canvas.bad = not _fits(moving, canvas.ghost[1])
		canvas.queue_redraw()


# ---------------------------------------------------------------- showing

func refresh() -> void:
	InventoryPanel.clear(_list)
	InventoryPanel.clear(_loose)
	for ch: Node in _side.get_children():
		_side.remove_child(ch)
		if ch != _name and ch != _said:
			ch.queue_free()
	for x: String in of_kind():
		var t: Button = InventoryPanel.small_button("%s%s" % [session.designs[x]["name"], "" if session.designs[x].get("ok", false) else "  (draft)"], func() -> void:
			id = x
			_drop()
			note = ""
			show_page())
		t.toggle_mode = true
		t.button_pressed = x == id
		t.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_list.add_child(t)
	canvas.visible = id != ""
	if id == "":
		_side.add_child(BenchView._wrapped(UiKit.label("No board yet. Build a circuit on the breadboard and press \"Make a circuit board of it\" there.", 14)))
		return
	var spots: Array = []
	var why: PackedStringArray = Pcb.check(d(), spots)
	canvas.spots = spots
	canvas.show_design(d())
	_name.text = session.designs[id]["name"]
	_side.add_child(_name)
	var squares: int = Pcb.area(d())
	_side.add_child(UiKit.label("%d by %d mm, %s" % [roundi(d()["w"] * 1.27), roundi(d()["h"] * 1.27), "copper on both sides" if d()["layers"] == 2 else "copper on one side"], 13, UiKit.DIM))
	_side.add_child(UiKit.label("%d parts, %d nets, %d tracks, %d cm²" % [(d()["parts"] as Array).size(), (d()["nets"] as Array).size(), (d()["tracks"] as Array).size(), squares], 13, UiKit.DIM))
	if not fixed():
		for i in (d()["parts"] as Array).size():
			if (d()["place"][i] as Array).is_empty():
				var slot: ItemSlot = ItemSlot.new(["", d()["parts"][i]["k"]], 42.0)
				slot.show_item(d()["parts"][i]["k"], 1, i == moving)
				slot.hit.connect(func(_s: ItemSlot, _e: InputEventMouseButton) -> void:
					moving = i
					_turn = 0
					refresh())
				_loose.add_child(slot)
		_row([["Of %s" % String(Pcb.stuff_of(d())["name"]).to_lower(), other_stuff]])
		_side.add_child(BenchView._wrapped(UiKit.label(Pcb.stuff_of(d())["desc"], 11, UiKit.DIM)))
		_row([["Smaller", resize_to.bind(-1)], ["Bigger", resize_to.bind(1)], ["Copper: %s" % ("front" if canvas.layer == 0 else "back"), _other_side]])
		_row([["Set the parts", arrange], ["Lay the copper", route]])
		_row([["Do it all", all_of_it], ["Take copper off", func() -> void:
			d()["tracks"] = []
			d()["vias"] = []
			_done()]])
	var good: bool = why.is_empty()
	_said.text = note if note != "" else ""
	_side.add_child(BenchView._wrapped(_said))
	_side.add_child(UiKit.label("Rules", 15, UiKit.ACCENT))
	_side.add_child(BenchView._wrapped(UiKit.label("All kept: this board does what your circuit does." if good else "\n".join(why), 13, UiKit.GOOD if good else UiKit.WARN)))
	if session.designs[id].has("from"):
		_drawn(good)
	if fixed():
		_side.add_child(BenchView._wrapped(UiKit.label("Released. By hand: etch and drill the bare board, then solder it, both at the electronics workbench. By machine: board printer, drill, finisher, component placer, soldering oven, board tester.", 13)))
		_row([["Copy to change it", copy], ["Delete", remove]])
	else:
		var go: Button = InventoryPanel.small_button("Release for making", release)
		go.disabled = not good
		_side.add_child(go)
		_row([["Copy", copy], ["Delete", remove]])
	note = ""


## A board that was made after a drawing: whether its copper still joins the same, and the tests on the copper itself.
func _drawn(good: bool) -> void:
	var e: Dictionary = session.designs[id]
	_side.add_child(BenchView._wrapped(UiKit.label("After %s, revision %d" % [session.designs.get(e["from"], {}).get("name", "a drawing that is gone"), e["rev"]], 13, UiKit.DIM)))
	var off: PackedStringArray = SheetDesigns.compare_board(session, id)
	if not off.is_empty():
		_side.add_child(BenchView._wrapped(UiKit.label("\n".join(off), 12, UiKit.BAD)))
	elif good:
		_row([["Try its tests on this copper", func() -> void:
			var all: Array = SheetDesigns.test_board(session, id)
			var bad: Array = all.filter(func(t: Dictionary) -> bool: return not t["ok"])
			note = "It passes every test on this copper too" if bad.is_empty() else "%s: %s" % [bad[0]["n"], bad[0]["why"]]
			refresh()]])


## The next material the board could be made of; copper that finds no room there is taken off.
func other_stuff() -> void:
	var all: Array = EraFive.STUFFS.keys()
	var next: String = all[(all.find(d().get("stuff", "")) + 1) % all.size()]
	if next == "":
		d().erase("stuff")
	else:
		d()["stuff"] = next
	if int(Pcb.stuff_of(d())["layers"]) != int(d()["layers"]):
		d()["layers"] = Pcb.stuff_of(d())["layers"]
		d()["tracks"] = []
		d()["vias"] = []
		canvas.layer = 0
	_done()


func _row(all: Array) -> void:
	var row: HFlowContainer = HFlowContainer.new()
	for x: Array in all:
		row.add_child(InventoryPanel.small_button(x[0], x[1]))
	_side.add_child(row)
