class_name CameraRig
extends Node3D
## Engineering camera (orbit / pan / zoom) and first-person inspection with a smooth
## switch between the two. Convention: yaw 0 looks toward -Z; the horizontal look
## direction is (-sin yaw, 0, -cos yaw) in BOTH modes, so the switch keeps the heading.

signal mode_changed(first_person: bool)

const PITCH_MIN: float = deg_to_rad(-5.0)
const PITCH_MAX: float = deg_to_rad(89.0)
## Zoom has no gameplay limit. These are where the picture stops being meaningful: 12 cm is
## a bolt head filling the screen, 60 km is the last far-terrain level.
const DIST_MIN: float = 0.12
const DIST_MAX: float = 60000.0
const DIST_HOME: float = 22.0
const EYE_HEIGHT: float = 1.7
const WALK_SPEED: float = 4.5
const SPRINT_SPEED: float = 8.0
const SWITCH_TIME: float = 0.55
const FP_PITCH_LIMIT: float = deg_to_rad(85.0)
const PLAYER_RADIUS: float = 0.3
const CROUCH_HEIGHT: float = 1.05
const WORK_HEIGHT: float = 1.48 # leaning over a machine
const CROUCH_SPEED: float = 2.0
const JUMP_SPEED: float = 4.6
const GRAVITY: float = 12.5
## A swimmer lies in the water: feet this far below the surface, eyes just above it. Swimming
## starts in deeper water than it ends, so that the shore does not flicker between the two.
const SWIM_DEPTH: float = 0.7
const SWIM_START: float = 0.9
const SWIM_EYE: float = 0.85
const SWIM_SPEED: float = 2.6

var camera: Camera3D = Camera3D.new()
var gen: WorldGen = null
## Callable(cell: Vector2i, feet height) -> bool, true when a machine stands in the way.
var blocked: Callable = Callable()
## Callable(x, z, feet height) -> bool for thin walls, and -> float for the floor under the feet.
var wall_at: Callable = Callable()
## Callable(to, from) -> bool for trunks and rocks.
var solid_at: Callable = Callable()
var floor_y: Callable = Callable()
var input_enabled: bool = false

var first_person: bool = false
var focus: Vector3 = Vector3.ZERO # engineering focus on the ground
var yaw: float = deg_to_rad(45.0)
var pitch: float = deg_to_rad(50.0)
var distance: float = 22.0
var fp_pos: Vector3 = Vector3.ZERO # feet position
var fp_pitch: float = 0.0
var crouching: bool = false
var swimming: bool = false
## (feet) -> how much faster one walks on what lies there.
var pace: Callable = Callable()
var speed: float = 0.0 # smoothed walking speed, m/s
var bob_phase: float = 0.0 # radians, one step every PI
## Feet position (Vector3) the player walks to and leans in at while working a machine, or null.
var work_spot: Variant = null
## Close look (Transform3D) at a workbench, or null. The player keeps standing where they stood.
var bench_view: Variant = null
## Feet of someone who sits in a moving car (Vector3), or null.
var seat: Variant = null
signal stepped
signal landed
signal splashed(into: bool)
signal stroked

var _target_distance: float = 22.0
var _switching: bool = false
var _switch_t: float = 0.0
var _from: Transform3D = Transform3D.IDENTITY
var _from_fov: float = 70.0
var _dragging_orbit: bool = false
var _dragging_pan: bool = false
var _air: float = 0.0 # height above the ground while jumping
var _fall: float = 0.0
var _eye: float = EYE_HEIGHT
var _dip: float = 0.0
var _lean: float = 0.0 # 0 own eyes .. 1 bench_view
var _last_bench: Transform3D = Transform3D.IDENTITY


func _init() -> void:
	camera.name = "Camera"
	add_child(camera)


func setup(generator: WorldGen, blocked_fn: Callable) -> void:
	gen = generator
	blocked = blocked_fn
	camera.fov = Settings.fov


func is_switching() -> bool:
	return _switching


func apply_session(s: GameSession) -> void:
	focus = s.focus
	yaw = s.yaw
	first_person = s.first_person
	pitch = clampf(s.pitch, PITCH_MIN, PITCH_MAX)
	fp_pitch = clampf(s.fp_pitch, -FP_PITCH_LIMIT, FP_PITCH_LIMIT)
	distance = clampf(s.zoom, DIST_MIN, DIST_MAX)
	_snap_focus()
	fp_pos = focus
	if gen != null and gen.water_level() - fp_pos.y > SWIM_START: # saved while swimming
		swimming = true
		_air = float_y() - fp_pos.y
		_eye = SWIM_EYE
	_target_distance = distance
	_switching = false
	_apply_transform()
	if first_person:
		_set_mouse_capture(true)


func write_session(s: GameSession) -> void:
	s.focus = fp_pos if first_person else focus
	s.yaw = yaw
	s.pitch = pitch
	s.fp_pitch = fp_pitch
	s.zoom = _target_distance
	s.first_person = first_person


## Point the world streams around.
func stream_point() -> Vector3:
	return fp_pos if first_person else focus


func _set_mouse_capture(on: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if on else Input.MOUSE_MODE_VISIBLE


func release_mouse() -> void:
	_dragging_orbit = false
	_dragging_pan = false
	_set_mouse_capture(false)


func restore_mouse() -> void:
	if first_person and input_enabled:
		_set_mouse_capture(true)


func _ground(x: float, z: float, feet: float) -> float:
	if floor_y.is_valid():
		return floor_y.call(x, z, feet)
	return gen.height(x, z) if gen != null else 0.0


func _snap_focus() -> void:
	focus.y = _ground(focus.x, focus.z, focus.y)


# ------------------------------------------------------------------ input

func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled or _switching:
		return
	if event.is_action_pressed("toggle_camera"):
		toggle_mode()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if not first_person:
			if mb.button_index == MOUSE_BUTTON_RIGHT:
				_dragging_orbit = mb.pressed
			elif mb.button_index == MOUSE_BUTTON_MIDDLE:
				_dragging_pan = mb.pressed
	if event.is_action_pressed("camera_reset"):
		reset_view()
	elif event.is_action_pressed("jump") and first_person and _air <= 0.0 and not crouching and not swimming:
		_fall = JUMP_SPEED
		_air = 0.001
	if event.is_action_pressed("zoom_in") and not first_person:
		_target_distance = clampf(_target_distance * 0.8, DIST_MIN, DIST_MAX)
	elif event.is_action_pressed("zoom_out") and not first_person:
		_target_distance = clampf(_target_distance * 1.25, DIST_MIN, DIST_MAX)
	if event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		look_delta(mm.relative)


## Back to the default engineering view of the place the player stands on.
func reset_view() -> void:
	if first_person:
		fp_pitch = 0.0
		return
	pitch = deg_to_rad(50.0)
	_target_distance = DIST_HOME
	focus = fp_pos
	_snap_focus()


## How far the view reaches above the ground; drives haze, far terrain and clipping.
func altitude() -> float:
	return EYE_HEIGHT if first_person else distance


## Mouse motion: look (first person), orbit (RMB) or pan (MMB) in engineering mode.
func look_delta(rel: Vector2) -> void:
	var speed: float = Settings.look_speed()
	if first_person:
		yaw = wrapf(yaw - rel.x * speed, -PI, PI)
		fp_pitch = clampf(fp_pitch - rel.y * speed, -FP_PITCH_LIMIT, FP_PITCH_LIMIT)
	elif _dragging_orbit:
		yaw = wrapf(yaw - rel.x * speed, -PI, PI)
		pitch = clampf(pitch + rel.y * speed, PITCH_MIN, PITCH_MAX)
	elif _dragging_pan:
		var k: float = distance * 0.0016
		focus += _right() * (-rel.x * k) + _forward() * (rel.y * k)
		_snap_focus()


func _forward() -> Vector3:
	return Vector3(-sin(yaw), 0.0, -cos(yaw))


func _right() -> Vector3:
	return Vector3(cos(yaw), 0.0, -sin(yaw))


func toggle_mode() -> void:
	if _switching:
		return
	_from = camera.global_transform
	_from_fov = camera.fov
	first_person = not first_person
	if first_person:
		_eye = EYE_HEIGHT
		speed = 0.0
		fp_pos = focus
		fp_pos.y = _ground(fp_pos.x, fp_pos.z, fp_pos.y)
		fp_pitch = 0.0
		_set_mouse_capture(true)
	else:
		focus = fp_pos
		_snap_focus()
		_set_mouse_capture(false)
	_dragging_orbit = false
	_dragging_pan = false
	_air = 0.0
	_fall = 0.0
	_switching = true
	_switch_t = 0.0
	mode_changed.emit(first_person)


# ------------------------------------------------------------------ per-frame

func _process(delta: float) -> void:
	var move: Vector2 = Vector2.ZERO
	var sprint: bool = false
	var rot: float = 0.0
	if input_enabled and not _switching:
		move = Input.get_vector("move_left", "move_right", "move_back", "move_forward")
		sprint = Input.is_action_pressed("sprint")
		rot = Input.get_action_strength("cam_rotate_right") - Input.get_action_strength("cam_rotate_left")
	update_rig(delta, move, sprint, rot)


## Advance the rig. `move` x = right, y = forward (both -1..1). Public for tests.
func update_rig(delta: float, move: Vector2, sprint: bool = false, rotate_input: float = 0.0) -> void:
	if gen == null:
		return
	camera.fov = lerpf(camera.fov, Settings.fov, 1.0 - exp(-8.0 * delta)) if not _switching else camera.fov
	if _switching:
		_switch_t = minf(_switch_t + delta / SWITCH_TIME, 1.0)
		var e: float = _switch_t * _switch_t * (3.0 - 2.0 * _switch_t)
		var to: Transform3D = _target_transform()
		camera.global_transform = _from.interpolate_with(to, e)
		camera.fov = lerpf(_from_fov, Settings.fov, e)
		if _switch_t >= 1.0:
			_switching = false
		_fit_clipping()
		return
	if first_person:
		_update_walk(delta, move, sprint)
	else:
		yaw = wrapf(yaw - rotate_input * 1.8 * delta, -PI, PI)
		var pan: float = distance * 0.9 * (2.0 if sprint else 1.0)
		focus += (_forward() * move.y + _right() * move.x) * pan * delta
		distance = lerpf(distance, _target_distance, 1.0 - exp(-10.0 * delta))
		_snap_focus()
	if bench_view != null:
		_last_bench = bench_view
	_lean = move_toward(_lean, 1.0 if bench_view != null else 0.0, delta / SWITCH_TIME if Settings.camera_motion else 1.0)
	_apply_transform()


func _update_walk(delta: float, move: Vector2, sprint: bool) -> void:
	if seat != null:
		fp_pos = seat
		speed = 0.0
		_air = 0.0
		_eye = WORK_HEIGHT
		return
	crouching = input_enabled and Input.is_action_pressed("crouch")
	crouching = crouching and not swimming
	var top: float = SWIM_SPEED * (1.3 if sprint else 1.0) if swimming else CROUCH_SPEED if crouching else (SPRINT_SPEED if sprint else WALK_SPEED)
	if pace.is_valid() and not swimming:
		top *= float(pace.call(fp_pos))
	var step: Vector3 = (_forward() * move.y + _right() * move.x)
	if step.length_squared() > 1.0:
		step = step.normalized()
	if work_spot is Vector3:
		if move != Vector2.ZERO:
			work_spot = null
		else:
			var gap: Vector3 = work_spot - fp_pos
			gap.y = 0.0
			step = gap / maxf(WALK_SPEED * delta, gap.length()) if gap.length() > 0.01 else Vector3.ZERO
	speed = lerpf(speed, top * step.length(), 1.0 - exp(-10.0 * delta))
	step *= top * delta
	# Axis-separated movement so walking slides along solid machines.
	var nx: Vector3 = fp_pos + Vector3(step.x, 0.0, 0.0)
	if not is_blocked_at(nx):
		fp_pos = nx
	var nz: Vector3 = fp_pos + Vector3(0.0, 0.0, step.z)
	if not is_blocked_at(nz):
		fp_pos = nz
	var feet: float = fp_pos.y + _air
	var ground: float = _ground(fp_pos.x, fp_pos.z, feet)
	var was: bool = swimming
	swimming = gen != null and gen.water_level() - ground > (SWIM_DEPTH + 0.02 if was else SWIM_START) and feet < float_y() + 0.1
	if swimming != was:
		splashed.emit(swimming)
	if swimming:
		_swim(delta, move, ground)
	elif _air > 0.0 or feet - ground > BuildParts.STEP_UP: # jumping, or stepped off an edge
		_fall -= GRAVITY * delta
		_air = feet - ground + _fall * delta
		if _air <= 0.0:
			_air = 0.0
			_dip = clampf(-_fall * 0.02, 0.0, 0.14)
			_fall = 0.0
			landed.emit()
	elif speed > 0.4:
		var before: float = bob_phase
		bob_phase += delta * PI * speed / (0.95 if not sprint else 1.35)
		if floorf(before / PI) != floorf(bob_phase / PI):
			stepped.emit()
	fp_pos.y = ground
	_eye = lerpf(_eye, SWIM_EYE if swimming else CROUCH_HEIGHT if crouching else (WORK_HEIGHT if work_spot != null else EYE_HEIGHT), 1.0 - exp(-12.0 * delta))
	_dip = lerpf(_dip, 0.0, 1.0 - exp(-9.0 * delta))


## Height of the feet of someone who floats: the eyes stay just above the water.
func float_y() -> float:
	return gen.water_level() - SWIM_DEPTH


func is_under_water() -> bool:
	return gen != null and camera.global_position.y < gen.water_level() \
		and gen.height(camera.global_position.x, camera.global_position.z) < gen.water_level()


## Space rises, Ctrl dives, looking down while swimming ahead dives too; still water lifts slowly.
func _swim(delta: float, move: Vector2, ground: float) -> void:
	var up: float = 0.35
	if input_enabled:
		up += Input.get_action_strength("jump") * 1.6 - Input.get_action_strength("crouch") * 2.0
	if move.y > 0.1 and absf(fp_pitch) > 0.3:
		up += sin(fp_pitch) * move.y * SWIM_SPEED
	_fall = lerpf(_fall, up, 1.0 - exp(-5.0 * delta))
	_air = clampf(fp_pos.y + _air + _fall * delta, ground, maxf(float_y(), ground)) - ground
	if speed > 0.4:
		var before: float = bob_phase
		bob_phase += delta * PI * speed / 1.6
		if floorf(before / PI) != floorf(bob_phase / PI):
			stroked.emit()


func is_blocked_at(p: Vector3) -> bool:
	var feet: Vector3 = Vector3(p.x, fp_pos.y + _air, p.z)
	if solid_at.is_valid() and solid_at.call(feet, fp_pos):
		return true
	if wall_at.is_valid() and bool(wall_at.call(p.x, p.z, fp_pos.y + _air)) and not bool(wall_at.call(fp_pos.x, fp_pos.z, fp_pos.y + _air)):
		return true
	if not blocked.is_valid() or _in_machine(fp_pos):
		return false # whoever stands in a machine may walk out of it
	return _in_machine(p)


func _in_machine(p: Vector3) -> bool:
	for off: Vector2 in [Vector2(PLAYER_RADIUS, 0), Vector2(-PLAYER_RADIUS, 0), Vector2(0, PLAYER_RADIUS), Vector2(0, -PLAYER_RADIUS)]:
		var cell: Vector2i = Vector2i(floori(p.x + off.x), floori(p.z + off.y))
		if bool(blocked.call(cell, fp_pos.y + _air)):
			return true
	return false


func _apply_transform() -> void:
	camera.global_transform = _target_transform().interpolate_with(_last_bench, smoothstep(0.0, 1.0, _lean)) if _lean > 0.0 else _target_transform()
	_fit_clipping()


## Clip planes follow the scale of the view, so a bolt and a mountain range both draw.
func _fit_clipping() -> void:
	var d: float = 1.0 if first_person or _lean > 0.0 else distance
	camera.near = clampf(d * 0.04, 0.005, 50.0)
	camera.far = maxf(12000.0, d * 12.0)


func _target_transform() -> Transform3D:
	if first_person:
		var eye: Vector3 = fp_pos + Vector3.UP * (_eye + maxf(_air, 0.0))
		if Settings.camera_motion:
			var amp: float = clampf(speed / WALK_SPEED, 0.0, 1.4) * 0.022
			eye += Vector3.UP * (absf(sin(bob_phase)) * amp - _dip) + _right() * cos(bob_phase) * amp * 0.5
		var look: Vector3 = Vector3(-sin(yaw) * cos(fp_pitch), sin(fp_pitch), -cos(yaw) * cos(fp_pitch))
		return Transform3D(Basis.looking_at(look, Vector3.UP), eye)
	var dir: Vector3 = Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var pos: Vector3 = focus + Vector3.UP * 0.5 + dir * distance
	# Orbiting never dives under a hillside.
	if gen != null:
		pos.y = maxf(pos.y, gen.height(pos.x, pos.z) + 0.05 + minf(distance * 0.03, 2.0))
	return Transform3D(Basis.looking_at(focus + Vector3.UP * 0.5 - pos, Vector3.UP), pos)


## World-space ray used for picking. First person always uses the screen centre.
func pick_ray(mouse: Vector2) -> Dictionary:
	var vp: Viewport = get_viewport()
	var p: Vector2 = mouse
	if first_person and vp != null:
		p = vp.get_visible_rect().size * 0.5
	return {"origin": camera.project_ray_origin(p), "dir": camera.project_ray_normal(p)}


func reach() -> float:
	return 4.5 if first_person else clampf(distance + 40.0, 60.0, 140.0)
