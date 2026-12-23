class_name SiteViews
extends Node3D
## Shows concrete being made: boards around the shape, rebar cages, the concrete rising in them
## and drying from dark to light. It only reads session.sites.

const BOARD: float = 0.05
const WET: Color = Color(0.10, 0.11, 0.12, 0.55)

var world: WorldView = null
var _shown: Dictionary = {} # site key -> [what it showed, its node, overlay of the wet concrete]
var _clock: float = 0.0


func setup(w: WorldView) -> void:
	world = w


func _process(delta: float) -> void:
	_clock -= delta
	if world == null or _clock > 0.0:
		return
	_clock = 0.15
	refresh()


func refresh() -> void:
	var sites: Dictionary = world.session.sites
	for key: Vector3i in _shown.keys():
		if not sites.has(key):
			(_shown[key][1] as Node).queue_free()
			_shown.erase(key)
	for key: Vector3i in sites:
		var t: Dictionary = sites[key]
		var now: Array = [t["kind"], t["form"], t["bars"], t["poured"], t["smooth"]]
		if not _shown.has(key) or _shown[key][0] != now:
			if _shown.has(key):
				(_shown[key][1] as Node).queue_free()
			_shown[key] = [now, Node3D.new(), StandardMaterial3D.new()]
			add_child(_shown[key][1])
			_make(t, _shown[key][1], _shown[key][2])
		var dry: float = 1.0 - float(t["left"]) / Concrete.cure_time(t["kind"], (t["cells"] as Array).size()) if t["smooth"] else 0.0
		(_shown[key][2] as StandardMaterial3D).albedo_color = Color(WET, WET.a * (1.0 - dry))
		(_shown[key][1] as Node3D).visible = world.chunks.has_chunk(WorldGen.chunk_of(Vector3(key.x, 0.0, key.y)))


func _make(t: Dictionary, node: Node3D, wet: StandardMaterial3D) -> void:
	var cells: Array = t["cells"]
	var turn: Basis = Basis(Vector3.UP, -int(t["rot"]) * PI * 0.5)
	var mesh: Mesh = BuildManager.models.item_mesh(t["kind"])
	var box: AABB = mesh.get_aabb()
	var shapes: Array[Transform3D] = []
	var boards: Array[Transform3D] = []
	var over: String = BuildingDB.STRUCTURES[t["kind"]]["cast"]["over"]
	var full: float = float(t["poured"]) / Concrete.wet_needed(t)
	for n in cells.size():
		var at: Vector3 = Vector3(cells[n].x + 0.5, t["y"][n], cells[n].y + 0.5)
		if full > 0.0: # rises from the bottom of the form
			shapes.append(Transform3D(turn * Basis.from_scale(Vector3(1.0, full, 1.0)), at + Vector3.UP * box.position.y * (1.0 - full)))
		if over == "area":
			var tall: float = clampf(box.size.y, 0.25, 0.7) + 0.06
			for d: Vector2i in BuildingDB.DIRS:
				if not cells.has(cells[n] + d):
					boards.append(Transform3D(Basis.from_scale(Vector3(BOARD if d.x != 0 else 1.0, tall, BOARD if d.y != 0 else 1.0)), at + Vector3(d.x * 0.52, 0.06 - tall * 0.5, d.y * 0.52)))
		else:
			var mid: Vector3 = box.get_center()
			for s: float in [-1.0, 1.0]:
				boards.append(Transform3D(turn * Basis.from_scale(Vector3(BOARD, box.size.y, box.size.z + BOARD)), at + turn * (mid + Vector3(s * (box.size.x + BOARD) * 0.5, 0.0, 0.0))))
				if over == "piece":
					boards.append(Transform3D(turn * Basis.from_scale(Vector3(box.size.x + BOARD, box.size.y, BOARD)), at + turn * (mid + Vector3(0.0, 0.0, s * (box.size.z + BOARD) * 0.5))))
	var plank: BoxMesh = BoxMesh.new()
	var many: MultiMeshInstance3D = _many(node, plank, boards)
	many.material_override = BuildManager.models.material("ent_timber") if t["form"] else BuildManager._ghost_material(true)
	if not shapes.is_empty():
		wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wet.roughness = 0.25
		_many(node, mesh, shapes).material_overlay = wet
	if int(t["bars"]) > 0 and full < 1.0:
		var cages: Array[Transform3D] = []
		for n in mini(int(t["bars"]), cells.size()):
			cages.append(Transform3D(Basis.from_scale(Vector3(0.9 / 0.3, 1.0, 0.9 / 0.3)) if over == "area" else Basis.IDENTITY, Vector3(cells[n].x + 0.5, float(t["y"][n]) + (box.position.y if over == "area" else 0.0) + 0.05, cells[n].y + 0.5)))
		_many(node, BuildManager.models.item_mesh("rebar_cage"), cages)


func _many(node: Node3D, mesh: Mesh, at: Array[Transform3D]) -> MultiMeshInstance3D:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = at.size()
	for n in at.size():
		mm.set_instance_transform(n, at[n])
	var mi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mi.multimesh = mm
	node.add_child(mi)
	return mi
