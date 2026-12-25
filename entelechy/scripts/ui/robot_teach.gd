class_name RobotTeach
extends VBoxContainer
## Teaching a robot a place: the target is drawn about from above and from the side, the arm shows how it would stand
## there, and it is only taken when the arm gets there and nothing stands in its way. What is taken is a point line of
## its program, which the robot goes to like any other.

signal taught(text: String)

const NEAR: float = 5.0 # metres a target may lie from its foot
const HIGH: float = 3.0
const BAD: Color = Color("c4553d")
const GOOD: Color = Color("6fb27a")

var unit: RobotUnit = null
var target: Vector3 = Vector3(1.0, 0.0, 1.0)
var tilt: float = 0.0
var turn: float = 0.0

var _text: String = ""
var _plan: Control = Control.new()
var _face: Control = Control.new()
var _bar: HFlowContainer = HFlowContainer.new()
var _said: Label = UiKit.label("", 14)
var _name: LineEdit = RungPanel._line("NAME", 110.0)
var _boxes: Dictionary = {} # "x" -> SpinBox
var _map: Array = [] # [what it was made for, Vector2 -> can it get there]
var _show: float = -1.0 # seconds of the way that is shown, -1 when none is
var _filling: bool = false


func _init() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_bar)
	for x: Array in [["x", "ahead", -5.0, 5.0, 0.05], ["y", "right", -5.0, 5.0, 0.05], ["z", "up", 0.1, HIGH, 0.05], ["tilt", "tilt", 0.0, 180.0, 5.0], ["turn", "turn", -180.0, 180.0, 5.0]]:
		var s: SpinBox = SpinBox.new()
		s.min_value = x[2]
		s.max_value = x[3]
		s.step = x[4]
		s.prefix = x[1]
		s.custom_minimum_size.x = 118.0
		s.value_changed.connect(_typed)
		_boxes[x[0]] = s
		_bar.add_child(s)
	_bar.add_child(InventoryPanel.small_button("Where the tool is", func() -> void: aim(RobotArm.place(unit.arm(), unit.core.s["j"]))))
	_bar.add_child(InventoryPanel.small_button("Show the way", func() -> void: _show = 0.0))
	_bar.add_child(_name)
	_bar.add_child(InventoryPanel.small_button("Keep this point", keep.bind(false)))
	_bar.add_child(InventoryPanel.small_button("Keep it and go there", keep.bind(true)))
	var both: HBoxContainer = HBoxContainer.new()
	both.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(both)
	for c: Control in [_plan, _face]:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.custom_minimum_size = Vector2(240.0, 240.0)
		c.clip_contents = true
		c.gui_input.connect(_input_on.bind(c == _plan))
		both.add_child(c)
	_plan.draw.connect(_draw_plan)
	_face.draw.connect(_draw_face)
	_said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_said)


func show_robot(u: RobotUnit, text: String) -> void:
	if unit != u:
		unit = u
		_map = []
		target = RobotArm.place(u.arm(), RobotArm.home(u.arm()))
		tilt = 0.0
		turn = 0.0
		_show = -1.0
	_text = text
	_boxes["tilt"].visible = RobotArm.KINDS[u.arm()]["tilts"]
	aim(target)


func aim(at: Vector3) -> void:
	target = Vector3(clampf(at.x, -NEAR, NEAR), clampf(at.y, -NEAR, NEAR), clampf(at.z, 0.1, HIGH)).snapped(Vector3.ONE * 0.05)
	_filling = true
	for x: Array in [["x", target.x], ["y", target.y], ["z", target.z], ["tilt", tilt], ["turn", turn]]:
		(_boxes[x[0]] as SpinBox).value = x[1]
	_filling = false
	_show = -1.0
	_judge()


func _typed(_v: float) -> void:
	if _filling:
		return
	tilt = _boxes["tilt"].value
	turn = _boxes["turn"].value
	aim(Vector3(_boxes["x"].value, _boxes["y"].value, _boxes["z"].value))


## Why the robot cannot go there from where it is, "" when it can.
func why() -> String:
	var r: Dictionary = RobotArm.solve(unit.arm(), target, tilt, turn)
	if r.has("why"):
		return r["why"]
	var what: String = unit.core.in_the_way(r["j"])
	return "" if what == "" else "%s stands in the way" % what


func _judge() -> void:
	var w: String = why()
	_said.text = "It gets there in %.1f s." % RobotArm.seconds(unit.arm(), unit.core.s["j"], RobotArm.solve(unit.arm(), target, tilt, turn)["j"]) if w == "" else "Not there: %s." % w
	_said.add_theme_color_override("font_color", UiKit.GOOD if w == "" else UiKit.BAD)
	_plan.queue_redraw()
	_face.queue_redraw()


func keep(go: bool) -> void:
	var w: String = why()
	var x: Array = [_text, "Not there: %s" % w] if w != "" else write(_text, unit.arm(), _name.text.strip_edges(), target, tilt, turn, go)
	if x[1] != "":
		_said.text = x[1]
		_said.add_theme_color_override("font_color", UiKit.BAD)
		return
	_text = x[0]
	taught.emit(_text)
	_said.text = "%s is written into the program. Load it, and the robot knows it." % _name.text.strip_edges()


## The program with this point in it: a new line, or the old one of that name changed. [text, ""] or [old text, why].
static func write(text: String, arm: String, name: String, at: Vector3, tilt_: float = 0.0, turn_: float = 0.0, go: bool = false) -> Array:
	if not name.is_valid_ascii_identifier():
		return [text, "It needs a name of letters"]
	var row: String = "point %s %s %s %s" % [name, _short(at.x), _short(at.y), _short(at.z)]
	for x: Array in [["tilt", tilt_], ["turn", turn_]]:
		if x[1] != 0.0:
			row += " %s %s" % [x[0], _short(x[1])]
	var rows: PackedStringArray = text.split("\n") if text.strip_edges() != "" else PackedStringArray(["arm " + arm])
	var place: int = -1
	var last: int = 0
	for i in rows.size():
		var w: Array = PlcText._words(rows[i])
		if w.size() > 1 and w[0] == "point" and w[1] == name:
			place = i
		if not w.is_empty() and w[0] in ["arm", "place", "point", "zone", "input", "output", "num"]:
			last = i + 1
	if place >= 0:
		var note_: int = RungEdit._comment_at(rows[place])
		rows[place] = row + ("" if note_ < 0 else "   " + rows[place].substr(note_))
	else:
		place = last
		rows.insert(place, row)
	if go:
		rows.append("move " + name)
	var out: String = "\n".join(rows)
	for f: Array in RobotText.read_robot(out).faults:
		if f[0] == place + 1:
			return [text, f[1]]
	return [out, ""]


static func _short(x: float) -> String:
	return String.num(x, 2)


# ---------------------------------------------------------------- the two pictures

func _process(delta: float) -> void:
	if not is_visible_in_tree() or unit == null:
		return
	if _show >= 0.0:
		var r: Dictionary = RobotArm.solve(unit.arm(), target, tilt, turn)
		_show += delta
		if r.has("why") or _show > RobotArm.seconds(unit.arm(), unit.core.s["j"], r["j"]) + 0.6:
			_show = -1.0
	_plan.queue_redraw()
	_face.queue_redraw()


func _input_on(e: InputEvent, plan: bool) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed or e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		if plan:
			var at: Vector2 = (e.position - _plan.size * 0.5) / _one(_plan)
			aim(Vector3(-at.y, at.x, target.z))
		else:
			var dir: Vector2 = _dir()
			var flat: float = (e.position.x - 30.0) / _side()
			aim(Vector3(dir.x * flat, dir.y * flat, (_face.size.y - 24.0 - e.position.y) / _side()))


## Metres shown around its foot: as far as it gets and a little more.
func _wide() -> float:
	var k: Dictionary = RobotArm.KINDS[unit.arm()]
	return minf(((k["links"] as Array).reduce(func(a: float, b: float) -> float: return a + b, 0.0) if k.has("links") else float(k["joints"][0][2])) + 0.9, NEAR)


func _one(c: Control) -> float:
	return minf(c.size.x, c.size.y) / (_wide() * 2.0)


func _side() -> float:
	return minf((_face.size.x - 40.0) / _wide(), (_face.size.y - 40.0) / HIGH)


func _dir() -> Vector2:
	var d: Vector2 = Vector2(target.x, target.y)
	return d.normalized() if d.length() > 0.01 else Vector2(1.0, 0.0)


## Joints now, or on the way that is being shown.
func _joints(there: bool) -> Array:
	var r: Dictionary = RobotArm.solve(unit.arm(), target, tilt, turn)
	if not there or r.has("why"):
		return unit.core.s["j"]
	if _show < 0.0:
		return r["j"]
	return RobotArm.between(unit.core.s["j"], r["j"], smoothstep(0.0, 1.0, clampf(_show / maxf(RobotArm.seconds(unit.arm(), unit.core.s["j"], r["j"]), 0.1), 0.0, 1.0)))


func _seen(p: Vector3, plan: bool) -> Vector2:
	return _plan.size * 0.5 + Vector2(p.y, -p.x) * _one(_plan) if plan else Vector2(30.0 + Vector2(p.x, p.y).dot(_dir()) * _side(), _face.size.y - 24.0 - p.z * _side())


## Where the arm gets to at this height and tilt; worked out once for each.
func _reaches() -> Array:
	var of: Array = [unit.arm(), snappedf(target.z, 0.05), tilt]
	if _map.is_empty() or _map[0] != of:
		var spots: PackedVector2Array = []
		for x in range(-20, 21):
			for y in range(-20, 21):
				if RobotArm.solve(unit.arm(), Vector3(x * 0.25, y * 0.25, target.z), tilt).has("j"):
					spots.append(Vector2(x, y) * 0.25)
		_map = [of, spots]
	return _map


func _arm(c: Control, plan: bool, there: bool, color: Color) -> void:
	var line: PackedVector2Array = []
	for p: Vector3 in RobotArm.bones(unit.arm(), _joints(there)):
		line.append(_seen(p, plan))
	c.draw_polyline(line, color, 5.0 if there else 2.0, true)
	for p: Vector2 in line:
		c.draw_circle(p, 4.0 if there else 2.0, color)


func _draw_plan() -> void:
	if unit == null:
		return
	var font: Font = get_theme_default_font()
	var one: float = _one(_plan)
	_plan.draw_rect(Rect2(Vector2.ZERO, _plan.size), Color(0.05, 0.055, 0.055, 0.9))
	for at: Vector2 in _reaches()[1]:
		_plan.draw_rect(Rect2(_seen(Vector3(at.x, at.y, 0.0), true) - Vector2.ONE * one * 0.125, Vector2.ONE * one * 0.25), Color(GOOD, 0.13))
	var s: GameSession = unit.plant.session
	for x in range(-5, 6):
		for y in range(-5, 6):
			var c: Vector2i = unit.cell + BuildingDB.turned(Vector2i(x, y), unit.b["rot"])
			var there: Vector2i = s.covers.get(c, c)
			if there == unit.cell or not s.buildings.has(there):
				continue
			var kind: String = s.buildings[there]["kind"]
			var r: Rect2 = Rect2(_seen(Vector3(x, y, 0.0), true) - Vector2.ONE * one * 0.46, Vector2.ONE * one * 0.92)
			_plan.draw_rect(r, Color(BAD if RobotUnit.tall(kind) >= target.z else UiKit.DIM, 0.4))
			_plan.draw_string(font, r.position + Vector2(2.0, 11.0), BuildingDB.display_name(kind), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 3.0, 9, UiKit.TEXT)
	var robot: RobotText = RobotText.read_robot(_text)
	for name: String in robot.points:
		var p: Vector2 = _seen(robot.points[name][0], true)
		_plan.draw_arc(p, 5.0, 0.0, TAU, 12, UiKit.ACCENT, 1.5)
		_plan.draw_string(font, p + Vector2(7.0, 4.0), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiKit.ACCENT)
	_arm(_plan, true, false, Color(UiKit.TEXT, 0.35))
	var ok: bool = why() == ""
	_arm(_plan, true, true, GOOD if ok else Color(BAD, 0.6))
	_cross(_plan, _seen(target, true), ok)
	_plan.draw_string(font, Vector2(8.0, 16.0), "From above, ahead is up. Green: gets there at %.2f m" % target.z, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiKit.DIM)


func _draw_face() -> void:
	if unit == null:
		return
	_face.draw_rect(Rect2(Vector2.ZERO, _face.size), Color(0.05, 0.055, 0.055, 0.9))
	var floor_: float = _seen(Vector3.ZERO, false).y
	_face.draw_line(Vector2(0.0, floor_), Vector2(_face.size.x, floor_), UiKit.DIM, 2.0)
	for m in int(HIGH) + 1:
		_face.draw_string(get_theme_default_font(), Vector2(4.0, _seen(Vector3(0, 0, m), false).y - 2.0), "%d m" % m, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, UiKit.DIM)
	var dir: Vector2 = _dir()
	for i in range(1, 6): # what stands in this direction
		var c: Vector2i = unit.cell + BuildingDB.turned(Vector2i((dir * i).round()), unit.b["rot"])
		var there: Vector2i = unit.plant.session.covers.get(c, c)
		if there != unit.cell and unit.plant.session.buildings.has(there):
			var top: float = RobotUnit.tall(unit.plant.session.buildings[there]["kind"])
			_face.draw_rect(Rect2(_seen(Vector3(dir.x * (i - 0.46), dir.y * (i - 0.46), top), false), Vector2(0.92, top) * _side()), Color(BAD if top >= target.z else UiKit.DIM, 0.35))
	_arm(_face, false, false, Color(UiKit.TEXT, 0.35))
	var ok: bool = why() == ""
	_arm(_face, false, true, GOOD if ok else Color(BAD, 0.6))
	_cross(_face, _seen(target, false), ok)
	_face.draw_string(get_theme_default_font(), Vector2(8.0, 16.0), "From the side, towards the target", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, UiKit.DIM)


static func _cross(c: Control, at: Vector2, ok: bool) -> void:
	for d: Vector2 in [Vector2(9.0, 0.0), Vector2(0.0, 9.0)]:
		c.draw_line(at - d, at + d, GOOD if ok else BAD, 2.0)
