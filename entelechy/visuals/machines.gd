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
const KINDS: PackedStringArray = ["crank", "shaft", "gears", "load", "crusher", "waterwheel", "gearbox",
	"junction", "pulley", "clutch", "flywheel", "brake", "sawmill", "crate", "hopper", "chute", "conveyor",
	"foundation", "floor", "wall", "doorway", "railing", "post", "beam", "roof"]
## Kinds whose model file has another name (foundation.glb is the small footing below machines).
const FILES: Dictionary = {"foundation": "foundation_block"}
const ALIASES: Dictionary = {"gear": "gears", "crusher_rollers": "crusher"}
const AXIS := Vector3(0.0, 0.5, 0.0)
const PLANET_R := 0.216

## kind -> { spin group name: [ratio, pivot, follows the input half?, turns about Z instead of X?] }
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
	"junction": {"Spin_Main": [1.0, AXIS], "Spin_Side": [1.0, AXIS, false, true]},
	"pulley": {"Spin_Main": [1.0, AXIS]},
	"clutch": {"Spin_In": [1.0, AXIS, true], "Spin_Out": [1.0, AXIS]},
	"flywheel": {"Spin_Main": [1.0, AXIS]},
	"brake": {"Spin_Main": [1.0, AXIS]},
	"sawmill": {"Spin_Main": [1.0, AXIS]},
	"conveyor": {"Spin_Side": [1.0, AXIS, false, true]},
}
## kind -> [lever pivot, axis]
const LEVERS: Dictionary = {"gearbox": [Vector3(0.0, 0.66, 0.0), Vector3(0, 0, 1)],
	"clutch": [Vector3(0.145, 0.35, 0.22), Vector3(0, 0, 1)], "brake": [Vector3(0.06, 0.53, 0.31), Vector3(1, 0, 0)]}

const TERMINAL: PackedStringArray = ["crusher", "sawmill"]
const STATES: Dictionary = {
	"running": [Color(0.24, 0.85, 0.32), 0.7],
	"idle": [Color(0.95, 0.62, 0.18), 0.5],
	"stalled": [Color(1.0, 0.22, 0.16), 1.8],
	"invalid": [Color(1.0, 0.22, 0.16), 0.8],
	"off": [Color(0, 0, 0), 0.0],
}

var _base: String
var _materials: Dictionary = {}
var _ghost_ok: StandardMaterial3D
var _ghost_bad: StandardMaterial3D
var _ring_on: StandardMaterial3D
var _ring_off: StandardMaterial3D


func _init() -> void:
	_base = (get_script() as Script).resource_path.get_base_dir()
	_ghost_ok = _flat(Color(0.35, 0.78, 1.0, 0.42))
	_ghost_bad = _flat(Color(1.0, 0.32, 0.25, 0.42))
	_ring_on = _enamel(Color(0.10, 0.36, 0.14))
	_ring_off = _enamel(Color(0.20, 0.20, 0.20))


static func kinds() -> PackedStringArray:
	return KINDS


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
	if not KINDS.has(k):
		push_error("machines.make: unknown kind '%s' (expected %s)" % [kind, ", ".join(KINDS)])
		return null
	var ps := load("%s/models/%s.glb" % [_base, FILES.get(k, k)]) as PackedScene
	if ps == null:
		push_error("machines.make: missing model for '%s'" % k)
		return null
	var root := ps.instantiate() as Node3D
	root.name = "Machine_" + k
	var body := root.get_child(0) as Node3D
	var pivots: Array[Node3D] = []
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
		pivot.set_meta("spin_z", (groups[g] as Array).size() > 3)
		body.add_child(pivot)
		pivot.owner = root  # keeps ownership consistent (scene can be packed/saved)
		body.remove_child(spin)
		spin.owner = null
		pivot.add_child(spin)
		spin.owner = root
		spin.position -= pivot.position  # same world pose, now relative to the pivot
		pivots.append(pivot)
	root.set_meta("machine_kind", k)
	root.set_meta("spin_pivots", pivots)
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
	if groups.has("Spin_Side") and k == "conveyor":
		pass # driven from the sides; the flanges on the model mark the ends
	elif not groups.is_empty():
		if k != "waterwheel":
			_add_port(root, "PortIn", -0.5)
		if not TERMINAL.has(k):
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
	if model == null or not model.has_meta("spin_pivots"):
		return
	for p: Node3D in model.get_meta("spin_pivots"):
		var r: float = p.get_meta("spin_ratio", 1.0)
		var a: float = wrapf(r * (angle_in if p.get_meta("spin_in") and not is_nan(angle_in) else angle), -PI, PI)
		p.rotation = Vector3(0.0, 0.0, a) if p.get_meta("spin_z") else Vector3(a, 0.0, 0.0)


## Status lamp: running | idle | stalled | invalid | off.
func set_state(model: Node3D, state: String) -> void:
	if not model.has_meta("lamp_material"):
		return
	var lamp_mat := model.get_meta("lamp_material") as StandardMaterial3D
	var s: Array = STATES.get(state, STATES["off"])
	lamp_mat.emission = s[0]
	lamp_mat.emission_energy_multiplier = s[1]
	lamp_mat.albedo_color = (s[0] as Color).lerp(Color(0.15, 0.15, 0.13), 0.55 if s[1] > 0.0 else 1.0)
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
	var lamp: StandardMaterial3D = null
	for mi in _meshes(root):
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var n := src.resource_name if src else ""
			var m := material(n)
			if m == null:
				push_warning("machines: unknown surface material '%s' on %s" % [n, mi.name])
				continue
			if n == "ent_lamp":
				if lamp == null:
					lamp = m.duplicate() as StandardMaterial3D
				m = lamp
			mi.set_surface_override_material(i, m)
	if lamp:
		root.set_meta("lamp_material", lamp)


func _add_port(root: Node3D, port_name: String, x: float) -> void:
	var mk := Marker3D.new()
	mk.name = port_name
	mk.position = Vector3(x, 0.5, 0.0)
	mk.gizmo_extents = 0.1
	var ring := MeshInstance3D.new()
	ring.name = "Ring"
	var t := TorusMesh.new()
	t.inner_radius = 0.074
	t.outer_radius = 0.081
	t.rings = 48
	t.ring_segments = 8
	ring.mesh = t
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


static func _planet(phi: float) -> Vector3:
	return Vector3(0.0, 0.5 + PLANET_R * cos(phi), PLANET_R * sin(phi))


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
