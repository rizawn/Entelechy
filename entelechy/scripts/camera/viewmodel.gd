class_name Viewmodel
extends Node3D
## The player's gloved hands and the selected hotbar item, seen in first person. It only shows what the game
## has already decided: Interaction reports accepted actions, MechSim turns the crank and the
## hand rides on the real grip. Nothing here changes game state.
##
## A hand's local frame: fingers point to -Z, the thumb side is +Y, the palm faces the other
## hand. A gripped handle runs along +Y through GRIP.

signal impact(action: String, pos: Vector3)

const GRIP: Vector3 = Vector3(-0.034, -0.006, -0.062) # right hand; x is mirrored for the left
const SHOULDER: Vector3 = Vector3(0.24, -0.56, 0.08)
const WORK_SHOULDER: Vector3 = Vector3(0.62, -0.46, -0.12) # elbow well out, so the fist stays in view
const HIT_TIME: float = 0.18 # seconds from click to contact, shared with the world's reaction
const SLEEVE_LENGTH: float = 0.72
const HAND_FOV: float = 58.0
const CLIPS: PackedStringArray = ["Default_pose", "Grip", "Grip_Shaft", "Grip_5", "Hold", "Cup", "Straight"]

## tool -> [grip height on its handle, second hand offset along the handle (0: one hand)]
const TOOLS: Dictionary = {
	"stone_axe": [0.25, -0.17], "copper_axe": [0.25, -0.17],
	"stone_pickaxe": [0.25, -0.17], "copper_pickaxe": [0.25, -0.17],
	"hammer": [0.25, -0.17], "sickle": [0.12, 0.0], "chisel": [0.06, 0.0], "hand_saw": [0.12, 0.0],
}
const ITEM_SIZE: float = 0.14 # largest side of anything else in the hand

## Rest pose of the right grip frame: position, euler degrees.
const REST: Dictionary = {
	"free": [Vector3(0.22, -0.25, -0.44), Vector3(-12, 12, 22)],
	"two": [Vector3(0.21, -0.23, -0.47), Vector3(-34, -4, 10)],
	"one": [Vector3(0.21, -0.21, -0.46), Vector3(-28, -4, 8)],
	"item": [Vector3(0.20, -0.21, -0.46), Vector3(14, 14, -74)],
}
const REST_LEFT: Array = [Vector3(-0.23, -0.27, -0.44), Vector3(-12, -12, -22)]

## action -> [duration, right-hand keys, left hand joins?]; key = [time, offset, euler offset].
const ACTIONS: Dictionary = {
	"tree": [0.52, [[0.0, Vector3.ZERO, Vector3.ZERO], [0.09, Vector3(0.10, 0.13, 0.12), Vector3(22, -34, -40)],
		[0.18, Vector3(-0.15, 0.06, -0.12), Vector3(-34, 40, 34)], [0.24, Vector3(-0.14, 0.05, -0.10), Vector3(-30, 36, 30)],
		[0.52, Vector3.ZERO, Vector3.ZERO]]],
	"rock": [0.54, [[0.0, Vector3.ZERO, Vector3.ZERO], [0.09, Vector3(0.0, 0.24, 0.10), Vector3(48, 0, -10)],
		[0.18, Vector3(-0.10, 0.06, -0.14), Vector3(-42, 0, -14)], [0.25, Vector3(-0.09, 0.07, -0.12), Vector3(-36, 0, -13)],
		[0.54, Vector3.ZERO, Vector3.ZERO]]],
	"bush": [0.55, [[0.0, Vector3.ZERO, Vector3.ZERO], [0.18, Vector3(-0.14, 0.18, -0.20), Vector3(-30, 10, 30)],
		[0.34, Vector3(0.02, 0.02, 0.06), Vector3(10, 0, -10)], [0.55, Vector3.ZERO, Vector3.ZERO]]],
	"place": [0.5, [[0.0, Vector3.ZERO, Vector3.ZERO], [0.18, Vector3(-0.12, 0.03, -0.24), Vector3(-26, 0, 8)],
		[0.28, Vector3(-0.12, 0.01, -0.22), Vector3(-30, 0, 8)], [0.5, Vector3.ZERO, Vector3.ZERO]]],
	"remove": [0.5, [[0.0, Vector3.ZERO, Vector3.ZERO], [0.16, Vector3(-0.09, 0.08, -0.18), Vector3(-24, 0, 16)],
		[0.32, Vector3(0.0, 0.10, 0.08), Vector3(22, 0, 0)], [0.5, Vector3.ZERO, Vector3.ZERO]]],
	"feed": [0.62, [[0.0, Vector3.ZERO, Vector3.ZERO], [0.2, Vector3(-0.10, 0.17, -0.18), Vector3(40, 24, 50)],
		[0.36, Vector3(-0.10, 0.17, -0.20), Vector3(26, 24, 100)], [0.62, Vector3.ZERO, Vector3.ZERO]]],
	"operate": [0.55, [[0.0, Vector3.ZERO, Vector3.ZERO], [0.18, Vector3(-0.08, 0.12, -0.20), Vector3(18, 10, 20)],
		[0.34, Vector3(-0.06, 0.00, -0.12), Vector3(-26, 6, 14)], [0.55, Vector3.ZERO, Vector3.ZERO]]],
	"collect": [0.6, [[0.0, Vector3.ZERO, Vector3.ZERO], [0.2, Vector3(-0.10, 0.04, -0.22), Vector3(22, 24, -60)],
		[0.4, Vector3(-0.04, 0.10, -0.02), Vector3(30, 14, -60)], [0.6, Vector3.ZERO, Vector3.ZERO]]],
}

## Other actions move like one of the above.
const LIKE: Dictionary = {"ore": "rock", "coal": "rock", "iron_ore": "rock", "copper_ore": "rock", "clay": "rock", "sand": "rock", "latex_tree": "tree", "pour": "feed", "fill": "collect"}

var rig: CameraRig = null
var interaction: Interaction = null
var build: BuildManager = null

var tool: String = "" # id of the item in the right hand now
var action: String = ""
## The little crank on a workbench while the player works there, and whether it turns.
var bench_crank: Node3D = null
var bench_turning: bool = false
var reach: float = 0.0 # 0 = free hands, 1 = right hand on the crank grip

var _hands: Array[Dictionary] = [] # [right, left]: {root, skel, sleeve, bones, clip}
var _poses: Dictionary = {} # "right_Grip" -> {bone name: Quaternion}
var _item: MeshInstance3D = MeshInstance3D.new()
var _item_box: AABB = AABB()
var _lump: MeshInstance3D = null
var _materials: Dictionary = {} # material -> its copy for close-up drawing
var _t: float = 0.0
var _sound: String = "" # the action as the game named it
var _hit_done: bool = false
var _hit_pos: Vector3 = Vector3.ZERO
var _swap: float = 0.0
var _sprint: float = 0.0
var _swim: float = 0.0 # hands are down while swimming
var _sway: Vector2 = Vector2.ZERO
var _last_look: Vector2 = Vector2.ZERO
var _time: float = 0.0


func setup(r: CameraRig, i: Interaction, b: BuildManager) -> void:
	rig = r
	interaction = i
	build = b
	for side: String in ["right", "left"]:
		_hands.append(_make_hand(side))
		for clip: String in CLIPS:
			_poses["%s_%s" % [side, clip]] = _read_clip("res://visuals/models/hands/%s_%s.res" % [side, clip])
	add_child(_item)
	_lump = MeshInstance3D.new()
	_lump.mesh = WorldAssets.mesh("ore_0")
	_lump.scale = Vector3.ONE * 0.055
	_lump.visible = false
	add_child(_lump)
	_use_view_materials(self)
	interaction.acted.connect(play)
	_pose(1.0) # never show the unposed rig, even if play starts paused
	visible = false


# ------------------------------------------------------------------ building

func _make_hand(side: String) -> Dictionary:
	var root: Node3D = Node3D.new()
	root.name = side.capitalize()
	add_child(root)
	var glove: Node3D = (load("res://visuals/models/hands/Hand_Glove_%s.gltf" % side[0].to_upper()) as PackedScene).instantiate()
	root.add_child(glove)
	var skin: StandardMaterial3D = StandardMaterial3D.new()
	skin.albedo_texture = load("res://visuals/textures/glove_albedo.jpg")
	skin.normal_enabled = true
	skin.normal_texture = load("res://visuals/textures/glove_normal.jpg")
	skin.roughness = 0.62
	(glove.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).material_override = skin
	var sleeve: Node3D = (load("res://visuals/models/sleeve.glb") as PackedScene).instantiate()
	for mi: MeshInstance3D in sleeve.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = load("res://visuals/materials/%s.tres" % mi.mesh.surface_get_material(0).resource_name)
	add_child(sleeve)
	var skel: Skeleton3D = glove.find_children("*", "Skeleton3D", true, false)[0]
	return {"side": side, "root": root, "skel": skel, "sleeve": sleeve}


static func _read_clip(path: String) -> Dictionary:
	var out: Dictionary = {}
	var a: Animation = load(path)
	for i in a.get_track_count():
		if a.track_get_type(i) == Animation.TYPE_ROTATION_3D:
			out[String(a.track_get_path(i).get_concatenated_subnames())] = a.track_get_key_value(i, 0)
	return out


## Hands are drawn with their own field of view and pressed towards the camera, so they
## neither distort with a wide FOV nor poke through walls.
func _use_view_materials(n: Node) -> void:
	if n is MeshInstance3D and n != _item:
		var mi: MeshInstance3D = n
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for s in mi.mesh.get_surface_count():
			var src: BaseMaterial3D = mi.get_active_material(s) as BaseMaterial3D
			var named: String = src.resource_name if src != null else ""
			if named.begins_with("ent_"):
				src = load("res://visuals/materials/%s.tres" % named)
			if src == null:
				continue
			var m: Material = _view_material(src)
			if mi.material_override != null:
				mi.material_override = m
			else:
				mi.set_surface_override_material(s, m)
	for c: Node in n.get_children():
		_use_view_materials(c)


func _view_material(src: BaseMaterial3D) -> ShaderMaterial:
	if not _materials.has(src):
		var m: ShaderMaterial = ShaderMaterial.new()
		m.shader = load("res://visuals/shaders/hand.gdshader")
		var look: Dictionary = {"fov": HAND_FOV, "albedo": src.albedo_color, "albedo_tex": src.albedo_texture, "metallic": src.metallic,
			"roughness": src.roughness, "orm_tex": src.roughness_texture, "triplanar": src.uv1_triplanar, "uv_scale": src.uv1_scale, "sharpness": src.uv1_triplanar_sharpness}
		if src.normal_enabled:
			look.merge({"normal_tex": src.normal_texture, "normal_scale": src.normal_scale})
		if src.emission_enabled:
			look["emission"] = src.emission.srgb_to_linear() * src.emission_energy_multiplier
		for key: String in look:
			m.set_shader_parameter(key, look[key])
		_materials[src] = m
	return _materials[src]


## Tells the shader where every piece is, seen from the camera.
func _send_frames() -> void:
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var t: Transform3D = mi.transform
		var up: Node = mi.get_parent()
		while up != self:
			t = (up as Node3D).transform * t if up is Node3D else t
			up = up.get_parent()
		for i in 3:
			mi.set_instance_shader_parameter(["row_x", "row_y", "row_z"][i], Vector4(t.basis.x[i], t.basis.y[i], t.basis.z[i], t.origin[i]))


## Puts an item into the right hand ("" = nothing).
func _take(id: String) -> void:
	tool = id
	_item.mesh = BuildManager.models.item_mesh(id) if id != "" else null
	if id == "":
		return
	_item_box = _item.mesh.get_aabb()
	_item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for s in _item.mesh.get_surface_count():
		_item.set_surface_override_material(s, _view_material(_item.mesh.surface_get_material(s)))


# ------------------------------------------------------------------ actions

## An action the game accepted. The swing starts at once; contact follows HIT_TIME later.
func play(what: String, pos: Vector3) -> void:
	_hit_pos = pos
	if not rig.first_person:
		impact.emit(what, pos)
		return
	if action != "" and not _hit_done:
		impact.emit(_sound, _hit_pos)
	action = LIKE.get(what, what)
	_sound = what
	_t = 0.0
	_hit_done = false
	if _wanted_tool() != tool:
		_take(_wanted_tool())
	_swap = 0.0


## The selected hotbar item. Free hands crank and work, and anything that is not a tool is put
## away before the hand grabs a resource.
func _wanted_tool() -> String:
	var id: String = interaction.held()
	if action in ["feed", "collect", "operate"] or interaction.is_cranking() or bench_crank != null:
		return ""
	return "" if action in ["tree", "rock", "bush"] and not TOOLS.has(id) else id


func _process(delta: float) -> void:
	if rig == null:
		return
	visible = rig.first_person and not rig.is_switching()
	if not visible or not (interaction.enabled or bench_crank != null):
		return
	_time += delta
	if action != "":
		_t += delta
		if not _hit_done and _t >= HIT_TIME:
			_hit_done = true
			impact.emit(_sound, _hit_pos)
		if _t >= float(ACTIONS[action][0]):
			action = ""
	else:
		var want: String = _wanted_tool()
		_swap = move_toward(_swap, 1.0 if want != tool else 0.0, delta / 0.13)
		if _swap >= 1.0:
			_take(want)
	_pose(delta)


# ------------------------------------------------------------------ posing

func _pose(delta: float) -> void:
	var k: float = 1.0 - exp(-14.0 * delta)
	var crank: Variant = _crank_frame()
	reach = move_toward(reach, 1.0 if crank != null else 0.0, delta / 0.22)
	var offset: Transform3D = _motion(delta, k)
	# Right hand.
	var second: float = float(TOOLS[tool][1]) if TOOLS.has(tool) else 0.0
	var rest: Array = REST["free" if tool == "" else "item" if not TOOLS.has(tool) else "two" if second != 0.0 else "one"]
	var add: Array = _sample(ACTIONS[action][1], _t) if action != "" else [Vector3.ZERO, Vector3.ZERO]
	var frame: Transform3D = offset * _frame(rest[0] + add[0], rest[1] + add[1])
	if crank != null:
		_last_crank = crank
	if reach > 0.0:
		frame = frame.interpolate_with(_last_crank, smoothstep(0.0, 1.0, reach))
	_place_hand(0, frame, _right_clip(), k)
	_item.visible = tool != "" and reach < 0.5
	if TOOLS.has(tool):
		_item.transform = frame * Transform3D(Basis.IDENTITY, Vector3(0.0, -float(TOOLS[tool][0]), 0.0))
	elif tool != "": # on the open palm, upright
		var s: float = minf(ITEM_SIZE / maxf(_item_box.size[_item_box.size.max_axis_index()], 0.001), 0.6)
		var turn: Basis = Basis(Vector3.UP, offset.basis.get_euler().y + (1.0 if BuildingDB.is_structure(tool) else -0.6)).scaled(Vector3.ONE * s)
		var foot: Vector3 = Vector3(_item_box.get_center().x, _item_box.position.y, _item_box.get_center().z)
		_item.transform = Transform3D(turn, frame * Vector3(-0.046, 0.0, -0.03) - turn * foot)
	_lump.visible = action == "feed" and _t < 0.34
	_lump.position = frame.origin + frame.basis * Vector3(-0.02, 0.0, 0.0)
	# Left hand: on the handle of two-handed tools, otherwise at rest.
	var left: Transform3D
	if second != 0.0 and reach <= 0.0:
		left = _grip_frame(frame.basis.y.normalized(), frame.origin + frame.basis.y * second, SHOULDER * Vector3(-1, 1, 1))
	else:
		left = offset * _frame(REST_LEFT[0], REST_LEFT[1])
	_left = left if _left == Transform3D.IDENTITY else _left.interpolate_with(left, 1.0 if second != 0.0 and _swap <= 0.0 else k)
	_place_hand(1, _left, "Grip" if second != 0.0 else "Default_pose", k)
	for m: ShaderMaterial in _materials.values():
		m.set_shader_parameter("fov", lerpf(HAND_FOV, rig.camera.fov, reach))
	_send_frames()


var _last_crank: Transform3D = Transform3D.IDENTITY
var _left: Transform3D = Transform3D.IDENTITY


func _right_clip() -> String:
	if reach > 0.4 or TOOLS.has(tool):
		return "Grip"
	if tool != "":
		return "Cup"
	match action:
		"bush":
			return "Straight" if _t < 0.14 else "Grip"
		"feed":
			return "Hold" if _t < 0.34 else "Straight"
		"collect":
			return "Cup"
	return "Default_pose"


## Walking bob, look sway, sprint carry, tool swap and breathing, in camera space.
func _motion(delta: float, k: float) -> Transform3D:
	var look: Vector2 = Vector2(rig.yaw, rig.fp_pitch)
	var turn: Vector2 = Vector2(wrapf(look.x - _last_look.x, -PI, PI), look.y - _last_look.y)
	_last_look = look
	_sprint = lerpf(_sprint, 1.0 if rig.speed > CameraRig.WALK_SPEED + 1.0 and action == "" else 0.0, k * 0.5)
	_swim = lerpf(_swim, 1.0 if rig.swimming and action == "" else 0.0, k * 0.4)
	var pos: Vector3 = Vector3(0.0, -0.30 * smoothstep(0.0, 1.0, _swap) - 0.26 * _swim - 0.07 * _sprint, 0.05 * _sprint)
	var rot: Vector3 = Vector3(0.30 * _sprint - 0.5 * _swap, 0.18 * _sprint, 0.0)
	if Settings.camera_motion:
		_sway = _sway.lerp((turn / maxf(delta, 0.001)).limit_length(4.0), k * 0.4)
		pos += Vector3(_sway.x * 0.010, -_sway.y * 0.010, 0.0)
		var amp: float = clampf(rig.speed / CameraRig.WALK_SPEED, 0.0, 1.6) * (0.35 if action != "" else 1.0)
		pos += Vector3(cos(rig.bob_phase) * 0.011, -absf(sin(rig.bob_phase)) * 0.014, 0.0) * amp
		pos.y += sin(_time * 1.5) * 0.0025
		rot += Vector3(_sway.y * 0.02, _sway.x * 0.025, cos(rig.bob_phase) * 0.012 * amp)
	return Transform3D(Basis.from_euler(rot), pos)


static func _frame(pos: Vector3, euler_deg: Vector3) -> Transform3D:
	return Transform3D(Basis.from_euler(euler_deg * (PI / 180.0)), pos)


static func _sample(keys: Array, t: float) -> Array:
	for i in range(1, keys.size()):
		var b: Array = keys[i]
		if t <= float(b[0]):
			var a: Array = keys[i - 1]
			var e: float = smoothstep(0.0, 1.0, (t - float(a[0])) / (float(b[0]) - float(a[0])))
			return [(a[1] as Vector3).lerp(b[1], e), (a[2] as Vector3).lerp(b[2], e)]
	return [keys[-1][1], keys[-1][2]]


## Frame of a fist around a bar: +Y along the bar, forearm (+Z) towards the shoulder.
static func _grip_frame(axis: Vector3, point: Vector3, shoulder: Vector3) -> Transform3D:
	var z: Vector3 = shoulder - point
	z = (z - axis * z.dot(axis)).normalized()
	return Transform3D(Basis(axis.cross(z), axis, z), point)


## Where the crank's grip is right now, in camera space, or null when no crank is held.
func _crank_frame() -> Variant:
	if not interaction.is_cranking() and not bench_turning:
		return null
	var node: Node3D = bench_crank if bench_turning else build.nodes.get(interaction.crank_cell(), null)
	var pivot: Node3D = node.find_child("Pivot_Main", true, false) as Node3D if node != null else null
	if pivot == null:
		return null
	var to_cam: Transform3D = global_transform.affine_inverse() * pivot.global_transform
	var point: Vector3 = to_cam * BuildingDB.CRANK_GRIP
	if point.length() > 1.9:
		return null # still walking up to it
	var axis: Vector3 = to_cam.basis.x.normalized()
	return _grip_frame(axis if axis.x < 0.0 else -axis, point, WORK_SHOULDER)


func _place_hand(i: int, frame: Transform3D, clip: String, k: float) -> void:
	var h: Dictionary = _hands[i]
	var mirror: Vector3 = Vector3(-1, 1, 1) if i == 1 else Vector3.ONE
	var root: Node3D = h["root"]
	root.transform = frame * Transform3D(Basis.IDENTITY, -GRIP * mirror)
	var skel: Skeleton3D = h["skel"]
	var pose: Dictionary = _poses["%s_%s" % [h["side"], clip]]
	for bone: String in pose:
		var b: int = skel.find_bone(bone)
		skel.set_bone_pose_rotation(b, skel.get_bone_pose_rotation(b).slerp(pose[bone], k))
	# The sleeve leaves the glove at the wrist and runs back to the shoulder.
	var wrist: Vector3 = root.transform * Vector3(-0.003, -0.004, 0.012)
	var shoulder: Vector3 = SHOULDER.lerp(WORK_SHOULDER, reach) if i == 0 else SHOULDER * mirror
	var back: Vector3 = (shoulder - wrist).normalized()
	back = back.slerp(root.transform.basis.z, 0.15).normalized()
	var side: Vector3 = root.transform.basis.x
	side = (side - back * side.dot(back)).normalized()
	var stretch: float = maxf(1.0, (wrist.distance_to(shoulder) + 0.15) / SLEEVE_LENGTH)
	(h["sleeve"] as Node3D).transform = Transform3D(Basis(side * 0.86, back * stretch, side.cross(back) * 0.86), wrist)
