extends SceneTree
## VAL-P asset import check for res://models/prism_rotor_unit.glb.
## Run: Godot_console --headless --path <project> -s res://tests/asset_check.gd -- --report=<file> [--capture=<png>]
## Exit code: 0 = all checks pass, 1 = at least one failure.

const GLB_PATH: String = "res://models/prism_rotor_unit.glb"
const TOL: float = 0.002
const DROP_FRAMES: int = 180

var _lines: PackedStringArray = []
var _fails: int = 0
var _passes: int = 0
var _report_path: String = ""
var _capture_path: String = ""
var _asset: Node3D
var _probe_base: RigidBody3D
var _probe_gear: RigidBody3D
var _frame: int = 0
var _phase: int = 0


func _log(msg: String) -> void:
	_lines.append(msg)
	printerr(msg)


func _check(name: String, ok: bool, detail: String) -> void:
	if ok:
		_passes += 1
	else:
		_fails += 1
	_log("%s  %s  %s" % ["PASS" if ok else "FAIL", name, detail])


func _near(a: float, b: float, tol: float = TOL) -> bool:
	return absf(a - b) <= tol


func _near_v(a: Vector3, b: Vector3, tol: float = TOL) -> bool:
	return _near(a.x, b.x, tol) and _near(a.y, b.y, tol) and _near(a.z, b.z, tol)


func _gaabb(mi: MeshInstance3D) -> AABB:
	return mi.global_transform * mi.mesh.get_aabb()


func _find_mesh(name: String) -> MeshInstance3D:
	return _asset.find_child(name, true, false) as MeshInstance3D


func _tree_dump(n: Node, depth: int) -> void:
	var extra: String = ""
	if n is Node3D:
		var t: Transform3D = (n as Node3D).transform
		extra = " origin=%s scale=%s" % [t.origin, t.basis.get_scale()]
	_log("  %s%s [%s]%s" % ["  ".repeat(depth), n.name, n.get_class(), extra])
	for c: Node in n.get_children():
		_tree_dump(c, depth + 1)


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--report="):
			_report_path = arg.substr(9)
		elif arg.begins_with("--capture="):
			_capture_path = arg.substr(10)
	# Global transforms are only valid once nodes are inside the active tree,
	# so all checks run deferred (after the first frame starts).
	_run_checks.call_deferred()


func _run_checks() -> void:
	_log("Godot %s | renderer=%s | physics=%s | display=%s" % [
		Engine.get_version_info().string,
		ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		ProjectSettings.get_setting("physics/3d/physics_engine"),
		DisplayServer.get_name()])

	var packed: PackedScene = load(GLB_PATH) as PackedScene
	_check("import.load", packed != null, GLB_PATH)
	if packed == null:
		_finish()
		return
	_asset = packed.instantiate() as Node3D
	root.add_child(_asset)
	_log("Imported tree:")
	_tree_dump(_asset, 0)

	_check_hierarchy()
	_check_materials()
	_check_axes_scale_pivot()
	_check_moving_parts()
	_setup_collision()


func _check_hierarchy() -> void:
	var expected: Dictionary = {
		"Static": ["base", "post"],
		"Rotor": ["rotor_crank", "rotor_gear", "rotor_handle", "rotor_hub"],
	}
	var mesh_count: int = _asset.find_children("*", "MeshInstance3D", true, false).size()
	_check("hierarchy.mesh_count", mesh_count == 6, "MeshInstance3D=%d expected 6" % mesh_count)
	for group: String in expected:
		var g: Node = _asset.find_child(group, true, false)
		_check("hierarchy.group.%s" % group, g != null and g is Node3D, "found=%s" % (g != null))
		if g == null:
			continue
		for child: String in expected[group]:
			var c: Node = g.get_node_or_null(child)
			_check("hierarchy.%s/%s" % [group, child], c is MeshInstance3D, "type=%s" % (c.get_class() if c else "missing"))


func _check_materials() -> void:
	# name -> [srgb albedo, metallic, roughness] as authored in Forma.
	var spec: Dictionary = {
		"base": ["prism_steel_dark", Color(0.22, 0.24, 0.27), 0.85, 0.45],
		"post": ["prism_steel_bright", Color(0.70, 0.72, 0.75), 0.90, 0.30],
		"rotor_hub": ["prism_steel_bright", Color(0.70, 0.72, 0.75), 0.90, 0.30],
		"rotor_gear": ["prism_accent_orange", Color(0.95, 0.45, 0.08), 0.20, 0.55],
		"rotor_crank": ["prism_accent_orange", Color(0.95, 0.45, 0.08), 0.20, 0.55],
		"rotor_handle": ["prism_grip_black", Color(0.05, 0.05, 0.05), 0.00, 0.80],
	}
	for mesh_name: String in spec:
		var mi: MeshInstance3D = _find_mesh(mesh_name)
		if mi == null:
			_check("material.%s" % mesh_name, false, "mesh missing")
			continue
		var m: StandardMaterial3D = mi.get_active_material(0) as StandardMaterial3D
		if m == null:
			_check("material.%s" % mesh_name, false, "no StandardMaterial3D")
			continue
		var s: Array = spec[mesh_name]
		var want: Color = s[1]
		var got: Color = m.albedo_color
		var col_ok: bool = _near(got.r, want.r, 0.01) and _near(got.g, want.g, 0.01) and _near(got.b, want.b, 0.01)
		var ok: bool = m.resource_name == s[0] and col_ok and _near(m.metallic, s[2], 0.01) and _near(m.roughness, s[3], 0.01)
		_check("material.%s" % mesh_name, ok, "name=%s albedo=(%.3f,%.3f,%.3f) metal=%.2f rough=%.2f surfaces=%d" % [
			m.resource_name, got.r, got.g, got.b, m.metallic, m.roughness, mi.mesh.get_surface_count()])


func _check_axes_scale_pivot() -> void:
	var total: AABB = AABB()
	var first: bool = true
	for n: Node in _asset.find_children("*", "MeshInstance3D", true, false):
		var a: AABB = _gaabb(n as MeshInstance3D)
		total = a if first else total.merge(a)
		first = false
	_log("Total AABB pos=%s size=%s" % [total.position, total.size])
	_check("scale.total_size_m", _near_v(total.size, Vector3(0.40, 0.33, 0.30)), "size=%s expected (0.40,0.33,0.30) m" % total.size)

	var base: AABB = _gaabb(_find_mesh("base"))
	_check("scale.base_m", _near_v(base.size, Vector3(0.40, 0.04, 0.30)), "base size=%s expected (0.40,0.04,0.30)" % base.size)
	_check("axes.y_up", _near(total.position.y, 0.0) and total.size.y > total.size.x * 0.5 and _find_mesh("rotor_handle") != null and _gaabb(_find_mesh("rotor_handle")).position.y > base.end.y,
		"base at y=0..0.04, handle above (y>=%.3f)" % _gaabb(_find_mesh("rotor_handle")).position.y)
	var crank: AABB = _gaabb(_find_mesh("rotor_crank"))
	_check("axes.crank_points_plus_x", _near(crank.position.x, 0.0) and _near(crank.end.x, 0.16), "crank x=%.3f..%.3f" % [crank.position.x, crank.end.x])
	_check("pivot.root_origin", _near_v(_asset.global_position, Vector3.ZERO), "root origin=%s (base bottom centre)" % _asset.global_position)
	var center: Vector3 = total.get_center()
	_check("pivot.footprint_centered", _near(center.x, 0.0) and _near(center.z, 0.0) and _near(total.position.y, 0.0),
		"centre xz=(%.4f,%.4f) min y=%.4f" % [center.x, center.z, total.position.y])
	var rotor: Node3D = _asset.find_child("Rotor", true, false) as Node3D
	var gear_c: Vector3 = _gaabb(_find_mesh("rotor_gear")).get_center()
	_check("pivot.rotor_on_axis", _near_v(rotor.global_position, Vector3.ZERO) and _near(gear_c.x, 0.0) and _near(gear_c.z, 0.0),
		"Rotor origin=%s gear centre=%s (axis = world Y through origin)" % [rotor.global_position, gear_c])
	var hub: Node3D = _find_mesh("rotor_hub")
	var hub_scale: Vector3 = hub.transform.basis.get_scale()
	_log("NOTE rotor_hub node scale=%s (Forma mesh dedup reuses 'post' mesh)" % hub_scale)


func _check_moving_parts() -> void:
	var rotor: Node3D = _asset.find_child("Rotor", true, false) as Node3D
	var handle: MeshInstance3D = _find_mesh("rotor_handle")
	var gear: MeshInstance3D = _find_mesh("rotor_gear")
	var base: MeshInstance3D = _find_mesh("base")
	var h0: Vector3 = _gaabb(handle).get_center()
	var g0: Vector3 = _gaabb(gear).get_center()
	var b0: AABB = _gaabb(base)
	rotor.rotate_y(PI / 2.0)
	var h1: Vector3 = _gaabb(handle).get_center()
	var g1: Vector3 = _gaabb(gear).get_center()
	var b1: AABB = _gaabb(base)
	var expect_h1: Vector3 = Vector3(h0.z, h0.y, -h0.x)
	_check("moving.handle_rotates", _near_v(h1, expect_h1), "handle %s -> %s expected %s" % [h0, h1, expect_h1])
	_check("moving.gear_stays_on_axis", _near_v(g0, g1), "gear centre %s -> %s" % [g0, g1])
	_check("moving.static_unaffected", _near_v(b0.position, b1.position) and _near_v(b0.size, b1.size), "base unchanged")
	rotor.rotate_y(-PI / 2.0)


func _setup_collision() -> void:
	# The GLB has no -col/-colonly hints, so collision is generated here the
	# way an integration step would: trimesh for static parts, convex for rotor.
	for n: String in ["base", "post"]:
		_find_mesh(n).create_trimesh_collision()
	for n: String in ["rotor_gear", "rotor_crank", "rotor_handle", "rotor_hub"]:
		_find_mesh(n).create_convex_collision(true, true)
	var bodies: int = _asset.find_children("*", "StaticBody3D", true, false).size()
	_check("collision.bodies_created", bodies == 6, "StaticBody3D=%d expected 6" % bodies)
	_probe_base = _make_probe(Vector3(0.15, 0.5, 0.10))
	_probe_gear = _make_probe(Vector3(-0.06, 0.5, 0.05))
	_phase = 1


func _make_probe(pos: Vector3) -> RigidBody3D:
	var body: RigidBody3D = RigidBody3D.new()
	# Small fast probes tunnel through one-sided trimesh faces without CCD.
	body.continuous_cd = true
	var shape: CollisionShape3D = CollisionShape3D.new()
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = 0.02
	shape.shape = sphere
	body.add_child(shape)
	root.add_child(body)
	body.global_position = pos
	return body


func _physics_process(_delta: float) -> bool:
	if _phase != 1:
		return false
	_frame += 1
	if _frame < DROP_FRAMES:
		return false
	_phase = 2
	var yb: float = _probe_base.global_position.y
	var yg: float = _probe_gear.global_position.y
	# Resting contacts may sink up to Jolt's penetration slop; exact surface heights are checked by the rays below.
	var slop: float = float(ProjectSettings.get_setting("physics/jolt_physics_3d/simulation/penetration_slop", 0.02))
	var rest_tol: float = maxf(0.005, slop * 0.5)
	_log("INFO  jolt penetration_slop=%.4f rest_tol=%.4f" % [slop, rest_tol])
	_check("collision.rests_on_base", _near(yb, 0.06, rest_tol), "probe y=%.4f expected 0.060 (base top 0.04 + r 0.02)" % yb)
	_check("collision.rests_on_rotor_gear", _near(yg, 0.27, rest_tol), "probe y=%.4f expected 0.270 (gear top 0.25 + r 0.02)" % yg)
	var space: PhysicsDirectSpaceState3D = _asset.get_world_3d().direct_space_state
	for probe: Array in [["base", Vector3(0.15, 1.0, -0.10), 0.04], ["post", Vector3(0.0, 0.2, 0.5), 0.035], ["rotor_gear", Vector3(-0.05, 1.0, -0.05), 0.25]]:
		var from: Vector3 = probe[1]
		var to: Vector3 = Vector3(from.x, -1.0, from.z) if from.y > 0.5 else Vector3(0.0, from.y, -0.5)
		var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to)
		q.exclude = [_probe_base.get_rid(), _probe_gear.get_rid()]
		var hit: Dictionary = space.intersect_ray(q)
		var owner_name: String = (hit["collider"] as Node).get_parent().name if hit else "none"
		var hv: float = 0.0
		if hit:
			hv = (hit["position"] as Vector3).y if from.y > 0.5 else (hit["position"] as Vector3).z
		_check("collision.ray_%s" % probe[0], hit and owner_name == probe[0] and _near(hv, probe[2], 0.003),
			"hit=%s at %.4f expected %.3f" % [owner_name, hv, probe[2]])
	if _capture_path != "" and DisplayServer.get_name() != "headless":
		_capture()
	else:
		_finish()
	return false


func _capture() -> void:
	var cam: Camera3D = Camera3D.new()
	root.add_child(cam)
	cam.look_at_from_position(Vector3(0.55, 0.45, 0.55), Vector3(0, 0.14, 0))
	cam.current = true
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	root.add_child(sun)
	sun.rotation_degrees = Vector3(-50, 35, 0)
	var env: WorldEnvironment = WorldEnvironment.new()
	var e: Environment = Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.82, 0.85, 0.9)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.6, 0.6, 0.65)
	env.environment = e
	root.add_child(env)
	for i: int in 20:
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = root.get_viewport().get_texture().get_image()
	var err: Error = img.save_png(_capture_path)
	_check("render.capture", err == OK, "%s %dx%d" % [_capture_path, img.get_width(), img.get_height()])
	_finish()


func _finish() -> void:
	_log("RESULT %d pass, %d fail" % [_passes, _fails])
	if _report_path != "":
		var f: FileAccess = FileAccess.open(_report_path, FileAccess.WRITE)
		if f:
			f.store_string("\n".join(_lines) + "\n")
			f.close()
	quit(0 if _fails == 0 else 1)
