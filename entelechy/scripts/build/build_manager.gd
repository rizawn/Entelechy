class_name BuildManager
extends Node3D
## Grid construction: placement rules, preview ghost, removal, picking and highlighting
## of placed machines and workshop parts. The authoritative data is session.buildings and
## session.structures; nodes are views.

signal buildings_changed
signal cell_changed(cell: Vector2i)

const BOX_HEIGHT: float = 1.2
## Machines that are lower or higher than that, for picking.
static var PICK_TOP: Dictionary = BuildingDB.shared({"conveyor": 0.6, "conveyor_corner": 0.6, "splitter": 0.6, "merger": 0.6, "sorter": 0.6, "water_pipe": 0.6, "steam_pipe": 0.6, "steam_elbow": 0.6, "inclined_conveyor": 2.8, "power_pole": 2.6, "boiler": 1.7, "steam_engine": 1.5,
	"industrial_boiler": 2.8, "industrial_tank": 2.6, "silo": 3.4, "blast_furnace": 4.0, "steel_furnace": 2.6, "industrial_furnace": 2.6, "industrial_kiln": 2.0, "utility_pole": 4.4,
	"industrial_press": 2.2, "steam_accumulator": 1.7, "quarry_machine": 1.8, "industrial_drill": 1.8, "steam_drill": 1.7, "steam_excavator": 1.7, "electric_excavator": 1.4, "grading_rig": 1.8, "earthmover": 2.3, "concrete_hopper": 1.15, "pouring_boom": 2.4, "steam_piston_drill": 1.7, "reinforced_drill": 1.7, "dc_drill": 1.7, "geared_drill": 1.7, "precision_drill": 1.8, "smart_drill": 1.8, "plc_drill": 1.9, "multi_drill": 1.8, "hydraulic_drill": 2.4, "cnc_rig": 2.3, "extraction_station": 2.2, "concrete_mixer_2": 1.8, "ore_crusher": 1.7, "steam_main": 0.8, "steam_main_junction": 0.8,
	"rail": 0.25, "rail_curve": 0.25, "rail_switch": 0.3, "rail_switch_left": 0.3, "rail_buffer": 0.7, "rail_signal": 2.6, "catenary_mast": 3.9, "traction_substation": 1.7})
## Machines stand on a stone footing that takes up the unevenness of the ground.
const FOOTING: String = "res://visuals/models/foundation.glb"
const FOOTING_HEIGHT: float = 0.12

var session: GameSession = null
var chunks: ChunkManager = null
var nodes: Dictionary = {} # Vector2i -> Node3D
var parts: Dictionary = {} # Vector3i -> Node3D, workshop parts
var rules: BuildParts = null
var where: Placement = null
## Storey that parts are placed on, 0 for the ground.
var level: int = 0
var under_car: Callable = Callable() # track piece -> whether a car stands on it
var wheel_cells: Dictionary = {} # cells a waterwheel hangs over -> the wheel's own cell
static var models: MachineModels = MachineModels.new()
var _ghost: Node3D = null
var _ghost_kind: String = ""
var _highlighted: Node3D = null


func setup(game_session: GameSession, chunk_manager: ChunkManager) -> void:
	session = game_session
	chunks = chunk_manager
	rules = BuildParts.new(session, chunks.gen)
	where = Placement.new(self)
	chunks.chunk_loaded.connect(func(_c: Vector2i) -> void: _refresh_visibility())
	chunks.chunk_unloaded.connect(func(_c: Vector2i) -> void: _refresh_visibility())
	for cell: Vector2i in session.buildings:
		_spawn(cell)
	for key: Vector3i in session.structures:
		_spawn_part(key)
	for key: Vector3i in session.structures:
		if session.structures[key]["kind"] == "gable_wall":
			_shape_gables(Vector2i(key.x, key.y))
	_refresh_visibility()


static func cell_of(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x), floori(pos.z))


## Where the model of a machine stands: the middle of its own cell, on its storey. A tap hangs on
## its tree.
func model_position(cell: Vector2i) -> Vector3:
	if nodes.has(cell): # it stands already: the height of the ground is slow to work out
		return (nodes[cell] as Node3D).position
	var g: Vector2i = BuildingDB.ground(cell)
	var tree: Dictionary = Deposits.find(chunks.gen, session.buildings[cell].get("vein", "")) if session.buildings.get(cell, {}).get("kind") == "tree_tap" else {}
	if not tree.is_empty():
		return tree["pos"]
	return Vector3(g.x + 0.5, base_y(cell) + (FOOTING_HEIGHT if g == cell else 0.0), g.y + 0.5)


## A machine stands where a walker with feet at this height would be.
func stands_at(cell: Vector2i, feet: float) -> bool:
	for level_ in BuildParts.LEVELS:
		var c: Vector2i = BuildingDB.on_storey(cell, level_)
		c = session.covers.get(c, c)
		if session.buildings.has(c) and session.buildings[c]["kind"] != "tree_tap" and not Rails.is_track(session.buildings[c]["kind"]) and not FleetUnit.LANES.has(session.buildings[c]["kind"]) and session.buildings[c]["kind"] != "crane_rail":
			var y: float = base_y(c)
			if feet < y + BOX_HEIGHT and feet + BuildParts.BODY > y:
				return true
	return false


func base_y(cell: Vector2i) -> float:
	return rules.base_y(cell)


## Placement rules. Returns {ok: bool, reason: String}. Machines name their storey in the cell,
## workshop parts stand on `level`.
func check_place(kind: String, cell: Vector2i, rot: int) -> Dictionary:
	if BuildingDB.is_structure(kind):
		return where.part(kind, cell, rot, level)
	return where.machine(kind, cell, rot)


## Puts up a part that has passed every check, at a height that is known.
func add_part(kind: String, cell: Vector2i, rot: int, storey: int, y: float) -> void:
	var key: Vector3i = BuildParts.key_of(kind, cell, rot, storey)
	session.structures[key] = {"kind": kind, "rot": rot, "y": y}
	rules.index(key)
	_spawn_part(key)
	_shape_gables(cell)
	session.dirty = true
	cell_changed.emit(cell)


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
	var held: String = where.held_part(key)
	if held != "":
		return {"ok": false, "reason": held}
	var back: Dictionary = Concrete.rubble(kind) if Concrete.is_cast(kind) else {kind: 1}
	if not session.is_creative():
		if Concrete.is_cast(kind) and session.inventory.count("crowbar") < 1:
			return {"ok": false, "reason": "Concrete does not come off by hand: you need a crowbar in the bag"}
		if not session.inventory.fits(back):
			return {"ok": false, "reason": "Not enough room in your inventory for the refund (%s)" % ItemDB.cost_text(back)}
		for id: String in back:
			session.inventory.add(id, int(back[id]))
	session.structures.erase(key)
	rules.unindex(key)
	session.dirty = true
	if parts.has(key):
		if parts[key] == _highlighted:
			_highlighted = null
		(parts[key] as Node).queue_free()
		parts.erase(key)
	_shape_gables(Vector2i(key.x, key.y))
	cell_changed.emit(Vector2i(key.x, key.y))
	return {"ok": true, "reason": "", "kind": kind}


## A gable wall is cut to the roof over its own cell.
func _shape_gables(cell: Vector2i) -> void:
	for key: Vector3i in rules.by_cell.get(cell, []):
		var st: Dictionary = session.structures[key]
		if st["kind"] != "gable_wall" or not parts.has(key):
			continue
		var low: float = 0.5
		var side: int = 0 # -1 mirrors the slope
		for storey: int in [key.z / BuildParts.SLOT_COUNT - 1, key.z / BuildParts.SLOT_COUNT]:
			var roof: Dictionary = rules._at(cell, BuildParts.SLOTS["roof"], storey)
			if not roof.is_empty():
				low = clampf(float(roof["y"]) + BuildParts.STOREY - float(st["y"]), 0.02, BuildParts.STOREY)
				side = [0, -1, 0, 1][posmod(int(roof["rot"]) - int(st["rot"]), 4)] if roof["kind"] == "roof_slope" else 0
				break
		var shape: Dictionary = parts[key].get_meta("parts")
		(shape["Fill"] as Node3D).scale.y = low
		(shape["Slope"] as Node3D).position.y = low
		(shape["Slope"] as Node3D).scale.z = -1.0 if side < 0 else 1.0
		(shape["Slope"] as Node3D).visible = side != 0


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
	if where.replaces(kind, cell):
		_replace(kind, cell)
		return check
	if BuildingDB.is_structure(kind):
		add_part(kind, cell, rot, level, float(rules.stand(kind, cell, rot, level)))
		_refresh_visibility()
		return check
	session.buildings[cell] = {"kind": kind, "rot": rot}
	session.index_covers()
	if BuildingDB.is_station(kind):
		session.crusher_entry(cell)
		if BuildingDB.digs(kind):
			var vein: String = where.vein_at(cell)
			session.crusher_entry(cell)["recipe"] = RecipeDB.at(kind).filter(func(id: String) -> bool: return RecipeDB.RECIPES[id]["vein"] == vein)[0]
			if Deposits.is_patch(vein):
				session.buildings[cell]["vein"] = where.vein_id(cell, [vein])
	elif kind == "tree_tap":
		session.buildings[cell]["vein"] = where.vein_id(cell, ["latex_tree"])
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
	if (Rails.is_track(kind) or FleetUnit.LANES.has(kind)) and under_car.is_valid() and under_car.call(cell):
		return {"ok": false, "reason": "A car or vehicle stands on it"}
	if not session.is_creative():
		# Refund everything or nothing: a full stack must not silently swallow the refund.
		if session.keeper.is_valid(): # machines write down what they hold
			session.keeper.call()
		var refund: Dictionary = Logistics.contents(session, cell)
		refund[kind] = int(refund.get(kind, 0)) + 1
		for c: Vector2i in session.buildings: # cables and hoses that end here come back too
			for l: Dictionary in session.buildings[c].get("links", []):
				if l["to"] == cell and not l.get("burnt", false):
					refund[l["item"]] = int(refund.get(l["item"], 0)) + int(l["n"])
		if not session.inventory.fits(refund):
			return {"ok": false, "reason": "Not enough room in your inventory for the refund (%s)" % ItemDB.cost_text(refund)}
		for id: String in refund:
			session.inventory.add(id, int(refund[id]))
	var lost: float = float(session.buildings[cell].get("water", 0.0))
	session.ledger["steam_lost"] = float(session.ledger.get("steam_lost", 0.0)) + float(session.buildings[cell].get("steam", 0.0))
	for l: Dictionary in session.buildings[cell].get("links", []):
		lost += float(l["fill"])
	session.buildings.erase(cell)
	session.crushers.erase(cell)
	session.index_covers()
	for c: Vector2i in session.buildings:
		if session.buildings[c].get("link") == cell:
			session.buildings[c].erase("link")
		for l: Dictionary in (session.buildings[c].get("links", []) as Array).duplicate():
			if l["to"] == cell:
				lost += float(l["fill"])
				(session.buildings[c]["links"] as Array).erase(l)
	session.ledger["spilled"] = float(session.ledger.get("spilled", 0.0)) + lost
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


## Puts a newer version in the place of an older one. Belts, hoses, settings and contents stay.
func _replace(kind: String, cell: Vector2i) -> void:
	if not session.is_creative():
		session.inventory.add(session.buildings[cell]["kind"], 1)
	replace(kind, cell)


func replace(kind: String, cell: Vector2i) -> void:
	if BuildingDB.digs(kind) and BuildingDB.digs(session.buildings[cell]["kind"]):
		_take_over(kind, cell)
	session.buildings[cell]["kind"] = kind
	session.dirty = true
	(nodes[cell] as Node).queue_free()
	_highlighted = null
	_spawn(cell)
	_refresh_visibility()
	buildings_changed.emit()
	cell_changed.emit(cell)


## A better drill goes on with the field and with what lay in the old one. Wires stay where the posts are the same.
func _take_over(kind: String, cell: Vector2i) -> void:
	var b: Dictionary = session.buildings[cell]
	var old: Dictionary = session.crusher_entry(cell)
	var vein: String = RecipeDB.RECIPES[old["recipe"]]["vein"]
	session.crushers.erase(cell)
	b["kind"] = kind
	var now: Dictionary = session.crusher_entry(cell)
	now["recipe"] = RecipeDB.at(kind).filter(func(id: String) -> bool: return RecipeDB.RECIPES[id]["vein"] == vein)[0]
	now["out"] = old["out"]
	now["sum"] = old.get("sum", 0)


## Rebuilds a mechanical assembler into a steam assembler on its own place. What was inside comes back.
func upgrade_assembler(cell: Vector2i) -> Dictionary:
	var rot: int = session.buildings[cell]["rot"]
	for id: String in ["assembler_upgrade_kit", "steam_crank"]:
		if not session.is_creative() and session.inventory.count(id) < 1:
			return {"ok": false, "reason": "Needs %s in the bag" % ItemDB.item_name(id).to_lower()}
	var back: Dictionary = Logistics.contents(session, cell)
	if not session.is_creative() and not session.inventory.fits(back):
		return {"ok": false, "reason": "No room for what is inside (%s)" % ItemDB.cost_text(back)}
	var old: Dictionary = session.buildings[cell]
	var work: Dictionary = session.crushers[cell]
	session.buildings.erase(cell)
	session.index_covers()
	var check: Dictionary = where.machine("steam_assembler", cell, rot, true)
	session.buildings[cell] = old
	session.index_covers()
	if not check["ok"]:
		return {"ok": false, "reason": "It needs 2 by 2 cells, behind and to its right: %s" % String(check["reason"]).to_lower()}
	session.crushers[cell] = work
	if not session.is_creative():
		session.inventory.spend({"assembler_upgrade_kit": 1, "steam_crank": 1})
		for id: String in back:
			session.inventory.add(id, int(back[id]))
	(nodes[cell] as Node).queue_free()
	nodes.erase(cell)
	_highlighted = null
	session.crushers.erase(cell)
	session.buildings[cell] = {"kind": "steam_assembler", "rot": rot}
	session.index_covers()
	session.crusher_entry(cell)
	session.dirty = true
	_spawn(cell)
	buildings_changed.emit()
	cell_changed.emit(cell)
	return check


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
	if BuildingDB.like(b["kind"]) == "waterwheel":
		for i in [1, 2, 3]:
			wheel_cells[cell - BuildingDB.dir_of(b["rot"]) * i] = cell
	var model: Node3D = models.make(b["kind"])
	model.name = "%s_%d_%d" % [b["kind"], cell.x, cell.y]
	model.position = model_position(cell)
	model.rotation.y = -int(b["rot"]) * PI * 0.5
	add_child(model)
	if BuildingDB.ground(cell) == cell and b["kind"] != "tree_tap":
		for c: Vector2i in BuildingDB.cells_of(Vector2i.ZERO, {"kind": b["kind"], "rot": 0}):
			_add_footing(model, c)
	models.pack(model)
	models.configure(model, b)
	nodes[cell] = model


func _add_footing(model: Node3D, at: Vector2i) -> void:
	var footing: Node3D = (load(FOOTING) as PackedScene).instantiate()
	for mi: MeshInstance3D in footing.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = load("res://visuals/materials/ent_stone.tres")
	model.add_child(footing)
	footing.position += Vector3(at.x, 0.0, at.y)


func _refresh_visibility() -> void:
	for cell: Vector2i in nodes:
		var n: Node3D = nodes[cell]
		n.visible = chunks.has_chunk(WorldGen.chunk_of(Vector3(cell.x + 0.5, 0.0, BuildingDB.ground(cell).y + 0.5)))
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


## An arrow over what is in the hand, green where it leads into something.
func point(cell: Vector2i, rot: int, joined: bool) -> void:
	var a: MeshInstance3D = _ghost.get_node_or_null("Arrow")
	if a == null:
		a = LineUse.arrow()
		a.name = "Arrow"
		a.top_level = true
		_ghost.add_child(a)
	LineUse.aim(a, model_position(cell), rot)
	(a.material_override as StandardMaterial3D).albedo_color = Color(0.4, 1.0, 0.5) if joined else Color(1.0, 0.72, 0.2)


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
		for storey in BuildParts.LEVELS:
			var here: Vector2i = BuildingDB.on_storey(cell, storey)
			var wheel: bool = wheel_cells.has(here)
			var own: Vector2i = wheel_cells.get(here, session.covers.get(here, here))
			if not nodes.has(own) or not (nodes[own] as Node3D).visible:
				continue
			var y: float = (nodes[own] as Node3D).position.y
			var top: float = 2.2 if wheel else float(PICK_TOP.get(session.buildings[own]["kind"], BOX_HEIGHT))
			var t: float = BuildParts.ray_box(origin, d, Vector3(cell.x, y - (1.2 if wheel else 0.0), cell.y), Vector3(cell.x + 1.0, y + top, cell.y + 1.0))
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
