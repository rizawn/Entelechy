class_name PartView
extends VBoxContainer
## A look at a part before it is made: turned with the mouse, with its measures written on it; and at a job of a machine
## tool step by step: the stock, what shall come out of it, and the way of the tool.

var _port: SubViewport = SubViewport.new()
var _hold: SubViewportContainer = SubViewportContainer.new()
var _over: Control = Control.new()
var _cam: Camera3D = Camera3D.new()
var _things: Node3D = Node3D.new()
var _bar: HFlowContainer = HFlowContainer.new()
var _said: Label = UiKit.label("", 13)

var _yaw: float = -0.7
var _pitch: float = 0.5
var _far: float = 3.0
var _mid: Vector3 = Vector3.ZERO
var _box: Vector3 = Vector3.ONE # mm
var _lines: Array = [] # measures, see PartSolid.measures
var _parts: PartCore = null
var _name: String = ""
var _job: CncText = null
var _step: int = 0
var _goal: bool = false # what shall come out, instead of what is there


func _init() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_bar)
	_hold.stretch = true
	_hold.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hold.custom_minimum_size = Vector2(260.0, 220.0)
	_hold.gui_input.connect(_turned)
	add_child(_hold)
	add_child(_said)
	_said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_port.own_world_3d = true
	_port.msaa_3d = Viewport.MSAA_4X
	_port.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	_hold.add_child(_port)
	var env: WorldEnvironment = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.06, 0.07, 0.07)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.72, 0.76, 0.8)
	env.environment.ambient_light_energy = 0.55
	_port.add_child(env)
	for x: Array in [[Vector3(-50.0, 35.0, 0.0), 1.1], [Vector3(-20.0, -130.0, 0.0), 0.45]]:
		var sun: DirectionalLight3D = DirectionalLight3D.new()
		sun.rotation_degrees = x[0]
		sun.light_energy = x[1]
		_port.add_child(sun)
	_cam.fov = 32.0
	_port.add_child(_cam)
	_port.add_child(_things)
	_over.set_anchors_preset(Control.PRESET_FULL_RECT)
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.draw.connect(_draw_measures)
	_port.add_child(_over)


## The parts of a drawing, one at a time.
func show_parts(text: String) -> void:
	_job = null
	_parts = PartCore.read(text)
	InventoryPanel.clear(_bar)
	if not _parts.parts.has(_name):
		_name = _parts.parts.keys()[0] if not _parts.parts.is_empty() else ""
	for n: String in _parts.parts:
		var b: Button = InventoryPanel.small_button(n, func() -> void:
			_name = n
			show_parts(text))
		b.toggle_mode = true
		b.button_pressed = n == _name
		_bar.add_child(b)
	_ways()
	_clear()
	if _name == "":
		_said.text = "Line %d: %s" % _parts.faults[0]
		return
	var p: Dictionary = _parts.parts[_name]
	var bad: String = PartCore.wrong_of(p)
	if bad != "":
		_said.text = "It cannot be made: %s" % bad
		return
	_things.add_child(PartSolid.part(p))
	_box = PartSolid.size_of(p)
	_lines = PartSolid.measures(p)
	_said.text = "%s  %s, %.2f kg. Cut from %d %s. All in mm." % [_name, PartCore.line_of("", p).strip_edges(), PartCore.volume(p) * PartCore.STUFF[p["of"]][0], PartCore.pieces(p), ItemDB.item_name(PartCore.STUFF[p["of"]][4]).to_lower()]
	_fit()


## A job, as it is before step n; -1 leaves the step that is shown.
func show_job(prog: CncText, n: int = -1) -> void:
	_parts = null
	_job = prog
	_step = clampi(n if n >= 0 else _step, 0, prog.ops.size())
	InventoryPanel.clear(_bar)
	if not prog.faults.is_empty():
		_clear()
		_said.text = "Line %d: %s" % prog.faults[0]
		return
	_button("|<", func() -> void: show_job(prog, 0))
	_button("<", func() -> void: show_job(prog, _step - 1 if _step > 0 else 0))
	_button(">", func() -> void: show_job(prog, _step + 1))
	_button(">|", func() -> void: show_job(prog, prog.ops.size()))
	var g: Button = _button("What it shall be", func() -> void:
		_goal = not _goal
		show_job(prog))
	g.toggle_mode = true
	g.button_pressed = _goal
	_ways()
	_clear()
	var there: Node3D = PartSolid.part(prog.part) if _goal else PartSolid.piece(prog, _step)
	if there != null:
		_things.add_child(there)
	var stock: Vector3 = Vector3(prog.stock.get("w", 0.0), prog.stock.get("h", 0.0), prog.stock.get("l", 0.0))
	_box = stock if stock.length() > 0.0 else PartSolid.size_of(prog.part)
	if _goal:
		_box = PartSolid.size_of(prog.part)
		_lines = PartSolid.measures(prog.part)
	var way: PackedVector3Array = PartSolid.path(prog, _step) if not _goal else PackedVector3Array()
	if way.size() > 1:
		_things.add_child(_line(way))
	_said.text = "What it shall be: %s, off by at most %.2f mm" % [prog.drawing().trim_prefix("X "), prog.tol] if _goal else "Done: %d steps. This is what comes out." % _step if _step >= prog.ops.size() else "Step %d of %d: %s" % [_step + 1, prog.ops.size(), _words(prog.ops[_step])]
	_fit()


static func _words(op: Array) -> String:
	return " ".join(PackedStringArray(op.slice(0, -1).map(func(v: Variant) -> String: return v if v is String else String.num(v, 2))))


func _button(text: String, does: Callable) -> Button:
	var b: Button = InventoryPanel.small_button(text, does)
	_bar.add_child(b)
	return b


func _ways() -> void:
	_bar.add_child(VSeparator.new())
	for x: Array in [["From above", 0.0, PI / 2.0], ["Front", 0.0, 0.0], ["Side", PI / 2.0, 0.0], ["Aslant", -0.7, 0.5]]:
		_button(x[0], func() -> void:
			_yaw = x[1]
			_pitch = x[2]
			_look())


func _clear() -> void:
	InventoryPanel.clear(_things)
	_lines = []
	_over.queue_redraw()


func _line(way: PackedVector3Array) -> MeshInstance3D:
	var m: ImmediateMesh = ImmediateMesh.new()
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = UiKit.ACCENT
	mat.no_depth_test = true
	m.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, mat)
	for v: Vector3 in way:
		m.surface_add_vertex(PartSolid.at_(v))
	m.surface_end()
	var out: MeshInstance3D = MeshInstance3D.new()
	out.mesh = m
	return out


func _fit() -> void:
	_mid = Vector3(0.0, _box.z * 0.5 * PartSolid.MM, 0.0)
	_far = maxf(_box.length() * PartSolid.MM * 2.3, 0.3)
	_look()


func _look() -> void:
	var dir: Vector3 = Vector3(sin(_yaw) * cos(_pitch), sin(_pitch), cos(_yaw) * cos(_pitch))
	_cam.transform = Transform3D(Basis.looking_at(-dir, Vector3.UP if absf(_pitch) < 1.5 else Vector3(0, 0, -1)), _mid + dir * _far)
	_cam.near = _far * 0.02
	_cam.far = _far * 6.0
	_over.queue_redraw()


func _turned(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_yaw = wrapf(_yaw - e.relative.x * 0.01, -PI, PI)
		_pitch = clampf(_pitch + e.relative.y * 0.01, -PI / 2.0, PI / 2.0)
		_look()
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_far *= 0.9 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1
		_look()
		_hold.accept_event()


func _draw_measures() -> void:
	var font: Font = get_theme_default_font()
	for x: Array in _lines:
		var a: Vector3 = PartSolid.at_(x[1])
		var b: Vector3 = PartSolid.at_(x[2])
		if _cam.is_position_behind(a) or _cam.is_position_behind(b):
			continue
		var p: Vector2 = _cam.unproject_position(a)
		var q: Vector2 = _cam.unproject_position(b)
		if p.distance_to(q) < 12.0: # seen from its end
			continue
		_over.draw_line(p, q, UiKit.ACCENT, 1.5, true)
		for end: Vector2 in [p, q]:
			_over.draw_circle(end, 3.0, UiKit.ACCENT)
		var at: Vector2 = (p + q) * 0.5 + Vector2(6.0, -6.0)
		_over.draw_string_outline(font, at, x[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color.BLACK)
		_over.draw_string(font, at, x[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UiKit.TEXT)
