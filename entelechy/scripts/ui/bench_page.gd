class_name BenchPage
extends HBoxContainer
## Building and trying a circuit: components of the bag on the left, the breadboard or the drawing of the same circuit
## in the middle with the instruments below, and on the right what is under the pointer and the current (BenchSide).
## What an action costs is in ElWork, what the circuit does in ElHouse.

signal worked(sound: String)
signal program_asked(part: int)
signal board_asked

var session: GameSession = null
var world: WorldView = null
var cell: Vector2i = Vector2i.ZERO
var canvas: BreadCanvas = BreadCanvas.new()
var scheme: SchemeCanvas = SchemeCanvas.new()
var board: PcbCanvas = PcbCanvas.new()
var drawing: bool = false # the drawing instead of the breadboard
var net: Dictionary = {}
var carry: String = ""
var turned: int = 0
var moving: int = -1 # part that is being put elsewhere
var from: Variant = null # hole or [part, pin] a wire starts at
var chosen: int = -1
var colour: int = 2
var probes: Array = [null, null, null, null, null, null, null, null] # hole or [part, pin]
var order: Array = [] # numbers of the probes that are clipped on
var note: String = ""
var instruments: Instruments = null
var side: BenchSide = null
var values: Dictionary = {} # kind of part -> value it was set to last
var stock: BenchStock = null

var _note_time: float = 0.0
var _pan: bool = false
var _drag: int = -1 # symbol that follows the pointer
var _held: int = -1 # push button that is held down
var _shown: float = 0.0
var _stamp: int = -1
var _views: HBoxContainer = HBoxContainer.new()


func _init(w: WorldView, s: GameSession) -> void:
	world = w
	session = s
	add_theme_constant_override("separation", 6)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	stock = BenchStock.new(self)
	add_child(stock)
	var mid: VBoxContainer = VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(mid)
	mid.add_child(_views)
	for c: Control in [canvas, scheme, board]:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
		c.size_flags_stretch_ratio = 2.6
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		c.gui_input.connect(_on_canvas.bind(c))
		mid.add_child(c)
	scheme.resized.connect(scheme.fit)
	instruments = Instruments.new(self)
	instruments.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid.add_child(instruments)
	side = BenchSide.new(self)
	add_child(side)


# ---------------------------------------------------------------- what is on the bench

func b() -> Dictionary:
	return session.buildings.get(cell, {})


func house() -> ElHouse:
	return world.sim.plant.boards.runs.get(cell) as ElHouse


func parts() -> Array:
	return b()["bread"]["parts"] if b().has("bread") else b().get("live", [])


func alive() -> bool:
	return house() != null and house().fed() and not house().c.state.is_empty()


## Volts that tell high from low.
func half() -> float:
	return maxf(house().screw(0) * 0.5, 1.0) if house() != null else 2.5


func node_of(x: Variant) -> int:
	if x is Array:
		return net["pins"][x[0]][x[1]] if x[0] < (net["pins"] as Array).size() and x[1] < net["pins"][x[0]].size() else -1
	return Bread.node_at(b()["bread"], net, x) if x is int and b().has("bread") else -1


func on_nodes() -> PackedInt32Array:
	var out: PackedInt32Array = []
	order = []
	for k in probes.size():
		if probes[k] != null and node_of(probes[k]) >= 0:
			order.append(k)
			out.append(node_of(probes[k]))
	return out


func open(at: Vector2i) -> void:
	if at != cell:
		probes.fill(null)
	cell = at
	chosen = -1
	drop()
	changed()
	canvas.fit()
	scheme.fit()


## Hands empty again.
func drop() -> void:
	carry = ""
	moving = -1
	from = null
	_drag = -1
	stock.fill()


## Call after every change of the board: the running circuit takes the new wiring and keeps what it remembers.
func changed(world_too: bool = false) -> void:
	var h: ElHouse = house()
	if h != null and not world_too:
		h.setup()
		session.dirty = true
	elif world_too:
		world.build.configure(cell, "lab", b().get("lab"))
	net = ElHouse.layout(b())
	if net.is_empty():
		net = {"pins": [], "strip": PackedInt32Array(range(17)), "count": 17, "at": {}}
	if chosen >= parts().size():
		chosen = -1
	_stamp = -1
	refresh()


func refresh() -> void:
	stock.fill()
	InventoryPanel.clear(_views)
	var made: bool = b().has("made")
	for x: Array in [["Circuit board" if made else "Breadboard", false], ["As a schematic", true]]:
		var t: Button = InventoryPanel.small_button(x[0], func() -> void:
			drawing = x[1]
			drop()
			refresh())
		t.toggle_mode = true
		t.button_pressed = drawing == x[1]
		_views.add_child(t)
	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_views.add_child(gap)
	_views.add_child(InventoryPanel.small_button("Show all", func() -> void:
		canvas.fit()
		scheme.fit()))
	canvas.visible = not drawing and b().has("bread")
	board.visible = not drawing and made
	scheme.visible = drawing and (made or b().has("bread"))
	instruments.refresh()
	side.refresh()
	_redraw()


func _redraw() -> void:
	var h: ElHouse = house()
	var c: ElCircuit = h.c if h != null and alive() else null
	var seen: PackedInt32Array = on_nodes()
	if canvas.visible:
		canvas.screws = 17 if ElWork.bench(b()) else ElExamples.HOUSING
		canvas.chosen = chosen
		canvas.from = from if from is int else -1
		canvas.probes = order.filter(func(k: int) -> bool: return probes[k] is int).map(func(k: int) -> Array: return [probes[k], Instruments.HUES[k]])
		canvas.show_design(b()["bread"], c)
	elif scheme.visible:
		scheme.chosen = chosen
		scheme.from = from if from is Array else []
		scheme.probes = range(seen.size()).map(func(i: int) -> Array: return [seen[i], Instruments.HUES[order[i]]])
		scheme.show_design({"parts": parts()}, net, c)
	elif board.visible:
		board.chosen = chosen
		board.show_design(Designs.of(b()["made"])["pcb"], parts(), c)


## The value a new part of this kind gets: the one that was chosen last.
func value_of(k: String) -> int:
	return values.get(k, ElParts.USUAL.get(k, 0))


## A click on an item of the bag.
func take_up(id: String) -> void:
	if Bread.BOARDS.has(id) or id.begins_with("board_"):
		say(ElWork.lay_board(session, b(), id), "place")
		changed(true)
		canvas.fit()
		scheme.fit()
		return
	drop()
	if id != ElWork.WIRE and b().has("bread"):
		carry = id
		turned = 0
	stock.fill()


# ---------------------------------------------------------------- doing

func say(why: String, sound: String = "") -> bool:
	note = why
	_note_time = 4.0
	if why == "" and sound != "":
		worked.emit(sound)
	return why == ""


func mount(p: Dictionary) -> bool:
	var ok: bool = say(ElWork.move(b(), moving, p) if moving >= 0 else ElWork.mount(session, b(), p), "place")
	if ok:
		var last: bool = moving >= 0 or (not session.is_creative() and session.inventory.count(carry) < 1)
		chosen = moving if moving >= 0 else parts().size() - 1
		if last:
			drop()
		from = null
		changed()
	return ok


func take_off(i: int) -> void:
	if b().has("made"):
		say("A soldered board is not taken apart here: use a desoldering pump")
	elif say(ElWork.take(session, b(), i), "operate"):
		chosen = -1
		drop()
		changed()


func wire(x: int, y: int) -> void:
	if say(ElWork.wire(session, b(), x, y, colour), "operate"):
		changed()


## A click on a part: chosen, and switched when it is a switch.
func operate(i: int) -> void:
	chosen = i
	var p: Dictionary = parts()[i]
	var e: Dictionary = ElParts.of(p["k"])
	if e.get("push", false) or (e["as"] == "three" and String(e["el"].get("drive", "")) == "push"):
		p["push"] = 0.4
		_held = i
	elif e["as"] == "three" and String(e["el"].get("drive", "")) == "hand":
		p["on"] = not p.get("on", e["el"].get("rest", false))
		worked.emit("operate")
	if house() != null:
		house().wake()
	side.refresh()


func turn_value(i: int, by: int) -> void:
	var p: Dictionary = parts()[i]
	var e: Dictionary = ElParts.of(p["k"])
	if not e.has("sets") or (b().has("made") and not e.get("turns", false) and not e["as"] == "pot"):
		return
	p["set"] = clampi(int(p.get("set", 0)) + by, 0, (e["sets"] as Array).size() - 1)
	values[p["k"]] = p["set"]
	worked.emit("operate")
	changed()


func clip(k: int) -> void:
	var at: Variant = null
	if canvas.visible and canvas.hole >= 0 and Bread.node_at(b()["bread"], net, canvas.hole) >= 0:
		at = canvas.hole
	elif scheme.visible and not scheme.pin.is_empty():
		at = scheme.pin
	elif scheme.visible and scheme.node >= 0:
		for i in (net["pins"] as Array).size():
			if (net["pins"][i] as PackedInt32Array).has(scheme.node):
				at = [i, (net["pins"][i] as PackedInt32Array).find(scheme.node)]
	probes[k] = null if at == null or (probes[k] != null and node_of(probes[k]) == node_of(at)) else at
	refresh()


# ---------------------------------------------------------------- input

func key(event: InputEventKey) -> bool:
	if get_viewport().gui_get_focus_owner() is LineEdit or not event.pressed:
		return false
	var c: Object = canvas if canvas.visible else scheme if scheme.visible else board
	var code: Key = event.physical_keycode
	if code >= KEY_1 and code <= KEY_8:
		clip(code - KEY_1)
		return true
	var i: int = c.part if c.part >= 0 else chosen
	match code:
		KEY_ESCAPE:
			if carry == "" and from == null and moving < 0:
				return false
			drop()
		KEY_R:
			turned = 1 - turned
			if scheme.visible and scheme.part >= 0:
				var p: Dictionary = parts()[scheme.part]
				p["q"] = (int(p.get("q", 0)) + 1) % 4
		KEY_X, KEY_DELETE:
			if b().has("made"):
				return true
			if c.part >= 0:
				take_off(c.part)
			elif canvas.visible and canvas.cord >= 0:
				if say(ElWork.unwire(session, b(), canvas.cord), "operate"):
					changed()
			elif scheme.visible and not scheme.pin.is_empty():
				_loosen(scheme.pin)
		KEY_M:
			if i >= 0 and canvas.visible:
				drop()
				moving = i
				carry = parts()[i]["k"]
				turned = int(parts()[i].get("r", 0))
		KEY_BRACKETLEFT, KEY_BRACKETRIGHT:
			var by: int = 1 if code == KEY_BRACKETRIGHT else -1
			if carry != "" and moving < 0:
				values[carry] = clampi(value_of(carry) + by, 0, maxi((ElParts.of(carry).get("sets", []) as Array).size() - 1, 0))
			elif i >= 0:
				turn_value(i, by)
		KEY_C:
			colour = (colour + 1) % 8
		KEY_SPACE:
			side.power()
		_:
			return false
	_point(c)
	_redraw()
	return true


## Takes the wires off that stand on the same metal as this leg.
func _loosen(at: Array) -> void:
	var d: Dictionary = b()["bread"]
	var own: int = Bread.metal(d, Bread.legs(d["parts"][at[0]])[at[1]])
	var n: int = 0
	for k in range((d["wires"] as Array).size() - 1, -1, -1):
		if own in [Bread.metal(d, d["wires"][k][0]), Bread.metal(d, d["wires"][k][1])] and say(ElWork.unwire(session, b(), k), "operate"):
			n += 1
	if n == 0:
		say("It is not a wire that joins this leg, it stands on the same metal as another. Move the part on the breadboard")
	changed()


func _on_canvas(event: InputEvent, c: Control) -> void:
	if event is InputEventMouseMotion:
		if _pan:
			c.move(event.relative)
		elif _drag >= 0:
			var at: Vector2i = scheme.cell(event.position)
			var p: Dictionary = parts()[_drag]
			p["x"] = clampi(at.x, 6, SchemeCanvas.WIDE - 16)
			p["y"] = clampi(at.y, 6, SchemeCanvas.TALL - 16)
			_redraw()
		c.point(event.position)
		_point(c)
	elif event is InputEventMouseButton:
		_button(event, c)


func _button(event: InputEventMouseButton, c: Control) -> void:
	get_viewport().gui_release_focus()
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
			if event.pressed:
				c.zoom(event.position, 1.12 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12)
		MOUSE_BUTTON_MIDDLE:
			_pan = event.pressed
		MOUSE_BUTTON_RIGHT:
			if event.pressed:
				if carry == "" and from == null:
					_pan = true
				drop()
				_redraw()
			else:
				_pan = false
		MOUSE_BUTTON_LEFT:
			if event.pressed:
				c.point(event.position)
				_point(c)
				if c == canvas:
					_click_bread()
				elif c == scheme:
					_click_scheme(event.position)
				elif board.part >= 0:
					operate(board.part)
			else:
				_held = -1
				if _drag >= 0:
					_drag = -1
					_redraw()


## Where the part in the hand would stand.
func _point(c: Object) -> void:
	canvas.ghost = {}
	scheme.ghost = {}
	if carry == "":
		return
	if c == scheme:
		var at: Vector2i = scheme.cell(scheme.get_local_mouse_position())
		scheme.ghost = {"k": carry, "x": at.x, "y": at.y, "set": value_of(carry), "h": 0}
	elif canvas.hole >= 0:
		canvas.ghost = _would_stand()
		canvas.bad = Bread.problem(b()["bread"], canvas.ghost, ElWork.STRIP, moving) != ""


func _would_stand() -> Dictionary:
	var p: Dictionary = {"k": carry, "h": canvas.hole, "r": turned, "set": int(parts()[moving].get("set", 0)) if moving >= 0 else value_of(carry)}
	if ElParts.pins(carry).size() == 2:
		p["h"] = from if from is int else canvas.hole
		p["h2"] = canvas.hole if from is int else canvas.hole + (3 if turned == 0 else -3)
	return p


func _click_bread() -> void:
	if carry != "":
		if canvas.hole < 0:
			return
		if ElParts.pins(carry).size() == 2 and not from is int:
			from = canvas.hole
		else:
			var p: Dictionary = _would_stand()
			if moving >= 0:
				p.erase("k")
				p.erase("set")
			mount(p)
	elif canvas.part >= 0 and not from is int:
		operate(canvas.part)
	elif canvas.hole >= 0:
		if from is int:
			wire(from, canvas.hole)
			from = null
		else:
			from = canvas.hole
	_redraw()


func _click_scheme(at: Vector2) -> void:
	if carry != "":
		var p: Dictionary = Bread.room_for(b()["bread"], carry, ElWork.STRIP)
		if p.is_empty():
			say("There is no room left on the breadboard")
			return
		p.merge({"set": value_of(carry), "x": clampi(scheme.cell(at).x, 6, SchemeCanvas.WIDE - 16), "y": clampi(scheme.cell(at).y, 6, SchemeCanvas.TALL - 16)}, true)
		mount(p)
	elif b().has("made"):
		if scheme.part >= 0:
			operate(scheme.part)
	elif not scheme.pin.is_empty() or (from is Array and scheme.node >= 0):
		if from is Array:
			var legs: PackedInt32Array = Bread.legs(parts()[from[0]])
			var to: int = Bread.legs(parts()[scheme.pin[0]])[scheme.pin[1]] if not scheme.pin.is_empty() else Bread.free_hole(b()["bread"], net, scheme.node, ElWork.STRIP)
			if to >= 0 and say(ElWork.join(session, b(), legs[from[1]], to), "operate"):
				changed()
			from = null
		else:
			from = scheme.pin.duplicate()
	elif scheme.part >= 0:
		from = null
		operate(scheme.part)
		_drag = scheme.part
	_redraw()


## Joins a pin of the drawing to a screw: +, - or a signal.
func to_screw(screw: int) -> void:
	if from is Array and b().has("bread"):
		if say(ElWork.join(session, b(), Bread.legs(parts()[from[0]])[from[1]], Bread.hole(Bread.STRIP, screw)), "operate"):
			changed()
		from = null
		_redraw()


# ---------------------------------------------------------------- showing

func _process(delta: float) -> void:
	if not is_visible_in_tree() or not session.buildings.has(cell):
		return
	_note_time -= delta
	if _held >= 0 and _held < parts().size():
		parts()[_held]["push"] = 0.4
	_shown += delta
	if _shown < 0.1:
		return
	_shown = 0.0
	var h: ElHouse = house()
	if h != null:
		h.listen(on_nodes())
		var now: int = session.inventory.total_items()
		if now != _stamp:
			_stamp = now
			stock.fill()
	_redraw()
	instruments.show_now()
	side.show_now()


func noted() -> String:
	return note if _note_time > 0.0 else ""
