class_name BuildManager
extends Node3D
## Grid construction: placement rules, preview ghost, removal, picking and highlighting
## of placed machines and workshop parts. The authoritative data is session.buildings and
## session.structures; nodes are views.

signal buildings_changed
signal cell_changed(cell: Vector2i)

const BOX_HEIGHT: float = 1.2
## Machines stand on a stone footing that takes up the unevenness of the ground.
const FOOTING: String = "res://visuals/models/foundation.glb"
const FOOTING_HEIGHT: float = 0.12

var session: GameSession = null
var chunks: ChunkManager = null
var nodes: Dictionary = {} # Vector2i -> Node3D
var parts: Dictionary = {} # Vector3i -> Node3D, workshop parts
var rules: BuildParts = null
## Storey that parts are placed on, 0 for the ground.
var level: int = 0
var wheel_cells: Dictionary = {} # cells a waterwheel hangs over -> the wheel's own cell
static var models: MachineModels = MachineModels.new()
var _ghost: Node3D = null
var _ghost_kind: String = ""
var _highlighted: Node3D = null


func setup(game_session: GameSession, chunk_manager: ChunkManager) -> void:
	session = game_session
	chunks = chunk_manager
	rules = BuildParts.new(session, chunks.gen)
	chunks.chunk_loaded.connect(func(_c: Vector2i) -> void: _refresh_visibility())
	chunks.chunk_unloaded.connect(func(_c: Vector2i) -> void: _refresh_visibility())
	for cell: Vector2i in session.buildings:
		_spawn(cell)
	for key: Vector3i in session.structures:
		_spawn_part(key)
	_refresh_visibility()


static func cell_of(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x), floori(pos.z))


func model_position(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, base_y(cell) + FOOTING_HEIGHT, cell.y + 0.5)


func base_y(cell: Vector2i) -> float:
	return rules.base_y(cell)


## Placement rules. Returns {ok: bool, reason: String}.
func check_place(kind: String, cell: Vector2i, rot: int) -> Dictionary:
	if maxi(absi(cell.x), absi(cell.y)) >= GameSession.COORD_LIMIT:
		return {"ok": false, "reason": "Too far from the start of the world to build"}
	if BuildingDB.is_structure(kind):
		return _check_part(kind, cell, rot)
	if not BuildingDB.is_kind(kind):
		return {"ok": false, "reason": "Unknown machine"}
	if rot < 0 or rot > 3:
		return {"ok": false, "reason": "Bad rotation"}
	if session.buildings.size() >= BuildingDB.MAX_BUILDINGS:
		return {"ok": false, "reason": "Building limit reached"}
	if session.buildings.has(cell):
		return {"ok": false, "reason": "Cell is occupied"}
	if wheel_cells.has(cell):
		return {"ok": false, "reason": "A waterwheel turns here"}
	if session.structures.has(Vector3i(cell.x, cell.y, BuildParts.SLOTS["step"])):
		return {"ok": false, "reason": "Stairs are in the way"}
	if not chunks.has_chunk(WorldGen.chunk_of(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5))):
		return {"ok": false, "reason": "Terrain not loaded here"}
	if chunks.gen.cell_relief(cell) > BuildParts.MAX_RELIEF and not session.structures.has(Vector3i(cell.x, cell.y, 0)):
		return {"ok": false, "reason": "Ground is too uneven (a foundation levels it)"}
	if base_y(cell) < chunks.gen.water_level():
		return {"ok": false, "reason": "Under water"}
	if kind == "waterwheel":
		var why: String = _wheel_problem(cell, rot)
		if why != "":
			return {"ok": false, "reason": why}
	if kind == "drill" and vein_at(cell) == "":
		return {"ok": false, "reason": "Nothing to drill here. Clear a rock or an ore deposit and stand the drill on its place."}
	if chunks.blocks_cell(cell):
		return {"ok": false, "reason": "Blocked by a tree, rock or bush"}
	var y: float = base_y(cell)
	for step: Vector2i in BuildingDB.DIRS:
		var nb: Vector2i = cell + step
		if session.buildings.has(nb) and absf(base_y(nb) - y) > 0.001:
			return {"ok": false, "reason": "Not level with the neighbouring machine"}
	if not session.is_creative() and session.inventory.count(kind) < 1:
		return {"ok": false, "reason": "You have no %s (craft one)" % BuildingDB.display_name(kind)}
	return {"ok": true, "reason": ""}


func _wheel_problem(cell: Vector2i, rot: int) -> String:
	if chunks.gen.version < 3:
		return "This world was made before v0.3.0 and has no flowing rivers. Start a new world for water power."
	if absf(MechSim.wheel_flow(chunks.gen, cell, rot)) < BuildingDB.WHEEL_MIN_FLOW:
		return "The wheel (behind the shaft) must hang over flowing river water. Stand on the bank and turn it with R."
	var dir: Vector2i = BuildingDB.dir_of(rot)
	for i in [1, 2, 3]:
		if session.buildings.has(cell - dir * i) or wheel_cells.has(cell - dir * i):
			return "Something is in the way of the wheel"
	for c: Vector2i in session.buildings:
		if session.buildings[c]["kind"] == "waterwheel" and maxi(absi(c.x - cell.x), absi(c.y - cell.y)) < BuildingDB.WHEEL_SPACING:
			return "Too close to another waterwheel (%d m apart at least)" % BuildingDB.WHEEL_SPACING
	return ""


# ---------------------------------------------------------------- workshop parts

func _check_part(kind: String, cell: Vector2i, rot: int) -> Dictionary:
	if rot < 0 or rot > 3:
		return {"ok": false, "reason": "Bad rotation"}
	if session.structures.size() >= BuildParts.MAX_STRUCTURES:
		return {"ok": false, "reason": "Building limit reached"}
	if session.structures.has(BuildParts.key_of(kind, cell, rot, level)):
		return {"ok": false, "reason": "There is already a part here"}
	if not chunks.has_chunk(WorldGen.chunk_of(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5))):
		return {"ok": false, "reason": "Terrain not loaded here"}
	if chunks.blocks_cell(cell):
		return {"ok": false, "reason": "Blocked by a tree, rock or bush"}
	var y: Variant = rules.stand(kind, cell, rot, level)
	if y is String:
		return {"ok": false, "reason": y}
	if BuildingDB.STRUCTURES[kind]["slot"] in ["floor", "step"] and level == 0 and session.buildings.has(cell):
		return {"ok": false, "reason": "A machine stands here"}
	if float(y) < chunks.gen.water_level():
		return {"ok": false, "reason": "Under water"}
	if not session.is_creative() and session.inventory.count(kind) < 1:
		return {"ok": false, "reason": "You have no %s (craft one)" % BuildingDB.display_name(kind)}
	return {"ok": true, "reason": ""}


func _place_part(kind: String, cell: Vector2i, rot: int) -> void:
	var key: Vector3i = BuildParts.key_of(kind, cell, rot, level)
	session.structures[key] = {"kind": kind, "rot": rot, "y": float(rules.stand(kind, cell, rot, level))}
	rules.index(key)
	_spawn_part(key)


## Opens or closes a door or gate.
func toggle_part(key: Vector3i) -> bool:
	var st: Dictionary = session.structures[key]
	st["open"] = not st.get("open", false)
	models.set_open(parts[key], st["open"])
	session.dirty = true
	return st["open"]


func remove_part(key: Vector3i) -> Dictionary:
	if not session.structures.has(key):
		return {"ok": false, "reason": "Nothing to remove here"}
	var kind: String = session.structures[key]["kind"]
	if key.z == 0 and session.buildings.has(Vector2i(key.x, key.y)):
		return {"ok": false, "reason": "A machine stands on it. Remove the machine first."}
	if not session.is_creative() and session.inventory.add(kind, 1) != 1:
		return {"ok": false, "reason": "Not enough room in your inventory for the refund (%s)" % ItemDB.item_name(kind)}
	session.structures.erase(key)
	rules.unindex(key)
	session.dirty = true
	if parts.has(key):
		if parts[key] == _highlighted:
			_highlighted = null
		(parts[key] as Node).queue_free()
		parts.erase(key)
	cell_changed.emit(Vector2i(key.x, key.y))
	return {"ok": true, "reason": "", "kind": kind}


func _spawn_part(key: Vector3i) -> void:
	var st: Dictionary = session.structures[key]
	var model: Node3D = models.make(st["kind"])
	model.position = Vector3(key.x + 0.5, float(st["y"]), key.y + 0.5)
	model.rotation.y = -int(st["rot"]) * PI * 0.5
	add_child(model)
	models.pack(model)
	if st.get("open", false):
		models.set_open(model, true)
	if BuildingDB.STRUCTURES[st["kind"]]["slot"] == "step":
		var ground: float = rules.walk_y(key.x + 0.5, key.y + 0.5, float(st["y"]) - 0.6)
		if float(st["y"]) - ground > 0.1:
			models.add_legs(model, float(st["y"]) - ground)
	parts[key] = model


## Resource that lies under a cleared deposit, or "".
func vein_at(cell: Vector2i) -> String:
	var at: Vector3 = Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)
	for c: Vector2i in [WorldGen.chunk_of(at - Vector3(1, 0, 1)), WorldGen.chunk_of(at + Vector3(1, 0, 1)),
			WorldGen.chunk_of(at + Vector3(1, 0, -1)), WorldGen.chunk_of(at + Vector3(-1, 0, 1))]:
		for r: Dictionary in chunks.gen.chunk_resources(c):
			if r["kind"] in ["rock", "ore"] and Vector2(r["pos"].x - at.x, r["pos"].z - at.z).length() < 1.2:
				return r["kind"]
	return ""


# ---------------------------------------------------------------- machines

func place(kind: String, cell: Vector2i, rot: int) -> Dictionary:
	var check: Dictionary = check_place(kind, cell, rot)
	if not check["ok"]:
		return check
	if not session.is_creative():
		session.inventory.remove(kind, 1)
	session.count_stat("placed:" + kind, 1)
	if int(session.stats.get("assembled:" + kind, 0)) > 0: # one of those the assembler made
		session.count_stat("assembled:" + kind, -1)
		session.count_stat("placed_assembled", 1)
	if BuildingDB.is_structure(kind):
		_place_part(kind, cell, rot)
		session.dirty = true
		_refresh_visibility()
		cell_changed.emit(cell)
		return check
	session.buildings[cell] = {"kind": kind, "rot": rot}
	if BuildingDB.is_station(kind):
		session.crusher_entry(cell)
		if kind == "drill":
			session.crusher_entry(cell)["recipe"] = "drill_ore" if vein_at(cell) == "ore" else "drill_stone"
	session.dirty = true
	_spawn(cell)
	_refresh_visibility()
	AppLog.debug("build", "placed %s at %s rot %d" % [kind, cell, rot])
	buildings_changed.emit()
	cell_changed.emit(cell)
	return check


## Remove a machine. In survival the machine item and everything inside it come back.
func remove(cell: Vector2i) -> Dictionary:
	if not session.buildings.has(cell):
		return {"ok": false, "reason": "Nothing to remove here"}
	var kind: String = session.buildings[cell]["kind"]
	if not session.is_creative():
		# Refund everything or nothing: a full stack must not silently swallow the refund.
		var refund: Dictionary = Logistics.contents(session, cell)
		refund[kind] = int(refund.get(kind, 0)) + 1
		if not session.inventory.fits(refund):
			return {"ok": false, "reason": "Not enough room in your inventory for the refund (%s)" % ItemDB.cost_text(refund)}
		for id: String in refund:
			session.inventory.add(id, int(refund[id]))
	session.buildings.erase(cell)
	session.crushers.erase(cell)
	for c: Vector2i in session.buildings:
		if session.buildings[c].get("link") == cell:
			session.buildings[c].erase("link")
	for c: Vector2i in wheel_cells.keys():
		if wheel_cells[c] == cell:
			wheel_cells.erase(c)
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


## Changes a control of a placed machine ("on", "gear", "link") and rebuilds the line.
func configure(cell: Vector2i, prop: String, value: Variant) -> void:
	if value == null:
		session.buildings[cell].erase(prop)
	else:
		session.buildings[cell][prop] = value
	session.dirty = true
	models.configure(nodes[cell], session.buildings[cell])
	buildings_changed.emit()


func _spawn(cell: Vector2i) -> void:
	var b: Dictionary = session.buildings[cell]
	if b["kind"] == "waterwheel":
		for i in [1, 2, 3]:
			wheel_cells[cell - BuildingDB.dir_of(b["rot"]) * i] = cell
	var model: Node3D = models.make(b["kind"])
	model.name = "%s_%d_%d" % [b["kind"], cell.x, cell.y]
	model.position = model_position(cell)
	model.rotation.y = -int(b["rot"]) * PI * 0.5
	add_child(model)
	_add_footing(model)
	models.pack(model)
	models.configure(model, b)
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
	for key: Vector3i in parts:
		(parts[key] as Node3D).visible = chunks.has_chunk(WorldGen.chunk_of(Vector3(key.x + 0.5, 0.0, key.y + 0.5)))


## ---------------------------------------------------------------- preview ghost

func show_preview(kind: String, cell: Vector2i, rot: int, valid: bool) -> void:
	if _ghost == null or _ghost_kind != kind:
		hide_preview()
		_ghost = models.make(kind)
		_ghost.name = "PlacementPreview"
		_ghost_kind = kind
		add_child(_ghost)
	if BuildingDB.is_structure(kind):
		var y: Variant = rules.stand(kind, cell, rot, level)
		_ghost.position = Vector3(cell.x + 0.5, base_y(cell) + level * BuildParts.STOREY if y is String else float(y), cell.y + 0.5)
	else:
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

## Nearest machine or workshop part under a ray: {} or {cell, kind, t} or {part, cell, kind, t}.
## Walks the grid cells below the ray, so the cost does not grow with the number of machines.
func raycast_buildings(origin: Vector3, dir: Vector3, max_dist: float = 120.0) -> Dictionary:
	var d: Vector3 = dir.normalized()
	var best: Dictionary = {}
	var best_t: float = max_dist
	var cell: Vector2i = cell_of(origin)
	var flat: Vector2 = Vector2(d.x, d.z)
	var inc: Vector2i = Vector2i(1 if d.x > 0.0 else -1, 1 if d.z > 0.0 else -1)
	var per: Vector2 = Vector2(INF if absf(d.x) < 1.0e-9 else absf(1.0 / d.x), INF if absf(d.z) < 1.0e-9 else absf(1.0 / d.z))
	var next: Vector2 = Vector2(
		INF if is_inf(per.x) else ((cell.x + (1 if d.x > 0.0 else 0)) - origin.x) / d.x,
		INF if is_inf(per.y) else ((cell.y + (1 if d.z > 0.0 else 0)) - origin.z) / d.z)
	var enter: float = 0.0
	while enter <= best_t:
		var own: Vector2i = wheel_cells.get(cell, cell)
		if nodes.has(own) and (nodes[own] as Node3D).visible:
			var y: float = (nodes[own] as Node3D).position.y
			var top: float = 2.2 if own != cell else BOX_HEIGHT
			var t: float = BuildParts.ray_box(origin, d, Vector3(cell.x, y - (1.2 if own != cell else 0.0), cell.y), Vector3(cell.x + 1.0, y + top, cell.y + 1.0))
			if t >= 0.0 and t < best_t:
				best_t = t
				best = {"cell": own, "kind": session.buildings[own]["kind"], "t": t}
		for key: Vector3i in rules.by_cell.get(cell, []):
			var t: float = rules.ray(origin, d, key)
			if t >= 0.0 and t < best_t:
				best_t = t
				best = {"part": key, "cell": cell, "kind": session.structures[key]["kind"], "t": t}
		if flat.length_squared() < 1.0e-12:
			break
		if next.x < next.y:
			enter = next.x
			next.x += per.x
			cell.x += inc.x
		else:
			enter = next.y
			next.y += per.y
			cell.y += inc.y
	return best


## Highlight one machine (or clear with a cell that has none).
func highlight_cell(cell: Variant) -> void:
	var target: Node3D = null
	if cell is Vector2i and nodes.has(cell):
		target = nodes[cell]
	elif cell is Vector3i and parts.has(cell):
		target = parts[cell]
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
