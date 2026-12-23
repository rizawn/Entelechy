class_name MachineModels
extends RefCounted
## Models of machines and workshop parts, and how they move. BuildManager.models is the shared one.
##
## var mv := MachineModels.new()
## var node := mv.make("gears")          # Node3D, one 1 m cell
## mv.animate(node, output_shaft_angle)  # absolute, signed radians
##
## Cell conventions (same for every kind):
## - origin = cell centre on the floor; footprint x,z in [-0.5, 0.5]; height <= 1 m.
## - chain shaft axis along local +X at y = 0.5, z = 0. Input coupling at x = -0.5
##   (Marker3D "PortIn"), output coupling at x = +0.5 (Marker3D "PortOut").
## - +X is the output direction. Use yaw_for_rot(rot) for Atlas rot 0..3.
## - animate(angle): angle is the OUTPUT shaft angle in radians, positive =
##   right-hand rotation about local +X. Every moving pivot gets
##   rotation.x = ratio * angle (absolute, never accumulated). Ratios:
##   crank/shaft/load 1; gears sun (input) -2, planets +4, ring (output) +1;
##   crusher roller A +1, roller B -1.

const Lib := preload("material_library.gd")
## Kinds whose model file has another name (foundation.glb is the small footing below machines).
const FILES: Dictionary = {"foundation": "foundation_block"}
const ALIASES: Dictionary = {"gear": "gears", "crusher_rollers": "crusher"}
const AXIS := Vector3(0.0, 0.5, 0.0)
const PLANET_R := 0.216

## kind -> { spin group name: [ratio, pivot, follows the input half?, axis if not "x"] }
static var SPIN: Dictionary = {
	"crank": {"Spin_Main": [1.0, AXIS]},
	"shaft": {"Spin_Main": [1.0, AXIS]},
	"gears": {
		"Spin_Sun": [-2.0, AXIS],
		"Spin_Ring": [1.0, AXIS],
		"Spin_Planet1": [4.0, _planet(0.0)],
		"Spin_Planet2": [4.0, _planet(TAU / 3.0)],
		"Spin_Planet3": [4.0, _planet(2.0 * TAU / 3.0)],
	},
	"load": {"Spin_Main": [1.0, AXIS]},
	"crusher": {"Spin_A": [1.0, AXIS], "Spin_B": [-1.0, Vector3(0.0, 0.5, 0.17)]},
	"waterwheel": {"Spin_Main": [1.0, AXIS]},
	"gearbox": {"Spin_In": [1.0, AXIS, true], "Spin_Out": [1.0, AXIS]},
	"junction": {"Spin_Main": [1.0, AXIS], "Spin_Side": [1.0, AXIS, false, "z"]},
	"pulley": {"Spin_Main": [1.0, AXIS]},
	"clutch": {"Spin_In": [1.0, AXIS, true], "Spin_Out": [1.0, AXIS]},
	"flywheel": {"Spin_Main": [1.0, AXIS]},
	"brake": {"Spin_Main": [1.0, AXIS]},
	"sawmill": {"Spin_Main": [1.0, AXIS]},
	"conveyor": {"Spin_Side": [1.0, AXIS, false, "z"]},
	"shaft_bearing": {"Spin_Main": [1.0, AXIS]},
	"gears_large": {
		"Spin_Sun": [-4.0, AXIS],
		"Spin_Ring": [1.0, AXIS],
		"Spin_Planet1": [8.0 / 3.0, _planet(0.0, 0.2)],
		"Spin_Planet2": [8.0 / 3.0, _planet(TAU / 3.0, 0.2)],
		"Spin_Planet3": [8.0 / 3.0, _planet(2.0 * TAU / 3.0, 0.2)],
	},
	"sifter": {"Spin_Main": [1.0, AXIS]},
	"trip_hammer": {"Spin_Main": [1.0, AXIS]},
	"grinder": {"Spin_Main": [1.0, AXIS]},
	"lathe": {"Spin_Main": [1.0, AXIS]},
	"drill": {"Spin_Main": [1.0, AXIS], "Spin_Rod": [2.0 / 3.0, Vector3.ZERO, false, "y"]},
	"assembler": {"Spin_Main": [1.0, AXIS], "Spin_Side": [-2.0, Vector3(0.0, 0.8, 0.0)]},
}
## Parts that the shaft shakes or lifts: kind -> [pivot, turn (rad) or move (m) at the top, times per
## turn, falls back at once?]
const ROCKS: Dictionary = {
	"sifter": [Vector3.ZERO, Vector3(0.022, 0.0, 0.0), 1.0, false],
	"trip_hammer": [Vector3(0.07, 0.69, 0.40), Vector3(0.2, 0.0, 0.0), 4.0, true],
	"assembler": [Vector3.ZERO, Vector3(0.0, 0.09, 0.0), 1.0, true],
}
## kind -> [lever pivot, axis]
const LEVERS: Dictionary = {"gearbox": [Vector3(0.0, 0.66, 0.0), Vector3(0, 0, 1)],
	"clutch": [Vector3(0.145, 0.35, 0.22), Vector3(0, 0, 1)], "brake": [Vector3(0.06, 0.53, 0.31), Vector3(1, 0, 0)]}

const STATES: Dictionary = {
	"running": [Color(0.24, 0.85, 0.32), 0.7],
	"idle": [Color(0.95, 0.62, 0.18), 0.5],
	"stalled": [Color(1.0, 0.22, 0.16), 1.8],
	"invalid": [Color(1.0, 0.22, 0.16), 0.8],
	"off": [Color(0, 0, 0), 0.0],
}

var _base: String
var _materials: Dictionary = {}
var _merged: Dictionary = {} # id -> Mesh
var _packed: Dictionary = {} # kind -> Array of meshes, one per moving part
var _lamps: Dictionary = {} # state -> material, shared so that the renderer can batch the lamps
var _ring: TorusMesh = TorusMesh.new()
var _ghost_ok: StandardMaterial3D
var _ghost_bad: StandardMaterial3D
var _ring_on: StandardMaterial3D
var _ring_off: StandardMaterial3D


func _init() -> void:
	_base = (get_script() as Script).resource_path.get_base_dir()
	_ring.inner_radius = 0.074
	_ring.outer_radius = 0.081
	_ring.rings = 24
	_ring.ring_segments = 6
	_ghost_ok = _flat(Color(0.35, 0.78, 1.0, 0.42))
	_ghost_bad = _flat(Color(1.0, 0.32, 0.25, 0.42))
	_ring_on = _enamel(Color(0.10, 0.36, 0.14))
	_ring_off = _enamel(Color(0.20, 0.20, 0.20))


static func kinds() -> PackedStringArray:
	return ItemDB.placeables()


## Atlas rotation index (0 +X, 1 +Z, 2 -X, 3 -Z) -> Node3D.rotation.y.
static func yaw_for_rot(rot: int) -> float:
	return -float(posmod(rot, 4)) * PI * 0.5


static func spin_ratios(kind: String) -> Dictionary:
	var k: String = ALIASES.get(kind, kind)
	var out := {}
	if SPIN.has(k):
		for g: String in SPIN[k]:
			out["Pivot_" + g.trim_prefix("Spin_")] = SPIN[k][g][0]
	return out


## Builds one machine. Returns null (and push_error) for an unknown kind.
func make(kind: String) -> Node3D:
	var k: String = ALIASES.get(kind, kind)
	if not BuildingDB.is_placeable(k):
		push_error("machines.make: unknown kind '%s'" % kind)
		return null
	var ps := load("%s/models/%s.glb" % [_base, FILES.get(k, k)]) as PackedScene
	if ps == null:
		push_error("machines.make: missing model for '%s'" % k)
		return null
	var root := ps.instantiate() as Node3D
	root.name = "Machine_" + k
	var body := root.get_child(0) as Node3D
	var pivots: Array[Node3D] = []
	var moves: Array = [] # the same as plain numbers, for animate()
	var groups: Dictionary = SPIN.get(k, {})
	for g: String in groups:
		var spin := body.get_node_or_null(g) as Node3D
		if spin == null:
			push_error("machines.make: '%s' has no %s group" % [k, g])
			continue
		var pivot := Node3D.new()
		pivot.name = "Pivot_" + g.trim_prefix("Spin_")
		pivot.position = groups[g][1]
		pivot.set_meta("spin_ratio", float(groups[g][0]))
		pivot.set_meta("spin_in", (groups[g] as Array).size() > 2 and bool(groups[g][2]))
		pivot.set_meta("spin_axis", groups[g][3] if (groups[g] as Array).size() > 3 else "x")
		body.add_child(pivot)
		pivot.owner = root  # keeps ownership consistent (scene can be packed/saved)
		body.remove_child(spin)
		spin.owner = null
		pivot.add_child(spin)
		spin.owner = root
		spin.position -= pivot.position  # same world pose, now relative to the pivot
		pivots.append(pivot)
		moves.append([pivot, pivot.get_meta("spin_ratio"), pivot.get_meta("spin_in"),
			{"x": Vector3.RIGHT, "y": Vector3.UP, "z": Vector3.BACK}[pivot.get_meta("spin_axis")]])
	root.set_meta("machine_kind", k)
	root.set_meta("spin_pivots", pivots)
	root.set_meta("moves", moves)
	_apply_materials(root)
	if LEVERS.has(k):
		var lever := body.get_node("Lever") as Node3D
		var hinge := Node3D.new()
		hinge.name = "Hinge"
		hinge.position = LEVERS[k][0]
		body.add_child(hinge)
		hinge.owner = root
		body.remove_child(lever)
		lever.owner = null
		hinge.add_child(lever)
		lever.owner = root
		lever.position -= hinge.position
		root.set_meta("hinge", hinge)
	if ROCKS.has(k):
		root.set_meta("rock", _pivot_on(body, "Rock", ROCKS[k][0]))
	if BuildingDB.STRUCTURES.get(k, {}).has("opens"):
		root.set_meta("door", _pivot_on(body, "Leaf", Vector3(0.43, 0.0, -0.42)))
	if k == "conveyor":
		pass # driven from the sides; the flanges on the model mark the ends
	elif not groups.is_empty():
		if k != "waterwheel":
			_add_port(root, "PortIn", -0.5)
		if not BuildingDB.is_station(k):
			_add_port(root, "PortOut", 0.5)
	set_state(root, "idle")
	return root


## Shows the controls of a machine as set: clutch and brake lever, gear stick.
func configure(model: Node3D, b: Dictionary) -> void:
	if not model.has_meta("hinge"):
		return
	var hinge := model.get_meta("hinge") as Node3D
	var kind: String = model.get_meta("machine_kind")
	match kind:
		"clutch":
			var on: bool = b.get("on", true)
			hinge.basis = Basis(LEVERS[kind][1], 0.0 if on else -0.32)
			for p: Node3D in model.get_meta("spin_pivots"):
				if p.name == "Pivot_Out":
					p.position.x = 0.0 if on else 0.03 # a visible gap between the plates
		"brake":
			hinge.basis = Basis(LEVERS[kind][1], 0.42 if b.get("on", false) else 0.0)
		"gearbox":
			hinge.basis = Basis(LEVERS[kind][1], -0.4 + 0.16 * int(b.get("gear", 0)))


## Absolute pose: angle = output shaft angle, angle_in = input half (radians, signed).
func animate(model: Node3D, angle: float, angle_in: float = NAN) -> void:
	if model == null or not model.has_meta("moves"):
		return
	for m: Array in model.get_meta("moves"):
		(m[0] as Node3D).rotation = (m[3] as Vector3) * wrapf(m[1] * (angle_in if m[2] and not is_nan(angle_in) else angle), -PI, PI)
	if model.has_meta("rock"):
		var r: Array = ROCKS[model.get_meta("machine_kind")]
		var t: float = fposmod(angle * float(r[2]) / TAU, 1.0)
		var up: float = (t / 0.85 if t < 0.85 else (1.0 - t) / 0.15) if r[3] else sin(t * TAU)
		var rock: Node3D = model.get_meta("rock")
		if r[0] == Vector3.ZERO:
			rock.position = (r[1] as Vector3) * up
		else:
			rock.rotation = (r[1] as Vector3) * up


## Hangs a group of the model on a pivot of its own.
func _pivot_on(body: Node3D, group: String, at: Vector3) -> Node3D:
	var part := body.get_node(group) as Node3D
	var pivot := Node3D.new()
	pivot.name = "Pivot_" + group
	pivot.position = at
	body.add_child(pivot)
	part.owner = null
	body.remove_child(part)
	pivot.add_child(part)
	part.position -= at
	return pivot


## Swings a door or gate; at once when the model is not in the world yet.
func set_open(model: Node3D, open: bool) -> void:
	var door: Node3D = model.get_meta("door")
	var to: float = -1.75 if open else 0.0
	if model.is_inside_tree():
		door.create_tween().tween_property(door, "rotation:y", to, 0.35).set_trans(Tween.TRANS_SINE)
	else:
		door.rotation.y = to


## Four timber legs below a stair or ramp that starts above the ground.
func add_legs(model: Node3D, height: float) -> void:
	for x: float in [-0.44, 0.44]:
		for z: float in [-0.40, 0.40]:
			var box := BoxMesh.new()
			box.size = Vector3(0.09, height + (0.5 if x > 0.0 else 0.05), 0.09)
			var leg := MeshInstance3D.new()
			leg.mesh = box
			leg.material_override = material("ent_timber")
			leg.position = Vector3(x, box.size.y * 0.5 - height, z)
			model.add_child(leg)


## One mesh of an item, or of a whole machine at rest, with its materials: for belts, hands and pictures.
func item_mesh(id: String) -> Mesh:
	if not _merged.has(id):
		var root: Node3D
		if ItemDB.ITEMS.has(id):
			root = (load("%s/models/items/%s.glb" % [_base, id]) as PackedScene).instantiate()
			_apply_materials(root)
		else:
			root = make(id)
		_merged[id] = _merge(root)
		root.free()
	return _merged[id]


func _merge(root: Node3D) -> ArrayMesh:
	return _join(_meshes(root).filter(func(mi: MeshInstance3D) -> bool: return mi.name != "Ring"), root)


## Joins meshes into one with a surface per material and its own levels of detail.
func _join(list: Array, root: Node3D) -> ArrayMesh:
	var by_material: Dictionary = {}
	for mi: MeshInstance3D in list:
		var at := Transform3D.IDENTITY
		var n: Node = mi
		while n != null and n != root:
			at = (n as Node3D).transform * at
			n = n.get_parent()
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.material_override if mi.material_override != null else mi.get_surface_override_material(i)
			if not by_material.has(m):
				by_material[m] = SurfaceTool.new()
				(by_material[m] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
			(by_material[m] as SurfaceTool).append_from(mi.mesh, i, at)
	var out := ImporterMesh.new()
	for m: Material in by_material:
		out.add_surface(Mesh.PRIMITIVE_TRIANGLES, (by_material[m] as SurfaceTool).commit_to_arrays(), [], {}, m)
	out.generate_lods(60.0, 25.0, [])
	return out.get_mesh()


## Replaces the many small meshes of a placed model by one per moving part: far fewer draw calls.
func pack(model: Node3D) -> void:
	var kind: String = model.get_meta("machine_kind")
	var anchors: Array = [model] + (model.get_meta("spin_pivots", []) as Array)
	for extra: String in ["hinge", "rock", "door"]:
		if model.has_meta(extra):
			anchors.append(model.get_meta(extra))
	var lamp: Variant = model.get_meta("lamp") if model.has_meta("lamp") else null
	var of: Dictionary = {}
	for mi in _meshes(model):
		if mi.name == "Ring" or mi == lamp:
			continue
		var n: Node = mi
		while not anchors.has(n):
			n = n.get_parent()
		(of.get_or_add(n, []) as Array).append(mi)
	if not _packed.has(kind):
		_packed[kind] = anchors.map(func(a: Node3D) -> Mesh: return _join(of[a], a) if of.has(a) else null)
	for i in anchors.size():
		for mi: MeshInstance3D in of.get(anchors[i], []):
			if mi.get_child_count() == 0: # some models hang parts below a mesh
				mi.free()
			else:
				mi.mesh = null
		if _packed[kind][i] != null:
			var whole := MeshInstance3D.new()
			whole.name = "Whole"
			whole.mesh = _packed[kind][i]
			(anchors[i] as Node3D).add_child(whole)


## Status lamp: running | idle | stalled | invalid | off.
func set_state(model: Node3D, state: String) -> void:
	if not model.has_meta("lamp"):
		return
	if not _lamps.has(state):
		var m := material("ent_lamp").duplicate() as StandardMaterial3D
		var s: Array = STATES.get(state, STATES["off"])
		m.emission = s[0]
		m.emission_energy_multiplier = s[1]
		m.albedo_color = (s[0] as Color).lerp(Color(0.15, 0.15, 0.13), 0.55 if s[1] > 0.0 else 1.0)
		_lamps[state] = m
	(model.get_meta("lamp") as MeshInstance3D).set_surface_override_material(0, _lamps[state])
	model.set_meta("lamp_material", _lamps[state])
	model.set_meta("machine_state", state)


## Lights the coupling rings at the ports (connection indicators).
func set_connections(model: Node3D, input_linked: bool, output_linked: bool) -> void:
	for pair: Array in [["PortIn", input_linked], ["PortOut", output_linked]]:
		var ring := model.get_node_or_null("%s/Ring" % pair[0]) as MeshInstance3D
		if ring:
			ring.material_override = _ring_on if pair[1] else _ring_off


## Construction preview ghost. valid=false tints red. Call clear_preview to undo.
func set_preview(model: Node3D, valid: bool) -> void:
	for mi in _meshes(model):
		mi.material_override = _ghost_ok if valid else _ghost_bad
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model.set_meta("preview", valid)


func clear_preview(model: Node3D) -> void:
	for mi in _meshes(model):
		if mi.name != "Ring":
			mi.material_override = null
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	set_connections(model, false, false)
	model.remove_meta("preview")


func material(mat_name: String) -> StandardMaterial3D:
	if _materials.has(mat_name):
		return _materials[mat_name]
	var path := "%s/materials/%s.tres" % [_base, mat_name]
	var m: StandardMaterial3D = null
	if ResourceLoader.exists(path):
		m = load(path) as StandardMaterial3D
	if m == null and Lib.has(mat_name):
		push_warning("machines: %s missing, building %s in memory" % [path, mat_name])
		m = Lib.build(mat_name)
	if m != null:
		_materials[mat_name] = m
	return m


func _apply_materials(root: Node3D) -> void:
	for mi in _meshes(root):
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var n := src.resource_name if src else ""
			var m := material(n)
			if m == null:
				push_warning("machines: unknown surface material '%s' on %s" % [n, mi.name])
				continue
			if n == "ent_lamp":
				root.set_meta("lamp", mi)
			mi.set_surface_override_material(i, m)


func _add_port(root: Node3D, port_name: String, x: float) -> void:
	var mk := Marker3D.new()
	mk.name = port_name
	mk.position = Vector3(x, 0.5, 0.0)
	mk.gizmo_extents = 0.1
	var ring := MeshInstance3D.new()
	ring.name = "Ring"
	ring.mesh = _ring
	ring.rotation = Vector3(0.0, 0.0, PI * 0.5)
	ring.position = Vector3(-0.0125 * signf(x), 0.0, 0.0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.material_override = _ring_off
	ring.visible = x > 0.0 or root.name != "Machine_crank" # the crank has no input coupling to mark
	mk.add_child(ring)
	root.add_child(mk)


func _meshes(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D:
		out.append(n as MeshInstance3D)
	for c in n.get_children():
		out.append_array(_meshes(c))
	return out


static func _planet(phi: float, r: float = PLANET_R) -> Vector3:
	return Vector3(0.0, 0.5 + r * cos(phi), r * sin(phi))


static func _enamel(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	return m


static func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
