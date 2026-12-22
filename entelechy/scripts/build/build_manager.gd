class_name BuildManager
extends Node3D
## Grid construction: placement rules, preview ghost, removal, picking and highlighting
## of placed machines. The authoritative data is session.buildings; nodes are views.

signal buildings_changed
signal cell_changed(cell: Vector2i)

const MAX_RELIEF: float = 0.35
const BOX_HEIGHT: float = 1.2
## Machines stand on a stone footing that takes up the unevenness of the ground.
const FOOTING: String = "res://visuals/models/foundation.glb"
const FOOTING_HEIGHT: float = 0.12

var session: GameSession = null
var chunks: ChunkManager = null
var nodes: Dictionary = {} # Vector2i -> Node3D
var _ghost: Node3D = null
var _ghost_kind: String = ""
var _highlighted: Node3D = null


func setup(game_session: GameSession, chunk_manager: ChunkManager) -> void:
	session = game_session
	chunks = chunk_manager
	chunks.chunk_loaded.connect(func(_c: Vector2i) -> void: _refresh_visibility())
	chunks.chunk_unloaded.connect(func(_c: Vector2i) -> void: _refresh_visibility())
	for cell: Vector2i in session.buildings:
		_spawn(cell)
	_refresh_visibility()


static func cell_of(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x), floori(pos.z))


func model_position(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, chunks.gen.cell_height(cell) + FOOTING_HEIGHT, cell.y + 0.5)


## Placement rules. Returns {ok: bool, reason: String}.
func check_place(kind: String, cell: Vector2i, rot: int) -> Dictionary:
	if not BuildingDB.is_kind(kind):
		return {"ok": false, "reason": "Unknown machine"}
	if rot < 0 or rot > 3:
		return {"ok": false, "reason": "Bad rotation"}
	if session.buildings.size() >= BuildingDB.MAX_BUILDINGS:
		return {"ok": false, "reason": "Building limit reached"}
	if session.buildings.has(cell):
		return {"ok": false, "reason": "Cell is occupied"}
	if not chunks.has_chunk(WorldGen.chunk_of(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5))):
		return {"ok": false, "reason": "Terrain not loaded here"}
	if chunks.gen.cell_relief(cell) > MAX_RELIEF:
		return {"ok": false, "reason": "Ground is too uneven"}
	if chunks.blocks_cell(cell):
		return {"ok": false, "reason": "Blocked by a tree, rock or bush"}
	var y: float = chunks.gen.cell_height(cell)
	for step: Vector2i in BuildingDB.DIRS:
		var nb: Vector2i = cell + step
		if session.buildings.has(nb) and absf(chunks.gen.cell_height(nb) - y) > 0.001:
			return {"ok": false, "reason": "Not level with the neighbouring machine"}
	if not session.is_creative() and session.inventory.count(kind) < 1:
		return {"ok": false, "reason": "You have no %s (craft one)" % BuildingDB.display_name(kind)}
	return {"ok": true, "reason": ""}


func place(kind: String, cell: Vector2i, rot: int) -> Dictionary:
	var check: Dictionary = check_place(kind, cell, rot)
	if not check["ok"]:
		return check
	if not session.is_creative():
		session.inventory.remove(kind, 1)
	session.buildings[cell] = {"kind": kind, "rot": rot}
	if kind == "crusher":
		session.crusher_entry(cell)
	session.dirty = true
	_spawn(cell)
	_refresh_visibility()
	AppLog.debug("build", "placed %s at %s rot %d" % [kind, cell, rot])
	buildings_changed.emit()
	cell_changed.emit(cell)
	return check


## Remove a machine. In survival the machine item and any crusher contents come back.
func remove(cell: Vector2i) -> Dictionary:
	if not session.buildings.has(cell):
		return {"ok": false, "reason": "Nothing to remove here"}
	var kind: String = session.buildings[cell]["kind"]
	if not session.is_creative():
		# Refund everything or nothing: a full stack must not silently swallow the refund.
		var refund: Dictionary = {kind: 1}
		if session.crushers.has(cell):
			var e: Dictionary = session.crushers[cell]
			refund["ore"] = int(refund.get("ore", 0)) + int(e["hopper"])
			refund["crushed_ore"] = int(refund.get("crushed_ore", 0)) + int(e["output"])
		for id: String in refund:
			if int(refund[id]) > 0 and ItemDB.MAX_STACK - session.inventory.count(id) < int(refund[id]):
				return {"ok": false, "reason": "Not enough room in your inventory for the refund (%s)" % ItemDB.item_name(id)}
		for id: String in refund:
			session.inventory.add(id, int(refund[id]))
	session.buildings.erase(cell)
	session.crushers.erase(cell)
	session.dirty = true
	if nodes.has(cell):
		var n: Node3D = nodes[cell]
		if n == _highlighted:
			_highlighted = null
		nodes.erase(cell)
		n.queue_free()
	AppLog.debug("build", "removed %s at %s" % [kind, cell])
	buildings_changed.emit()
	cell_changed.emit(cell)
	return {"ok": true, "reason": "", "kind": kind}


func _spawn(cell: Vector2i) -> void:
	var b: Dictionary = session.buildings[cell]
	var model: Node3D = MachineLoader.make(b["kind"])
	model.name = "%s_%d_%d" % [b["kind"], cell.x, cell.y]
	model.position = model_position(cell)
	model.rotation.y = -int(b["rot"]) * PI * 0.5
	add_child(model)
	_add_footing(model)
	nodes[cell] = model


func _add_footing(model: Node3D) -> void:
	var footing: Node3D = (load(FOOTING) as PackedScene).instantiate()
	for mi: MeshInstance3D in footing.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = load("res://visuals/materials/ent_stone.tres")
	model.add_child(footing)


func _refresh_visibility() -> void:
	for cell: Vector2i in nodes:
		var n: Node3D = nodes[cell]
		n.visible = chunks.has_chunk(WorldGen.chunk_of(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)))


func set_angle(cell: Vector2i, angle: float) -> void:
	if nodes.has(cell):
		MachineLoader.animate(nodes[cell], angle)


## ---------------------------------------------------------------- preview ghost

func show_preview(kind: String, cell: Vector2i, rot: int, valid: bool) -> void:
	if _ghost == null or _ghost_kind != kind:
		hide_preview()
		_ghost = MachineLoader.make(kind)
		_ghost.name = "PlacementPreview"
		_ghost_kind = kind
		add_child(_ghost)
	_ghost.position = model_position(cell)
	_ghost.rotation.y = -rot * PI * 0.5
	_ghost.visible = true
	var mat: StandardMaterial3D = _ghost_material(valid)
	_apply_overlay(_ghost, mat)


func hide_preview() -> void:
	if _ghost != null:
		_ghost.queue_free()
		_ghost = null
		_ghost_kind = ""


func has_preview() -> bool:
	return _ghost != null


static var _ok_mat: StandardMaterial3D = null
static var _bad_mat: StandardMaterial3D = null


static func _ghost_material(valid: bool) -> StandardMaterial3D:
	if _ok_mat == null:
		_ok_mat = _make_ghost(Color(0.25, 0.9, 0.4, 0.45))
		_bad_mat = _make_ghost(Color(0.95, 0.25, 0.2, 0.5))
	return _ok_mat if valid else _bad_mat


static func _make_ghost(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## ---------------------------------------------------------------- picking / highlight

## Nearest machine under a ray. Returns {} or {cell, kind, t}.
func raycast_buildings(origin: Vector3, dir: Vector3, max_dist: float = 120.0) -> Dictionary:
	var d: Vector3 = dir.normalized()
	var best: Dictionary = {}
	var best_t: float = max_dist
	for cell: Vector2i in nodes:
		var n: Node3D = nodes[cell]
		if not n.visible:
			continue
		var y: float = n.position.y
		var t: float = _ray_box(origin, d, Vector3(cell.x, y, cell.y),
			Vector3(cell.x + 1.0, y + BOX_HEIGHT, cell.y + 1.0))
		if t >= 0.0 and t < best_t:
			best_t = t
			best = {"cell": cell, "kind": session.buildings[cell]["kind"], "t": t}
	return best


static func _ray_box(o: Vector3, d: Vector3, lo: Vector3, hi: Vector3) -> float:
	var tmin: float = 0.0
	var tmax: float = INF
	for axis in 3:
		var od: float = o[axis]
		var dd: float = d[axis]
		if absf(dd) < 1.0e-9:
			if od < lo[axis] or od > hi[axis]:
				return -1.0
		else:
			var t1: float = (lo[axis] - od) / dd
			var t2: float = (hi[axis] - od) / dd
			tmin = maxf(tmin, minf(t1, t2))
			tmax = minf(tmax, maxf(t1, t2))
			if tmin > tmax:
				return -1.0
	return tmin


## Highlight one machine (or clear with a cell that has none).
func highlight_cell(cell: Variant) -> void:
	var target: Node3D = null
	if cell is Vector2i and nodes.has(cell):
		target = nodes[cell]
	if target == _highlighted:
		return
	if _highlighted != null and is_instance_valid(_highlighted):
		_apply_overlay(_highlighted, null)
	_highlighted = target
	if target != null:
		_apply_overlay(target, WorldAssets.highlight_material())


static func _apply_overlay(root: Node, mat: Material) -> void:
	if root is GeometryInstance3D:
		(root as GeometryInstance3D).material_overlay = mat
	for child: Node in root.get_children():
		_apply_overlay(child, mat)
