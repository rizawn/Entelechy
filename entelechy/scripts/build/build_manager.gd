class_name BuildManager
extends Node3D
## Grid construction: placement rules, preview ghost, removal, picking and highlighting
## of placed machines and workshop parts. The authoritative data is session.buildings and
## session.structures; nodes are views.

signal buildings_changed
signal cell_changed(cell: Vector2i)

const MAX_RELIEF: float = 0.35
const BOX_HEIGHT: float = 1.2
## Machines stand on a stone footing that takes up the unevenness of the ground.
const FOOTING: String = "res://visuals/models/foundation.glb"
const FOOTING_HEIGHT: float = 0.12
const MAX_STRUCTURES: int = 4096
const STOREY: float = 2.5
## First slot number of each structure layer in session.structures keys.
const SLOTS: Dictionary = {"floor": 0, "edge": 1, "post": 5, "beam": 9, "roof": 11}
const SLOT_COUNT: int = 12

var session: GameSession = null
var chunks: ChunkManager = null
var nodes: Dictionary = {} # Vector2i -> Node3D
var parts: Dictionary = {} # Vector3i -> Node3D, workshop parts
var wheel_cells: Dictionary = {} # cells a waterwheel hangs over -> the wheel's own cell
static var models: MachineModels = MachineModels.new()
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
	for key: Vector3i in session.structures:
		_spawn_part(key)
	_refresh_visibility()


static func cell_of(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x), floori(pos.z))


func model_position(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, base_y(cell) + FOOTING_HEIGHT, cell.y + 0.5)


## Height machines and parts stand on: the floor or foundation of the cell, else the ground.
func base_y(cell: Vector2i) -> float:
	var floor_key: Vector3i = Vector3i(cell.x, cell.y, 0)
	return float(session.structures[floor_key]["y"]) if session.structures.has(floor_key) else chunks.gen.cell_height(cell)


## Walking height: the terrain, or a floor above it.
func walk_y(x: float, z: float) -> float:
	var key: Vector3i = Vector3i(floori(x), floori(z), 0)
	var ground: float = chunks.gen.height(x, z)
	return maxf(ground, float(session.structures[key]["y"])) if session.structures.has(key) else ground


## True when a walker standing at (x, z) would be inside a wall or railing.
func wall_at(x: float, z: float) -> bool:
	var c: Vector2i = Vector2i(floori(x), floori(z))
	for rot in 4:
		for own: bool in [true, false]: # a wall belongs to one cell but blocks both sides
			var cell: Vector2i = c if own else c + BuildingDB.DIRS[rot]
			var key: Vector3i = Vector3i(cell.x, cell.y, 1 + (rot if own else (rot + 2) % 4))
			if session.structures.has(key) and session.structures[key]["kind"] != "doorway":
				var f: float = [1.0 - (x - c.x), 1.0 - (z - c.y), x - c.x, z - c.y][rot]
				if f < 0.12:
					return true
	return false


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
	if not chunks.has_chunk(WorldGen.chunk_of(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5))):
		return {"ok": false, "reason": "Terrain not loaded here"}
	if chunks.gen.cell_relief(cell) > MAX_RELIEF and not session.structures.has(Vector3i(cell.x, cell.y, 0)):
		return {"ok": false, "reason": "Ground is too uneven (a foundation levels it)"}
	if base_y(cell) < chunks.gen.water_level():
		return {"ok": false, "reason": "Under water"}
	if kind == "waterwheel":
		var why: String = _wheel_problem(cell, rot)
		if why != "":
			return {"ok": false, "reason": why}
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

static func slot_of(kind: String, rot: int) -> int:
	var layer: String = BuildingDB.STRUCTURES[kind]["slot"]
	match layer:
		"edge", "post":
			return int(SLOTS[layer]) + posmod(rot, 4)
		"beam":
			return int(SLOTS[layer]) + posmod(rot, 2)
	return int(SLOTS[layer])


func _check_part(kind: String, cell: Vector2i, rot: int) -> Dictionary:
	if rot < 0 or rot > 3:
		return {"ok": false, "reason": "Bad rotation"}
	if session.structures.size() >= MAX_STRUCTURES:
		return {"ok": false, "reason": "Building limit reached"}
	if session.structures.has(Vector3i(cell.x, cell.y, slot_of(kind, rot))):
		return {"ok": false, "reason": "There is already a part here"}
	if not chunks.has_chunk(WorldGen.chunk_of(Vector3(cell.x + 0.5, 0.0, cell.y + 0.5))):
		return {"ok": false, "reason": "Terrain not loaded here"}
	if chunks.blocks_cell(cell):
		return {"ok": false, "reason": "Blocked by a tree, rock or bush"}
	var layer: String = BuildingDB.STRUCTURES[kind]["slot"]
	var y: Variant = _part_y(kind, cell)
	if y == null:
		return {"ok": false, "reason": "Too steep: the foundation would not reach the ground" if kind == "foundation" \
			else ("Needs a post, wall or beam next to it" if layer == "beam" or layer == "roof" else "Ground is too uneven (a foundation levels it)")}
	if layer == "floor" and session.buildings.has(cell):
		return {"ok": false, "reason": "A machine stands here. Floors go in first."}
	if float(y) < chunks.gen.water_level():
		return {"ok": false, "reason": "Under water"}
	if not session.is_creative() and session.inventory.count(kind) < 1:
		return {"ok": false, "reason": "You have no %s (craft one)" % BuildingDB.display_name(kind)}
	return {"ok": true, "reason": ""}


## Height a part would stand at, or null when nothing holds it.
func _part_y(kind: String, cell: Vector2i) -> Variant:
	var gen: WorldGen = chunks.gen
	match String(BuildingDB.STRUCTURES[kind]["slot"]):
		"floor":
			if kind == "floor":
				return gen.cell_height(cell) if gen.cell_relief(cell) <= MAX_RELIEF else null
			var c: PackedFloat32Array = gen.cell_corners(cell)
			var top: float = maxf(maxf(c[0], c[1]), maxf(c[2], c[3]))
			var low: float = minf(minf(c[0], c[1]), minf(c[2], c[3]))
			# Continue a neighbour's level when it clears the ground here.
			for d: Vector2i in BuildingDB.DIRS:
				var nb: Vector3i = Vector3i(cell.x + d.x, cell.y + d.y, 0)
				if session.structures.has(nb):
					var ny: float = session.structures[nb]["y"]
					if ny >= top - 0.05 and ny - low <= 1.5:
						return ny
			var y: float = ceilf((top - 0.05) * 4.0) / 4.0
			return y if y - low <= 1.5 else null
		"beam", "roof":
			for d: Vector2i in [Vector2i.ZERO] + BuildingDB.DIRS:
				for slot in range(1, SLOT_COUNT):
					var k: Vector3i = Vector3i(cell.x + d.x, cell.y + d.y, slot)
					if session.structures.has(k) and session.structures[k]["kind"] != "railing":
						return float(session.structures[k]["y"])
			return null
	return base_y(cell) if gen.cell_relief(cell) <= MAX_RELIEF or session.structures.has(Vector3i(cell.x, cell.y, 0)) else null


func _place_part(kind: String, cell: Vector2i, rot: int) -> void:
	var key: Vector3i = Vector3i(cell.x, cell.y, slot_of(kind, rot))
	session.structures[key] = {"kind": kind, "rot": rot, "y": float(_part_y(kind, cell))}
	_spawn_part(key)


func remove_part(key: Vector3i) -> Dictionary:
	if not session.structures.has(key):
		return {"ok": false, "reason": "Nothing to remove here"}
	var kind: String = session.structures[key]["kind"]
	if key.z == 0 and session.buildings.has(Vector2i(key.x, key.y)):
		return {"ok": false, "reason": "A machine stands on it. Remove the machine first."}
	if not session.is_creative() and session.inventory.add(kind, 1) != 1:
		return {"ok": false, "reason": "Not enough room in your inventory for the refund (%s)" % ItemDB.item_name(kind)}
	session.structures.erase(key)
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
	parts[key] = model


# ---------------------------------------------------------------- machines

func place(kind: String, cell: Vector2i, rot: int) -> Dictionary:
	var check: Dictionary = check_place(kind, cell, rot)
	if not check["ok"]:
		return check
	if not session.is_creative():
		session.inventory.remove(kind, 1)
	session.count_stat("placed:" + kind, 1)
	if BuildingDB.is_structure(kind):
		_place_part(kind, cell, rot)
		session.dirty = true
		_refresh_visibility()
		cell_changed.emit(cell)
		return check
	session.buildings[cell] = {"kind": kind, "rot": rot}
	if BuildingDB.PROCESS.has(kind):
		session.crusher_entry(cell)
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
		for id: String in refund:
			if int(refund[id]) > 0 and ItemDB.MAX_STACK - session.inventory.count(id) < int(refund[id]):
				return {"ok": false, "reason": "Not enough room in your inventory for the refund (%s)" % ItemDB.item_name(id)}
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
		var y: Variant = _part_y(kind, cell)
		_ghost.position = Vector3(cell.x + 0.5, base_y(cell) if y == null else float(y), cell.y + 0.5)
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
			var t: float = _ray_box(origin, d, Vector3(cell.x, y - (1.2 if own != cell else 0.0), cell.y), Vector3(cell.x + 1.0, y + top, cell.y + 1.0))
			if t >= 0.0 and t < best_t:
				best_t = t
				best = {"cell": own, "kind": session.buildings[own]["kind"], "t": t}
		for slot in SLOT_COUNT:
			var key: Vector3i = Vector3i(cell.x, cell.y, slot)
			if session.structures.has(key):
				var t: float = _ray_part(origin, d, key)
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


func _ray_part(origin: Vector3, d: Vector3, key: Vector3i) -> float:
	var y: float = session.structures[key]["y"]
	var kind: String = session.structures[key]["kind"]
	var lo: Vector3 = Vector3(0.0, 0.0, 0.0)
	var hi: Vector3 = Vector3(1.0, 0.05, 1.0)
	if key.z >= 1 and key.z <= 4:
		hi.y = 1.05 if kind == "railing" else STOREY
		match key.z - 1:
			0: lo.x = 0.88
			1: lo.z = 0.88
			2: hi.x = 0.12
			3: hi.z = 0.12
	elif key.z >= 5 and key.z <= 8:
		var corner: Vector2 = [Vector2(0.86, 0.86), Vector2(0.0, 0.86), Vector2(0.0, 0.0), Vector2(0.86, 0.0)][key.z - 5]
		lo = Vector3(corner.x, 0.0, corner.y)
		hi = Vector3(corner.x + 0.14, STOREY, corner.y + 0.14)
	elif key.z >= 9:
		lo.y = STOREY - (0.2 if key.z < 11 else 0.0)
		hi.y = STOREY + (0.0 if key.z < 11 else 0.4)
	elif kind == "foundation":
		lo.y = -1.5
	var base: Vector3 = Vector3(key.x, y, key.y)
	return _ray_box(origin, d, base + lo, base + hi)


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
