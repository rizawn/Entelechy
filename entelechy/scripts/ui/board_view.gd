class_name BoardView
extends Control
## Standing close at an electrical workstation or control cabinet: components on the left, the board in
## the middle, the thing under the pointer on the right. The rules are in Board, the current in Circuits.

signal toggled(open: bool)
signal worked(sound: String)

const NEAR: float = 13.0 # pixels around a post that still hit it

var world: WorldView = null
var session: GameSession = null
var cell: Vector2i = Vector2i.ZERO
var carry: String = "" # component in the hand
var turned: int = 0
var from: Array = [] # [part, post] a wire starts at

var _held: int = -1 # part whose button or crank is held down
var _over: Array = [-2, -1] # [part, post] under the pointer; part -2: nothing, post -1: the part itself
var _note: String = ""
var _note_time: float = 0.0
var _stock: HFlowContainer = HFlowContainer.new()
var _facts: Label = UiKit.label("", 14)
var _switch: Button = null
var _left: PanelContainer = PanelContainer.new()
var _right: PanelContainer = PanelContainer.new()


func _init(w: WorldView, s: GameSession) -> void:
	world = w
	session = s
	visible = false
	theme = UiKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var a: VBoxContainer = _side(_left, Control.PRESET_LEFT_WIDE, 236.0)
	a.add_child(UiKit.label("Components in your bag", 17, UiKit.ACCENT))
	a.add_child(_stock)
	a.add_child(BenchView._wrapped(UiKit.label("Click one, then the board. R turns it. Click two posts to wire them, again to take the wire off. X takes off what is under the pointer.", 12, UiKit.DIM)))
	var b: VBoxContainer = _side(_right, Control.PRESET_RIGHT_WIDE, 290.0)
	_facts.custom_minimum_size.y = 260.0
	b.add_child(BenchView._wrapped(_facts))
	var row: HFlowContainer = HFlowContainer.new()
	b.add_child(row)
	_switch = InventoryPanel.small_button("Main switch", main_switch)
	row.add_child(_switch)
	row.add_child(InventoryPanel.small_button("Leave", close))


func _side(p: PanelContainer, where: LayoutPreset, w: float) -> VBoxContainer:
	p.custom_minimum_size.x = w
	add_child(p)
	p.set_anchors_and_offsets_preset(where)
	if where == PRESET_RIGHT_WIDE:
		p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	p.add_child(vb)
	return vb


# ------------------------------------------------------------------ open and close

func open(at: Vector2i) -> void:
	cell = at
	var node: Node3D = world.build.nodes[cell]
	var eye: Vector3 = Vector3(0.0, 1.34, 0.98)
	var look: Vector3 = Vector3(0.0, 1.24, 0.0)
	if _b()["kind"] == "electrical_workstation":
		eye = Vector3(0.5, 1.99, 0.7) # all eight posts of the strip between the panels
		look = Vector3(0.5, 0.86, 0.02)
	world.rig.bench_view = node.global_transform * Transform3D(Basis.looking_at(look - eye), eye)
	visible = true
	refresh()
	toggled.emit(true)


func close() -> void:
	if not visible:
		return
	visible = false
	carry = ""
	from = []
	_held = -1
	world.rig.bench_view = null
	toggled.emit(false)


func _b() -> Dictionary:
	return session.buildings[cell]


func board() -> Dictionary:
	return Board.of(_b())


# ------------------------------------------------------------------ actions, public for tests

func _keep(b: Dictionary) -> void:
	world.build.configure(cell, "board", b)
	refresh()


func mount(kind: String, x: int, y: int, r: int = 0) -> bool:
	var why: String = Board.problem(_b()["kind"], board(), kind, x, y, r)
	if why == "" and not session.is_creative() and session.inventory.count(kind) < 1:
		why = "You have no %s" % ItemDB.item_name(kind).to_lower()
	if why != "":
		_say(why)
		return false
	if not session.is_creative():
		session.inventory.remove(kind, 1)
	_keep(Board.mounted(board(), kind, x, y, r))
	worked.emit("place")
	return true


func take_off(part: int) -> void:
	var gone: Dictionary = Board.without(board(), part)
	var back: Dictionary = {board()["parts"][part]["kind"]: 1}
	var wires: int = (board()["wires"] as Array).size() - (gone["wires"] as Array).size()
	if wires > 0:
		back["control_wire"] = wires
	if not world.interaction.plant._give(back):
		return
	from = []
	_keep(gone)
	worked.emit("operate")


func wire(a: Array, b: Array) -> bool:
	if a == b:
		return false
	var r: Dictionary = Board.wired(board(), a, b)
	if r["added"]:
		if (board()["wires"] as Array).size() >= Board.WIRES_MAX:
			_say("No room for more wires")
			return false
		if not session.is_creative():
			if session.inventory.count("control_wire") < 1:
				_say("You have no control wire")
				return false
			session.inventory.remove("control_wire", 1)
	elif not world.interaction.plant._give({"control_wire": 1}):
		return false
	_keep(r["board"])
	worked.emit("operate")
	return true


## A click on a part: switch it, press it, set it, put a new wire in a fuse.
func operate(part: int) -> void:
	var p: Dictionary = board()["parts"][part]
	var el: Dictionary = EraThree.el_of(p["kind"])
	if p.get("tripped", false):
		var need: String = "" if p["kind"] == "panel_breaker" else "copper_wire"
		if need != "" and not session.is_creative():
			if session.inventory.count(need) < 1:
				_say("It takes one copper wire to mend it")
				return
			session.inventory.remove(need, 1)
		p.erase("tripped")
		p.erase("hot")
		if el.has("amps"):
			session.count_stat("breaker_reset", 1)
	elif el.get("drive", "") == "hand":
		p["on"] = not p.get("on", el.get("rest", false))
	elif el.get("drive", "") == "push" or el["type"] == "dynamo":
		_held = part
		p["push"] = CircuitUse.HOLD
		return
	elif CircuitText.settings(p["kind"]) > 0:
		p["set"] = (int(p.get("set", 0)) + 1) % CircuitText.settings(p["kind"])
	else:
		return
	_keep(board())
	worked.emit("operate")


## Cuts the board off from the cables outside.
func main_switch() -> void:
	world.build.configure(cell, "on", not _b().get("on", true))
	refresh()
	worked.emit("operate")


func _say(text: String) -> void:
	_note = text
	_note_time = 3.0


func refresh() -> void:
	InventoryPanel.clear(_stock)
	for id: String in EraThreeParts.PARTS.keys() + ["control_wire"]:
		var n: int = 1 if session.is_creative() else session.inventory.count(id)
		if n > 0:
			var slot: ItemSlot = ItemSlot.new(["", id], 48.0)
			slot.show_item(id, n, id == carry)
			slot.hit.connect(func(_s: ItemSlot, _e: InputEventMouseButton) -> void:
				carry = "" if id in [carry, "control_wire"] else id
				from = []
				refresh())
			_stock.add_child(slot)
	_switch.text = "Main switch: %s" % ("on" if _b().get("on", true) else "off")


# ------------------------------------------------------------------ input

func _input(event: InputEvent) -> void:
	if not visible or not world.is_running():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_held = -1
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_ESCAPE:
				if carry != "" or not from.is_empty():
					carry = ""
					from = []
					refresh()
				else:
					close()
			KEY_E, KEY_TAB:
				close()
			KEY_R:
				turned = (turned + 1) % 4
			KEY_X, KEY_DELETE:
				if _over[0] >= 0 and _over[1] < 0:
					take_off(_over[0])
			_:
				return
		get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_over = _hit(event.position)
	elif event is InputEventMouseButton and event.pressed:
		_over = _hit(event.position)
		if event.button_index == MOUSE_BUTTON_RIGHT:
			carry = ""
			from = []
			refresh()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_click(event.position)


func _click(at: Vector2) -> void:
	if carry != "":
		var c: Vector2i = _corner(at)
		if mount(carry, c.x, c.y, turned) and not session.is_creative() and session.inventory.count(carry) < 1:
			carry = ""
			refresh()
	elif _over[1] >= 0:
		if from.is_empty():
			from = _over.duplicate()
		else:
			wire(from, _over.duplicate())
			from = []
	elif _over[0] >= 0:
		from = []
		operate(_over[0])


## Pointer -> board steps.
func _step(at: Vector2) -> Vector2:
	var cam: Camera3D = world.rig.camera
	var f: Transform3D = (world.build.nodes[cell] as Node3D).global_transform * BoardDisplay.frame(_b()["kind"])
	var hit: Variant = Plane(f.basis.y.normalized(), f.origin).intersects_ray(cam.project_ray_origin(at), cam.project_ray_normal(at))
	if hit == null:
		return Vector2(-99, -99)
	var p: Vector3 = f.affine_inverse() * (hit as Vector3)
	return Vector2(p.x, p.z)


func _screen(p: Vector2, up: float = 0.3) -> Vector2:
	var f: Transform3D = (world.build.nodes[cell] as Node3D).global_transform * BoardDisplay.frame(_b()["kind"])
	return world.rig.camera.unproject_position(f * Vector3(p.x, up, p.y))


func _corner(at: Vector2) -> Vector2i:
	return Vector2i((_step(at) - Vector2(Board.size_of(carry, turned)) * 0.5).round())


func _hit(at: Vector2) -> Array:
	var best: Array = [-2, -1]
	var near: float = NEAR
	for part in range(-1, (board()["parts"] as Array).size()):
		for post in Board.posts(_b()["kind"], board(), part):
			var d: float = _screen(Board.post_at(_b()["kind"], board(), part, post)).distance_to(at)
			if d < near:
				near = d
				best = [part, post]
	if best[0] == -2:
		var c: Vector2i = Vector2i(_step(at).floor())
		for i in (board()["parts"] as Array).size():
			if Board.rect(board()["parts"][i]).has_point(c):
				return [i, -1]
	return best


# ------------------------------------------------------------------ showing

func _process(delta: float) -> void:
	if not visible:
		return
	if not session.buildings.has(cell) or not world.build.nodes.has(cell):
		close()
		return
	_note_time -= delta
	if _held >= 0 and _held < (board()["parts"] as Array).size():
		board()["parts"][_held]["push"] = CircuitUse.HOLD
	_facts.text = _describe()
	queue_redraw()


func _part(i: int) -> CircuitNet.Part:
	var c: Circuits = world.sim.plant.current
	if i < 0:
		return c.by_cell.get(cell)
	var all: Array = c.on_board.get(cell, [])
	return all[i] if i < all.size() else null


func _describe() -> String:
	if _note_time > 0.0:
		return _note
	if carry != "":
		return "%s\n%s" % [ItemDB.item_name(carry), ItemDB.desc(carry)]
	if _over[0] == -2:
		return "%d components, %d wires\n%s" % [(board()["parts"] as Array).size(), (board()["wires"] as Array).size(),
			"The strip at the lower edge leads outside: tie cables to the same posts." if _b().get("on", true) else "The main switch is off: the strip is cut off from the board."]
	var kind: String = _b()["kind"] if _over[0] < 0 else board()["parts"][_over[0]]["kind"]
	var p: CircuitNet.Part = _part(_over[0])
	var out: PackedStringArray = [EraThree.name_of(kind)]
	if _over[1] >= 0:
		out.append("Post %s" % EraThree.el_of(kind)["posts"][_over[1]])
		if p != null and not from.is_empty() and _part(from[0]) != null:
			out.append("%.1f V against the post you hold" % world.sim.plant.current.volts_of(_part(from[0]), from[1], p, _over[1]))
		return "\n".join(out)
	out.append(EraThreeParts.PARTS[kind]["desc"])
	if p != null:
		var read: String = CircuitText.reading(p)
		out.append(read if read != "" else "%.1f V, %.2f A, %.1f W" % [absf(p.volts), p.amps, absf(p.watts)])
		if p.type == CircuitNet.BATTERY:
			out.append("%.1f of %.0f kJ" % [float(p.b.get("charge", 0.0)) / 1000.0, p.el["kj"]])
		if p.type in [CircuitNet.DC_MOTOR, CircuitNet.DYNAMO]:
			out.append("%.0f rpm%s" % [absf(p.omega) * 60.0 / TAU, "" if p.omega >= -0.1 else ", backwards"])
		if p.fault != "":
			out.append(p.fault)
		if p.zone != null and p.zone.fault != "":
			out.append(p.zone.fault)
	var b: Dictionary = board()["parts"][_over[0]]
	if b.get("tripped", false):
		out.append("OPEN: click to set it again" if EraThree.el_of(kind).has("amps") else "BURNT OUT: click to mend it with a copper wire")
	elif EraThree.el_of(kind)["type"] == "contact":
		out.append("Worked" if b.get("in", false) else "At rest")
	if CircuitText.settings(kind) > 0:
		out.append("Set to %s" % CircuitText.setting(kind, b))
	return "\n".join(out)


func _draw() -> void:
	if not visible or not session.buildings.has(cell) or not world.build.nodes.has(cell):
		return
	var font: Font = get_theme_default_font()
	var kind: String = _b()["kind"]
	for part in range(-1, (board()["parts"] as Array).size()):
		var names: Array = EraThree.el_of(kind if part < 0 else board()["parts"][part]["kind"])["posts"]
		for post in names.size():
			var at: Vector2 = _screen(Board.post_at(kind, board(), part, post))
			var on: bool = [part, post] == _over or [part, post] == from
			draw_circle(at, 6.5 if on else 4.0, UiKit.ACCENT if on else Color(0.92, 0.84, 0.62))
			if part == _over[0] or part < 0 or on:
				draw_string_outline(font, at + Vector2(-8, -9), str(names[post]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color(0, 0, 0, 0.9))
				draw_string(font, at + Vector2(-8, -9), str(names[post]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiKit.TEXT)
	if not from.is_empty() and (from[0] < 0 or from[0] < (board()["parts"] as Array).size()):
		draw_line(_screen(Board.post_at(kind, board(), from[0], from[1])), get_local_mouse_position(), UiKit.ACCENT, 3.0, true)
	if carry != "":
		var c: Vector2 = _corner(get_local_mouse_position())
		var s: Vector2 = Board.size_of(carry, turned)
		var ok: bool = Board.problem(kind, board(), carry, int(c.x), int(c.y), turned) == ""
		var line: PackedVector2Array = []
		for k: Vector2 in [Vector2.ZERO, Vector2(s.x, 0), s, Vector2(0, s.y), Vector2.ZERO]:
			line.append(_screen(c + k, 0.0))
		draw_polyline(line, UiKit.GOOD if ok else UiKit.BAD, 3.0, true)
