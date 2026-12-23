class_name BenchView
extends Control
## Standing close at a workbench: own tools on the left, the work in the middle, recipe and
## measurements on the right. Things are dragged onto the bench or just clicked; holding the mouse
## button or Space turns the little crank. All rules are in Bench, this only shows and asks.

signal toggled(open: bool)
signal worked(sound: String)

const TOP: float = 0.845 # height of the bench top
const SHEET: float = 0.42 # side of the sheet as drawn, m
const EYE: Vector3 = Vector3(0.0, 1.52, 0.74)
const LOOK: Vector3 = Vector3(0.0, 0.86, 0.02)
const CRANK_AT: Vector3 = Vector3(0.31, TOP, 0.17)
const CRANK_SCALE: float = 0.30

var world: WorldView = null
var session: GameSession = null
var cell: Vector2i = Vector2i.ZERO
var tool: String = "" # in the fixture; "" for bare hands
var cut: Array = [] # [piece, across x?, line] the shears point at
var holding: bool = false

var _stage: Node3D = null
var _crank: Node3D = null
var _angle: float = 0.0
var _carry: String = ""
var _press: Vector2 = Vector2.ZERO
var _icon: TextureRect = Icons.rect("wood", 46)
var _rack: HFlowContainer = HFlowContainer.new()
var _stock: HFlowContainer = HFlowContainer.new()
var _projects: HFlowContainer = HFlowContainer.new()
var _parts: HFlowContainer = HFlowContainer.new()
var _title: Label = UiKit.label("", 17, UiKit.ACCENT)
var _facts: Label = UiKit.label("", 14)
var _bar: ProgressBar = ProgressBar.new()
var _tip: Label = UiKit.label("", 15)
var _left: PanelContainer = PanelContainer.new()
var _right: PanelContainer = PanelContainer.new()
var _strips: Button = null
var _why: String = ""
var _note: String = "" # what just happened, shown for a moment
var _note_time: float = 0.0


func _init(w: WorldView, s: GameSession) -> void:
	world = w
	session = s
	visible = false
	theme = UiKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var a: VBoxContainer = _side(_left, Control.PRESET_LEFT_WIDE, 236.0)
	a.add_child(UiKit.label("Your tools", 17, UiKit.ACCENT))
	a.add_child(_rack)
	a.add_child(UiKit.label("Materials for this", 17, UiKit.ACCENT))
	a.add_child(_stock)
	a.add_child(_wrapped(UiKit.label("Drag onto the bench, or click.", 12, UiKit.DIM)))
	var b: VBoxContainer = _side(_right, Control.PRESET_RIGHT_WIDE, 300.0)
	b.add_child(UiKit.label("What to make", 17, UiKit.ACCENT))
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	b.add_child(scroll)
	_projects.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_projects)
	b.add_child(_wrapped(_title))
	b.add_child(_parts)
	_bar.max_value = 1.0
	_bar.step = 0.001
	_bar.custom_minimum_size.y = 20.0
	b.add_child(_bar)
	_facts.custom_minimum_size.y = 84.0
	b.add_child(_wrapped(_facts))
	var row: HFlowContainer = HFlowContainer.new()
	b.add_child(row)
	row.add_child(InventoryPanel.small_button("Lay all", place_all))
	_strips = InventoryPanel.small_button("Take strips", take_strips)
	row.add_child(_strips)
	row.add_child(InventoryPanel.small_button("Clear bench", clear))
	row.add_child(InventoryPanel.small_button("Leave", close))
	_tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_tip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_tip.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_tip.offset_bottom = -18.0
	_tip.add_theme_stylebox_override("normal", UiKit.box(UiKit.SHADE, Color(0, 0, 0, 0), 3, 10))
	add_child(_tip)
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.z_index = 10
	_icon.visible = false
	add_child(_icon)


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


static func _wrapped(l: Label) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	return l


# ------------------------------------------------------------------ open and close

func open(at: Vector2i) -> void:
	cell = at
	var node: Node3D = world.build.nodes[cell]
	var j: Dictionary = Bench.job(_b())
	tool = RecipeDB.RECIPES[j["recipe"]].get("needs", "") if not j.is_empty() else ""
	_stage = Node3D.new()
	node.add_child(_stage)
	var lamp: OmniLight3D = OmniLight3D.new()
	lamp.position = Vector3(-0.35, 1.75, 0.35)
	lamp.light_color = Color(1.0, 0.86, 0.66)
	lamp.light_energy = 0.7
	lamp.omni_range = 2.2
	_stage.add_child(lamp)
	_crank = BuildManager.models.make("crank")
	_crank.scale = Vector3.ONE * CRANK_SCALE
	_crank.position = CRANK_AT
	_stage.add_child(_crank)
	world.hands.bench_crank = _crank
	world.rig.bench_view = node.global_transform * Transform3D(Basis.looking_at(LOOK - EYE), EYE)
	visible = true
	refresh()
	toggled.emit(true)


func close() -> void:
	if not visible:
		return
	visible = false
	holding = false
	_drop_carry()
	world.hands.bench_crank = null
	world.hands.bench_turning = false
	world.rig.bench_view = null
	if is_instance_valid(_stage):
		_stage.queue_free()
	toggled.emit(false)


func _b() -> Dictionary:
	return session.buildings[cell]


# ------------------------------------------------------------------ actions

func fit(id: String) -> void:
	if tool != id:
		tool = id
		_say(Bench.clear(session, cell))
		var fits: Array = _choices()
		if fits.size() == 1:
			choose(fits[0])
	worked.emit("operate")
	refresh()


func choose(recipe: String) -> void:
	_say(Bench.choose(session, cell, recipe))
	cut = []
	refresh()


func place(item: String) -> void:
	var why: String = Bench.place(session, cell, item)
	_say(why)
	if why == "":
		worked.emit("place")
	refresh()


func place_all() -> void:
	var j: Dictionary = Bench.job(_b())
	if j.is_empty():
		_say("Choose what to make first")
		return
	for id: String in RecipeDB.RECIPES[j["recipe"]]["in"]:
		if not (j["in"] as Dictionary).has(id) and not _b().has("sheet"):
			place(id)


func take_strips() -> void:
	_result(Bench.take_strips(session, cell))


func clear() -> void:
	_say(Bench.clear(session, cell))
	refresh()


## Turns the crank for `delta` seconds. Public for tests.
func work(delta: float) -> void:
	var r: Dictionary = Bench.turn(session, cell, delta, cut)
	if not r.has("why"):
		_angle += float(Bench.pace()[1]) * delta
	world.hands.bench_turning = not r.has("why")
	if not r.is_empty():
		_result(r)


func _result(r: Dictionary) -> void:
	if r.has("why"):
		if _why != r["why"]:
			_say(r["why"])
		_why = r["why"]
		return
	_why = ""
	cut = []
	if (r["done"] as Dictionary).is_empty():
		worked.emit("operate")
	else:
		_say("Made %s" % ItemDB.cost_text(r["done"]))
		worked.emit("craft")
		holding = false
	refresh()


func _say(text: String) -> void:
	if text != "":
		_note = text
		_note_time = 2.5


# ------------------------------------------------------------------ input

func _input(event: InputEvent) -> void:
	if not visible or not world.is_running():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if _carry != "" and (event.position.distance_to(_press) < 8.0 or _over_bench(event.position)):
			var id: String = _carry
			_drop_carry()
			if RecipeDB.RECIPES.values().any(func(r: Dictionary) -> bool: return r.get("needs", "") == id):
				fit(id)
			else:
				place(id)
		_drop_carry()
		holding = false
	elif event is InputEventKey and not event.echo:
		var key: Key = event.physical_keycode
		if key == KEY_SPACE:
			holding = event.pressed
		elif not event.pressed:
			return
		elif key in [KEY_ESCAPE, KEY_E, KEY_TAB]:
			close()
		elif key == KEY_ENTER:
			place_all()
		elif key in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN] and _b().has("sheet"):
			_step_cut(key)
		else:
			return
		get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and not holding:
		cut = _cut_at(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		holding = true
		_why = ""


func _pressed(slot: ItemSlot, event: InputEventMouseButton) -> void:
	_carry = slot.address[1]
	_press = event.global_position
	_icon.texture = Icons.of(_carry)


func _drop_carry() -> void:
	_carry = ""
	_icon.visible = false


func _over_bench(at: Vector2) -> bool:
	return not _left.get_global_rect().has_point(at) and not _right.get_global_rect().has_point(at)


## The cutting line nearest to the pointer: [piece, across x?, grid line], or [].
func _cut_at(at: Vector2) -> Array:
	if not _b().has("sheet") or not is_instance_valid(_stage):
		return []
	var cam: Camera3D = world.rig.camera
	var hit: Variant = Plane(Vector3.UP, _stage.global_position.y + TOP).intersects_ray(cam.project_ray_origin(at), cam.project_ray_normal(at))
	if hit == null:
		return []
	var p: Vector3 = _stage.global_transform.affine_inverse() * (hit as Vector3)
	var g: Vector2 = Vector2(p.x, p.z) / SHEET * Bench.GRID + Vector2.ONE * Bench.GRID * 0.5
	for i in (_b()["sheet"] as Array).size():
		var r: Array = _b()["sheet"][i]
		if Rect2(r[0], r[1], r[2], r[3]).has_point(g):
			var x: bool = absf(g.x - roundf(g.x)) < absf(g.y - roundf(g.y))
			var c: Array = [i, x, roundi(g.x if x else g.y)]
			return c if Bench.cut_problem(_b()["sheet"], c) == "" else []
	return []


## Arrow keys walk through all lines that can be cut.
func _step_cut(key: Key) -> void:
	var x: bool = key in [KEY_LEFT, KEY_RIGHT]
	var all: Array = []
	for i in (_b()["sheet"] as Array).size():
		for line in range(1, Bench.GRID):
			if Bench.cut_problem(_b()["sheet"], [i, x, line]) == "":
				all.append([i, x, line])
	if not all.is_empty():
		cut = all[posmod(all.find(cut) + (1 if key in [KEY_RIGHT, KEY_DOWN] else -1), all.size())]


func _process(delta: float) -> void:
	if not visible:
		return
	if not session.buildings.has(cell) or not is_instance_valid(_stage):
		close()
		return
	if world.is_running() and holding:
		work(delta)
	else:
		world.hands.bench_turning = false
	_note_time -= delta
	BuildManager.models.animate(_crank, _angle)
	_icon.visible = _carry != "" and get_global_mouse_position().distance_to(_press) >= 8.0
	_icon.position = get_global_mouse_position() - _icon.size * 0.5
	_show_work()


# ------------------------------------------------------------------ showing

func _choices() -> Array:
	return RecipeDB.at(RecipeDB.BENCH).filter(func(id: String) -> bool:
		return RecipeDB.RECIPES[id].get("needs", "") == tool and Quests.unlocked_recipe(session, id))


func refresh() -> void:
	for box: Node in [_rack, _stock, _projects, _parts]:
		InventoryPanel.clear(box)
	for id: String in Bench.tools(session):
		var t: ItemSlot = _slot(_rack, id, 1, id == tool)
		t.hit.connect(_pressed)
	var bare: Button = InventoryPanel.small_button("No tool", fit.bind(""))
	bare.disabled = tool == ""
	_rack.add_child(bare)
	var j: Dictionary = Bench.job(_b())
	for id: String in _choices():
		var p: ItemSlot = _slot(_projects, RecipeDB.product(id), int(RecipeDB.RECIPES[id]["out"][RecipeDB.product(id)]), id == j.get("recipe"))
		p.tooltip_text = "%s from %s" % [ItemDB.cost_text(RecipeDB.RECIPES[id]["out"]), ItemDB.cost_text(RecipeDB.RECIPES[id]["in"])]
		p.hit.connect(func(_s: ItemSlot, _e: InputEventMouseButton) -> void: choose(id))
	_strips.visible = j.get("recipe") == Bench.CUT
	if j.is_empty():
		_title.text = "Pick a tool, then what to make"
	else:
		var r: Dictionary = RecipeDB.RECIPES[j["recipe"]]
		_title.text = "%s from %s" % [ItemDB.cost_text(r["out"]), ItemDB.cost_text(r["in"])]
		for id: String in r["in"]:
			_slot(_parts, id, int(r["in"][id]), false, not ((j["in"] as Dictionary).has(id) or _b().has("sheet")))
			var have: ItemSlot = _slot(_stock, id, session.inventory.count(id) if not session.is_creative() else int(r["in"][id]))
			have.hit.connect(_pressed)
	_lay_out()


func _slot(box: Control, id: String, n: int, marked: bool = false, faded: bool = false) -> ItemSlot:
	var slot: ItemSlot = ItemSlot.new(["", id], 48.0)
	slot.show_item(id, n, marked, faded)
	box.add_child(slot)
	return slot


## Models on the bench: the tool in the middle, parts around it.
func _lay_out() -> void:
	for n: Node in _stage.get_children():
		if n.has_meta("work"):
			n.free()
	var j: Dictionary = Bench.job(_b())
	if tool != "" and not _b().has("sheet"):
		_model(tool, Vector3(0.0, TOP, -0.10), 0.30, "tool")
	elif tool != "":
		_model(tool, Vector3(-0.34, TOP, 0.10), 0.26, "tool")
	var laid: Array = (j.get("in", {}) as Dictionary).keys()
	for i in laid.size():
		var a: float = PI * (float(i) + 0.5) / float(laid.size())
		_model(laid[i], Vector3(-cos(a) * 0.24, TOP, 0.04 + sin(a) * 0.12), 0.15, "part")
	for p: Array in _b().get("sheet", []):
		var mi: MeshInstance3D = MeshInstance3D.new()
		var box: BoxMesh = BoxMesh.new()
		box.size = Vector3(p[2] * SHEET / Bench.GRID - 0.004, 0.004, p[3] * SHEET / Bench.GRID - 0.004)
		mi.mesh = box
		mi.material_override = load("res://visuals/materials/ent_copper.tres")
		mi.position = _on_sheet(p[0] + p[2] * 0.5, p[1] + p[3] * 0.5)
		_keep(mi, "sheet")
	if _b().has("sheet"):
		var line: MeshInstance3D = MeshInstance3D.new()
		line.mesh = BoxMesh.new()
		var m: StandardMaterial3D = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.95, 0.6)
		line.material_override = m
		_keep(line, "line")


func _on_sheet(x: float, y: float) -> Vector3:
	return Vector3((x - Bench.GRID * 0.5) * SHEET / Bench.GRID, TOP + 0.004, (y - Bench.GRID * 0.5) * SHEET / Bench.GRID)


func _keep(n: Node3D, what: String) -> void:
	n.set_meta("work", what)
	n.set_meta("home", n.position)
	_stage.add_child(n)


func _model(id: String, at: Vector3, side: float, what: String) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = BuildManager.models.item_mesh(id)
	var box: AABB = mi.mesh.get_aabb()
	var k: float = minf(side / maxf(box.size[box.size.max_axis_index()], 0.001), 1.0)
	mi.scale = Vector3.ONE * k
	mi.position = at - Vector3(box.get_center().x, box.position.y, box.get_center().z) * k
	_keep(mi, what)


func _show_work() -> void:
	var j: Dictionary = Bench.job(_b())
	var goal: float = 0.0
	if not j.is_empty():
		goal = Bench.effort(j["recipe"])
		if j["recipe"] == Bench.CUT:
			goal = Bench.cut_effort(_b()["sheet"], cut) if _b().has("sheet") and not cut.is_empty() else 0.0
	var done: float = clampf(float(j.get("work", 0.0)) / goal, 0.0, 1.0) if goal > 0.0 else 0.0
	_bar.value = done
	var lines: PackedStringArray = []
	if goal > 0.0:
		lines.append("Effort %.0f of %.0f J" % [done * goal, goal])
		lines.append("Your hand gives %.0f W at %.0f rpm: %.0f s left" % [Bench.pace()[0], float(Bench.pace()[1]) * 60.0 / TAU, (1.0 - done) * goal / maxf(Bench.pace()[0], 0.1)])
	if _b().has("sheet"):
		lines.append("Sheet: %d squares of 10 x 10 cm in %d pieces" % [Bench.units(_b()["sheet"]), (_b()["sheet"] as Array).size()])
		if not cut.is_empty():
			var p: Array = _b()["sheet"][cut[0]]
			var a: int = int(cut[2]) - int(p[0] if cut[1] else p[1])
			lines.append("This cut: %d cm and %d cm wide, %d cm long" % [a * 10, (int(p[2] if cut[1] else p[3]) - a) * 10, int(p[3] if cut[1] else p[2]) * 10])
	_facts.text = "\n".join(lines)
	_tip.text = _note if _note_time > 0.0 else _advice(j)
	_tip.modulate = UiKit.ACCENT if _note_time > 0.0 else Color.WHITE
	for n: Node3D in _stage.get_children():
		match String(n.get_meta("work", "")):
			"part": # the parts move into the tool, or together
				n.position = (n.get_meta("home") as Vector3).lerp(Vector3(0.0, TOP, -0.02), done * 0.8)
			"tool":
				n.position = (n.get_meta("home") as Vector3) + Vector3.UP * (absf(sin(_angle)) * 0.004 if world.hands.bench_turning else 0.0)
			"line":
				n.visible = not cut.is_empty()
				if n.visible:
					var p: Array = _b()["sheet"][cut[0]]
					var span: float = float(p[3 if cut[1] else 2]) * SHEET / Bench.GRID
					n.position = _on_sheet(cut[2], p[1] + p[3] * 0.5) if cut[1] else _on_sheet(p[0] + p[2] * 0.5, cut[2])
					n.scale = Vector3(0.004, 0.006, span) if cut[1] else Vector3(span, 0.006, 0.004)


func _advice(j: Dictionary) -> String:
	if j.is_empty():
		return "Pick a tool on the left and what to make on the right     [E] leave"
	if not Bench.ready(_b()):
		return "Lay the materials on the bench: drag, click or [Enter]     [E] leave"
	if j["recipe"] == Bench.CUT:
		return "Point at a line and hold [LMB] to cut, or arrow keys and [Space].  Up to 30 cm wide makes strips     [E] leave"
	return "Hold [LMB] or [Space] to turn the crank     [E] leave"
