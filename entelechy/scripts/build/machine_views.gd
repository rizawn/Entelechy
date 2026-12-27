class_name MachineViews
extends Node3D
## Moving things that belong to no single machine model: belts between pulleys, pieces travelling
## on movers, and the optional power-line overlay. It only shows simulation state.

const CARGO_RANGE: float = 60.0
const BELT_R: float = 0.30
const BELT_W: float = 0.14
## Height of what a piece lies on, above the model's origin.
static var ITEM_Y: Dictionary = BuildingDB.shared({"conveyor": 0.363, "conveyor_corner": 0.364, "inclined_conveyor": 0.37, "chute": 0.48, "hopper": 0.396, "splitter": 0.361, "merger": 0.361, "sorter": 0.361, "route_gate": 0.363})
const OVERLAY_COLORS: Dictionary = {"running": Color(0.25, 0.95, 0.40), "idle": Color(1.0, 0.75, 0.25),
	"stalled": Color(1.0, 0.25, 0.18), "invalid": Color(1.0, 0.25, 0.75)}

var world: WorldView = null
const OVERLAYS: PackedStringArray = ["", "Shafts", "Steam", "Water", "Current", "Ore fields", "Item direction", "Signals", "Machine state", "Bottlenecks", "Worksite"]
var overlay: int = 0 # index in OVERLAYS

var _belts: Dictionary = {} # pulley cell -> MeshInstance3D
var _cargo: Dictionary = {} # mover cell -> Array[MeshInstance3D]
var _lines: MeshInstance3D = MeshInstance3D.new()
var _ore: OreOverlay = OreOverlay.new()
var _states: StateOverlay = StateOverlay.new()
var _meshes: Dictionary = {}
var _clock: float = 0.0


func setup(w: WorldView) -> void:
	world = w
	_lines.mesh = ImmediateMesh.new()
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = true
	m.render_priority = 10
	_lines.material_override = m
	_lines.visible = false
	add_child(_lines)
	_ore.world = w
	_ore.visible = false
	add_child(_ore)
	_states.world = w
	add_child(_states)
	world.build.buildings_changed.connect(_refresh_belts)
	_refresh_belts()


## The next kind of line, or none. Returns what the player now sees.
func toggle_overlay(by: int = 1) -> String:
	return choose_overlay(posmod(overlay + by, OVERLAYS.size()))


func choose_overlay(n: int) -> String:
	overlay = n
	_states.clear()
	_lines.visible = overlay > 0
	_ore.visible = OVERLAYS[overlay] == "Ore fields"
	_clock = 0.0
	return "Lines hidden" if overlay == 0 else "%s shown (N for the next, Shift+N back)" % OVERLAYS[overlay]


func _process(delta: float) -> void:
	if world == null or world.sim.net == null:
		return
	_show_cargo(delta)
	for cell: Vector2i in _belts:
		# One turn of the pulley moves the belt by its circumference; the mark repeats every 0.5 m.
		((_belts[cell] as MeshInstance3D).material_override as StandardMaterial3D).uv1_offset.x = \
			fposmod(-world.sim.angle_of(cell) * BELT_R * 2.0, 1.0)
	_clock -= delta
	if overlay > 0 and _clock <= 0.0:
		_clock = 0.2
		_draw_overlay()


# ---------------------------------------------------------------- belts

func _refresh_belts() -> void:
	for cell: Vector2i in _belts:
		(_belts[cell] as Node).queue_free()
	_belts.clear()
	var all: Dictionary = world.session.buildings
	for cell: Vector2i in all:
		if BuildingDB.like(all[cell]["kind"]) == "conveyor_corner":
			(world.build.nodes[cell] as Node3D).scale.z = _corner_side(cell)
		if all[cell].has("link") and MechNetwork.belt_problem(all, cell, all[cell]["link"]) == "":
			_belts[cell] = _make_belt(world.build.model_position(cell), world.build.model_position(all[cell]["link"]))


## Flat belt around two equal wheels whose axles cross the line a-b.
func _make_belt(a: Vector3, b: Vector3) -> MeshInstance3D:
	var along: Vector3 = (b - a).normalized()
	var axle: Vector3 = along.cross(Vector3.UP).normalized()
	var points: Array[Vector3] = []
	for i in 13:
		var t: float = PI * 0.5 + PI * i / 12.0
		points.append(along * cos(t) * BELT_R + Vector3.UP * sin(t) * BELT_R)
	for i in 13:
		var t: float = PI * 1.5 + PI * i / 12.0
		points.append(b - a + along * cos(t) * BELT_R + Vector3.UP * sin(t) * BELT_R)
	points.append(points[0])
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var run: float = 0.0
	for i in points.size():
		if i > 0:
			run += points[i].distance_to(points[i - 1])
		var hub: Vector3 = Vector3.ZERO if i < 13 or i == points.size() - 1 else b - a
		st.set_normal((points[i] - hub).normalized())
		st.set_uv(Vector2(run * 2.0, 0.0))
		st.add_vertex(points[i] - axle * BELT_W * 0.5)
		st.set_uv(Vector2(run * 2.0, 1.0))
		st.add_vertex(points[i] + axle * BELT_W * 0.5)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.85
	mat.albedo_texture = _belt_texture()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	add_child(mi)
	mi.position = a + Vector3.UP * 0.5
	return mi


## Leather with a lacing mark, so the travel of the belt can be seen.
func _belt_texture() -> Texture2D:
	if not _meshes.has("belt"):
		var g: Gradient = Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.44, 0.46, 0.54, 0.56, 1.0])
		var leather: Color = Color(0.17, 0.10, 0.06)
		var lace: Color = Color(0.42, 0.31, 0.20)
		g.colors = PackedColorArray([leather, leather, lace, lace, leather, leather])
		var t: GradientTexture2D = GradientTexture2D.new()
		t.gradient = g
		_meshes["belt"] = t
	return _meshes["belt"]


# ---------------------------------------------------------------- pieces on movers

func _show_cargo(delta: float) -> void:
	var eye: Vector3 = world.rig.camera.global_position
	var all: Dictionary = world.session.buildings
	for cell: Vector2i in _cargo.keys():
		if not all.has(cell):
			for mi: MeshInstance3D in _cargo[cell]:
				mi.queue_free()
			_cargo.erase(cell)
	for cell: Vector2i in world.sim.logistics._movers:
		if not all.has(cell):
			continue
		var b: Dictionary = all[cell]
		var items: Array = Logistics.items_of(b)
		var shown: Array = _cargo.get_or_add(cell, [])
		if items.is_empty() and shown.is_empty():
			continue
		var at: Vector3 = world.build.model_position(cell)
		if at.distance_squared_to(eye) > CARGO_RANGE * CARGO_RANGE:
			items = []
		while shown.size() > items.size():
			(shown.pop_front() as Node).queue_free() # the front piece leaves first
		var turn: Basis = Basis(Vector3.UP, -int(b["rot"]) * PI * 0.5)
		for i in items.size():
			var x: float = float(items[i][1]) / Logistics.FULL - 0.5
			var side: float = 0.0
			if BuildingDB.like(b["kind"]) == "conveyor_corner": # along a quarter circle from the side to the front
				var a: float = (x + 0.5) * PI * 0.5
				side = (0.5 - 0.5 * sin(a)) * _corner_side(cell)
				x = 0.5 - 0.5 * cos(a)
			var y: float = float(ITEM_Y[b["kind"]])
			if b["kind"] == "chute":
				y -= 0.18 * (x + 0.5)
			elif b["kind"] == "inclined_conveyor":
				y += BuildParts.STOREY * (x + 0.5)
				x = (x + 0.5) * 3.0 - 0.5
			var goal: Vector3 = at + turn * Vector3(x, y, side)
			if i >= shown.size():
				var fresh: MeshInstance3D = MeshInstance3D.new()
				add_child(fresh)
				fresh.position = goal
				shown.append(fresh)
			var mi: MeshInstance3D = shown[i]
			if not mi.has_meta("item") or mi.get_meta("item") != items[i][0]:
				mi.set_meta("item", items[i][0])
				_dress(mi, items[i][0])
			mi.basis = turn * (mi.get_meta("shape") as Basis)
			mi.position = mi.position.lerp(goal, 1.0 - exp(-14.0 * delta))


## +1 when a corner is fed from its right side (local +Z), -1 from the left.
func _corner_side(cell: Vector2i) -> float:
	var all: Dictionary = world.session.buildings
	return -1.0 if MechNetwork.corner_feed(cell, all) == cell + BuildingDB.dir_of(int(all[cell]["rot"]) + 3) else 1.0


func _dress(mi: MeshInstance3D, id: String) -> void:
	mi.mesh = BuildManager.models.item_mesh(id)
	mi.set_meta("shape", Basis.from_scale(Vector3.ONE * (1.0 if ItemDB.ITEMS.has(id) else 0.16 if BuildingDB.is_structure(id) else 0.34)))


# ---------------------------------------------------------------- overlay

func _draw_overlay() -> void:
	var im: ImmediateMesh = _lines.mesh
	im.clear_surfaces()
	if _ore.visible:
		_ore.draw(im)
		return
	if overlay > 5:
		_states.draw(im, OVERLAYS[overlay])
		return
	var marks: Dictionary = PlantLines.of(world.sim.plant, ["", "", "steam", "water", "wire"][overlay]) if overlay > 1 else {}
	if overlay == 1:
		for cell: Vector2i in world.sim.net.node_of:
			marks[cell] = [OVERLAY_COLORS[world.sim.lamp_state(cell)], world.sim.net.joined[cell]]
	if marks.is_empty():
		return
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for cell: Vector2i in marks:
		var c: Color = marks[cell][0]
		var p: Vector3 = world.build.model_position(cell) + Vector3.UP * 0.5
		var ends: Array = [p + Vector3.UP * 0.6]
		for other: Vector2i in marks[cell][1]:
			ends.append((p + world.build.model_position(other) + Vector3.UP * 0.5) * 0.5)
		for end: Vector3 in ends:
			im.surface_set_color(c)
			im.surface_add_vertex(p)
			im.surface_set_color(c)
			im.surface_add_vertex(end)
	im.surface_end()
